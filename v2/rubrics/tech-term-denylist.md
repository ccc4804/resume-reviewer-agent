# Tech Term Denylist — Korean IT Resume Linter

> **Purpose**: This file defines the protected vocabulary that `korean-language-linter` MUST NOT modify in any form. These terms are load-bearing: they are the exact keywords that ATS systems and recruiters use to filter candidates. Replacing them with "순화된" Korean equivalents silently destroys the resume's searchability.

---

## USAGE RULES

1. **Exact match protection**: Any term listed below is protected in its exact form.
2. **Morphological variants also protected**: Korean-ified conjugations and compounds are equally protected. Examples:
   - 샤드 → **샤딩** (protected), 샤드하다 (protected)
   - 큐 → **메시지큐** (protected), **큐잉** (protected)
   - 캐시 → **캐싱** (protected), **캐시히트** (protected)
3. **Mixed-script compounds protected**: e.g., `Redis 캐시`, `Kafka 컨슈머`, `Spring Boot 애플리케이션` — the entire compound is protected.
4. **The linter MUST log to `denied_attempts`** whenever a finding would have modified any term in this list.
5. **Semantic flags are also protected** (see last section) — these belong to the judge agent's domain, not the linter's.

---

## Protected Term Categories

### Deployment / Ops

| Korean | Notes |
|--------|-------|
| 배포 | "deploy" — DO NOT replace with 전달/공급/출시 |
| 릴리즈 | "release" — DO NOT replace with 출시/발표 |
| 롤백 | "rollback" — DO NOT replace with 되돌리기/복구 |
| 롤아웃 | "rollout" — DO NOT replace with 단계적 배포 |
| 마이그레이션 | "migration" — DO NOT replace with 이관/이전 |
| 무중단배포 | zero-downtime deploy |
| 블루그린 | "blue-green deployment" |
| 카나리 | "canary deployment" |
| 핫픽스 | "hotfix" |
| 파이프라인 | "pipeline" — CI/CD context |
| 프로비저닝 | "provisioning" |
| 오케스트레이션 | "orchestration" |

### Data / DB

| Korean | Notes |
|--------|-------|
| 샤딩 | "sharding" — DO NOT replace with 분할/파편화 |
| 파티셔닝 | "partitioning" |
| 인덱스 | "index" — DO NOT replace with 색인 |
| 커버링인덱스 | "covering index" |
| N+1 | N+1 query problem — numeric notation protected |
| JOIN | SQL JOIN — English notation protected |
| 트랜잭션 | "transaction" |
| 락 | "lock" |
| 낙관적락 | "optimistic lock" |
| 비관적락 | "pessimistic lock" |
| 정규화 | "normalization" — DB context |
| 역정규화 | "denormalization" |
| 레플리카 | "replica" |
| 리드 레플리카 | "read replica" |
| 스키마 | "schema" |
| 클러스터링 | "clustering" — DB context |
| 풀링 | "pooling" — connection pooling |
| 커넥션 | "connection" |
| 커넥션풀 | "connection pool" |
| 쿼리 | "query" |
| 배치 | "batch" — batch processing |

### Messaging / Queue

| Korean | Notes |
|--------|-------|
| Kafka | proper noun — always protected |
| RabbitMQ | proper noun |
| SQS | AWS SQS |
| 브로커 | "broker" |
| 프로듀서 | "producer" |
| 컨슈머 | "consumer" |
| 컨슈머그룹 | "consumer group" |
| 오프셋 | "offset" |
| 파티션 | "partition" — Kafka context |
| Outbox | Transactional Outbox pattern |
| Saga | Saga pattern |
| 이벤트소싱 | "event sourcing" |
| CDC | Change Data Capture |
| 큐 | "queue" |
| 메시지큐 | "message queue" |
| 토픽 | "topic" |
| 스트리밍 | "streaming" |

### Framework / Language

| Korean | Notes |
|--------|-------|
| Spring | proper noun |
| Spring Boot | proper noun |
| Kotlin | proper noun |
| Java | proper noun |
| JPA | Java Persistence API |
| QueryDSL | proper noun |
| MyBatis | proper noun |
| Hibernate | proper noun |
| WebFlux | Spring WebFlux |
| Coroutine | Kotlin coroutine |
| Virtual Thread | Java Virtual Thread |
| Node.js | proper noun |
| Python | proper noun |
| Go | proper noun (language) |
| Rust | proper noun |
| TypeScript | proper noun |
| JavaScript | proper noun |
| 리액티브 | "reactive" — reactive programming |
| 비동기 | "async/asynchronous" — DO NOT rephrase |
| 멀티스레딩 | "multi-threading" |
| 코루틴 | "coroutine" — alt spelling of 코루틴/Coroutine |

