# Hadoop Single-Node Lab (Docker)

로컬 Docker 환경에서 **HDFS + MapReduce + YARN**을 한 번에 띄우고, 실습 A~D를 재현하는 단일 노드 클러스터입니다.

## 구성 요소

| 컨테이너 | 역할 | 포트 |
|---|---|---|
| namenode | HDFS NameNode | 9870 (Web UI), 9000 |
| datanode | HDFS DataNode | 9864 |
| resourcemanager | YARN ResourceManager | 8088 (Web UI) |
| nodemanager | YARN NodeManager | 8042 (Web UI) |
| historyserver | MapReduce History Server | 19888 (Web UI) |

## 사전 준비

- Docker & Docker Compose 설치

## 실행 방법

### 1. 클러스터 기동

```bash
cd hadoop-lab
docker compose up -d
```

### 2. NameNode 컨테이너 진입

```bash
docker exec -it namenode bash
```

### 3. 실습 실행 (컨테이너 안에서)

#### A) HDFS 업로드 + fsck 블록/복제 확인

```bash
bash /scripts/10_hdfs_demo.sh
```

- HDFS에 파일 업로드
- `hdfs dfs -ls`, `hdfs dfs -cat`으로 파일 확인
- `hdfs fsck`로 블록 단위 분할 및 DataNode 위치 확인

#### B) WordCount (MapReduce)

```bash
bash /scripts/20_wordcount.sh
```

- `hadoop-mapreduce-examples` JAR의 wordcount 실행
- 결과가 `/lab/output/wc/part-r-00000`에 저장됨을 확인

#### C) YARN 상태 확인

```bash
bash /scripts/30_yarn_status.sh
```

- `yarn node -list`, `yarn application -list`로 클러스터 상태 확인
- 브라우저에서 Web UI 접속:
  - HDFS NameNode: http://localhost:9870
  - YARN ResourceManager: http://localhost:8088
  - NodeManager: http://localhost:8042
  - MR History Server: http://localhost:19888

#### D-1) 튜닝 — 복제 계수 (replication)

```bash
bash /scripts/40_tuning_replication.sh
```

- 64MB 파일을 replication=1 vs replication=3으로 업로드
- 업로드 시간 차이 비교
- `fsck`로 복제 수 반영 확인

#### D-2) 튜닝 — Reducer 개수

```bash
bash /scripts/41_tuning_reducers.sh
```

- reducer=1 vs reducer=4로 WordCount 실행
- 출력 part 파일 개수 및 실행 시간 비교

### 4. 정리

```bash
exit                    # 컨테이너 빠져나오기
docker compose down -v  # 클러스터 종료 + 볼륨 삭제
```

## 관찰 포인트 요약

1. HDFS에 파일 업로드 후 `fsck`로 **블록 단위 분할**과 **DataNode 위치**를 확인할 수 있다.
2. WordCount 결과가 `part-r-00000` 형태로 저장되어 **Reduce 결과가 파일로 materialize**됨을 확인할 수 있다.
3. YARN RM UI(8088)에서 Application 생성 및 컨테이너 할당 흐름을 확인할 수 있다.
4. 복제 계수(1 vs 3)를 바꾸면 업로드 비용이 달라지고 `fsck`에서 복제 수가 반영된다.
5. Reducer 수(1 vs 4)를 바꾸면 출력 part 파일 개수와 셔플 구조가 달라진다.
6. **결론**: Hadoop은 "저장(HDFS) + 자원(YARN) + 배치(MapReduce)"가 분리되어 있어 각 레이어에서 독립적인 튜닝이 가능하다.