### Architecture

| Korean | Notes |
|--------|-------|
| MSA | Microservice Architecture |
| 마이크로서비스 | "microservice" |
| 모놀리스 | "monolith" |
| API Gateway | proper pattern name |
| 서비스메시 | "service mesh" |
| 도메인 | "domain" — DDD context |
| 바운디드컨텍스트 | "bounded context" |
| 애그리거트 | "aggregate" — DDD |
| DDD | Domain-Driven Design |
| CQRS | Command Query Responsibility Segregation |
| 이벤트드리븐 | "event-driven" |
| 레이어드아키텍처 | "layered architecture" |
| 헥사고날 | "hexagonal architecture" |
| 클린아키텍처 | "clean architecture" |

### Caching

| Korean | Notes |
|--------|-------|
| Redis | proper noun |
| Memcached | proper noun |
| 캐시 | "cache" |
| 캐싱 | "caching" |
| TTL | Time To Live |
| 캐시무효화 | "cache invalidation" |
| LRU | Least Recently Used |
| Cache-Aside | cache pattern name |
| Write-Through | cache pattern name |
| Write-Back | cache pattern name |

### Testing

| Korean | Notes |
|--------|-------|
| JUnit | proper noun |
| Mockito | proper noun |
| Testcontainers | proper noun |
| 단위테스트 | "unit test" |
| 통합테스트 | "integration test" |
| E2E | End-to-End test |
| 커버리지 | "coverage" |
| TDD | Test-Driven Development |
| BDD | Behavior-Driven Development |
| 모킹 | "mocking" |
| 픽스처 | "fixture" |
| 스텁 | "stub" |

### CI/CD

| Korean | Notes |
|--------|-------|
| Jenkins | proper noun |
| GitLab CI | proper noun |
| ArgoCD | proper noun |
| GitHub Actions | proper noun |
| Helm | proper noun |
| Kubernetes | proper noun |
| K8s | abbreviation for Kubernetes |
| Docker | proper noun |
| 컨테이너 | "container" |
| 이미지 | "image" — container image context |
| 레지스트리 | "registry" — container registry |
| 파드 | "pod" — Kubernetes pod |
| 클러스터 | "cluster" |
| 네임스페이스 | "namespace" |
| 인그레스 | "ingress" |
| 디플로이먼트 | "deployment" — K8s resource |

### Monitoring / Ops

| Korean | Notes |
|--------|-------|
| APM | Application Performance Management |
| Pinpoint | proper noun |
| Datadog | proper noun |
| ELK | Elasticsearch-Logstash-Kibana |
| Grafana | proper noun |
| Prometheus | proper noun |
| SLO | Service Level Objective |
| SLI | Service Level Indicator |
| p99 | 99th percentile latency |
| p95 | 95th percentile latency |
| TPS | Transactions Per Second |
| QPS | Queries Per Second |
| DAU | Daily Active Users |
| MAU | Monthly Active Users |
| 메트릭 | "metric" |
| 알림 | 기술 맥락의 "alert" — 일반 알림과 구별 필요, 기술 문맥에서는 보호 |
| 트레이싱 | "tracing" |
| 로깅 | "logging" |
| 애그리게이션 | "aggregation" — metrics context |

### Protocol / API

| Korean | Notes |
|--------|-------|
| REST | REpresentational State Transfer |
| gRPC | Google Remote Procedure Call |
| GraphQL | proper noun |
| WebSocket | proper noun |
| HTTP/2 | protocol version |
| HTTP/3 | protocol version |
| OAuth | Open Authorization |
| JWT | JSON Web Token |
| SSE | Server-Sent Events |
| API | Application Programming Interface — DO NOT replace with 인터페이스 |
| SDK | Software Development Kit |
| OpenAPI | proper noun |
| Swagger | proper noun |
| 엔드포인트 | "endpoint" |
| 페이로드 | "payload" |
| 직렬화 | "serialization" — 역직렬화도 포함 |
| 역직렬화 | "deserialization" |

### Cloud

| Korean | Notes |
|--------|-------|
| AWS | Amazon Web Services |
| EC2 | AWS EC2 |
| S3 | AWS S3 |
| RDS | AWS RDS |
| Lambda | AWS Lambda |
| Fargate | AWS Fargate |
| ECS | AWS ECS |
| EKS | AWS EKS |
| CloudFront | AWS CloudFront |
| GCP | Google Cloud Platform |
| Azure | Microsoft Azure |
| VPC | Virtual Private Cloud |
| IAM | Identity and Access Management |
| 인스턴스 | "instance" — cloud context |
| 버킷 | "bucket" — S3 context |

### Dev Process

| Korean | Notes |
|--------|-------|
| PR | Pull Request |
| 머지 | "merge" |
| 커밋 | "commit" |
| 브랜치 | "branch" |
| 풀리퀘스트 | "pull request" |
| 코드리뷰 | "code review" |
| 리베이스 | "rebase" |
| 체리픽 | "cherry-pick" |
| 스쿼시 | "squash" |
| 깃플로우 | "gitflow" |
| 트렁크기반 | "trunk-based development" |
| 피처플래그 | "feature flag" |
| 페어프로그래밍 | "pair programming" |
| 스프린트 | "sprint" — Agile |
| 스크럼 | "scrum" |
| 칸반 | "kanban" |
| 레트로 | "retrospective" |
| 스탠드업 | "standup" |

### 네트워킹·복원성·보안 (Networking/Resilience/Security)

| Korean | Notes |
|--------|-------|
| 스케일아웃 | "scale-out" — DO NOT replace with 수평 확장 |
| 스케일업 | "scale-up" — DO NOT replace with 수직 확장 |
| 로드밸런싱 | "load balancing" |
| 로드밸런서 | "load balancer" |
| LB | abbreviation for load balancer |
| 서킷브레이커 | "circuit breaker" |
| 서킷브레이커 패턴 | "circuit breaker pattern" |
| 레이트리미팅 | "rate limiting" |
| 쓰로틀링 | "throttling" |
| 백프레셔 | "backpressure" |
| 타임아웃 | "timeout" — DO NOT replace with 시간 초과 |
| 재시도 | "retry" — technical retry policy context |
| 지수백오프 | "exponential backoff" |
| 헬스체크 | "health check" |
| 그레이스풀셧다운 | "graceful shutdown" |
| 벌크헤드 | "bulkhead" — resilience pattern |
| 장애 전파 | "failure propagation" — resilience context |
| 장애 격리 | "failure isolation" |
| 장애 복구 | "failure recovery" |
| DLQ | Dead Letter Queue |
| 데드레터큐 | "dead letter queue" |
| 피크 시프트 | "peak shift" |
| CORS | Cross-Origin Resource Sharing |
| CSRF | Cross-Site Request Forgery |
| XSS | Cross-Site Scripting |
| SQL 인젝션 | "SQL injection" |
| RBAC | Role-Based Access Control |
| ACL | Access Control List |
| 권한 | "authorization" — technical access control context |
| 인가 | "authorization" — formal term |
| 인증 | "authentication" |
| 멀티테넌시 | "multi-tenancy" |

---

## Semantic Flag Terms (Judge Agent Domain — DO NOT TOUCH)

The following words are **puffery red flags** for the judge agent. They are not style issues — they are semantic signals about the credibility of the resume. The linter MUST NOT attempt to rewrite, remove, soften, or qualify them.

| Term | Why it's the judge's domain |
|------|----------------------------|
| 단독 | Credibility signal — judge assesses "100% solo" claims |
| 주도 | Leadership puffery — judge weighs against team context |
| 설계·개발 | Scope inflation — judge checks if scope matches seniority |
| 완성 | Completion puffery — judge checks if deliverable is real |
| 풀스택 | Stack scope claim — judge assesses breadth vs depth |
| 다양한 | Vague quantifier — judge flags missing specifics |
| 대폭 | Magnitude puffery — judge checks missing baseline |
| 개선 | Result puffery — judge checks missing before/after metric |
| 혁신 | Innovation puffery |
| 최적화 | Optimization puffery — judge checks missing benchmark |
| 성능 향상 | Perf puffery — judge checks missing numbers |

These terms appear in `puffery_counts` from the prescan extractor. The linter's job is to stay out of their way.

---

## Quick Reference: DO NOT Replace These

```
배포  ≠  전달/공급/출시
릴리즈  ≠  출시/발표
샤딩  ≠  분할/파편화
인덱스  ≠  색인
마이그레이션  ≠  이관/이전
트랜잭션  ≠  거래/처리
캐시  ≠  임시저장소
컨슈머  ≠  소비자
브로커  ≠  중개자
파티셔닝  ≠  분할
API  ≠  인터페이스
```
