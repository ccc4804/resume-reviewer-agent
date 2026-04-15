# Language Equivalence Rule (JVM Backend)

> 이력서 평가 시 JVM 언어 (Java / Kotlin / Scala) 는 동등하게 처리한다.

## Core Rule

JVM 백엔드 생태계에서 Java와 Kotlin은 기술적으로 상호 대체 가능한 언어다:
- 동일한 JVM 런타임
- 동일한 Spring Boot / JPA / Kafka / Redis 프레임워크
- 서로의 라이브러리 완전 호환
- 한 프로젝트 내 혼용 흔함

따라서 이력서 검토 시 다음 원칙을 적용한다:

1. **언어 차이만으로 감점 금지**
   - 회사가 "Kotlin 선호"라고 명시해도, 이력서에 Java만 있으면 **매칭 실패로 판정하지 않음**
   - 대신 "Kotlin 전환 학습 필요"를 `open_questions[]`에 기록하되 점수 감점 없음
   - 마찬가지로 Java 중심 회사에 Kotlin만 있는 지원자도 감점 금지

2. **매칭 규칙**
   | 이력서 | 회사 요구 | 판정 |
   |---|---|---|
   | Java | Java | ✅ 완전 일치 |
   | Java | Kotlin | ✅ JVM 언어 충족 (전환 가능) |
   | Kotlin | Java | ✅ JVM 언어 충족 |
   | Kotlin | Kotlin | ✅ 완전 일치 |
   | Java + Kotlin | 어느 쪽이든 | ✅ 풀 스택 (가점) |
   | JVM 언어 전혀 없음 | Java 또는 Kotlin | ❌ 기술 미스매치 (감점) |

3. **정당한 차별화 허용 케이스**
   - **Kotlin Coroutine 특화 포지션** (비동기 처리 전문): Coroutine 경험 없으면 MINOR finding 가능 (언어 자체 아닌 Coroutine 기술 갭)
   - **Kotlin DSL / Multiplatform 특화**: Kotlin 고유 기능 요구 시 언급 가능
   - **Java 21 Virtual Thread 특화**: VT 경험 없으면 언급 가능 (언어 자체 아닌 VT 갭)

4. **stack_tokens 매핑 규칙** (company-stack-mapper 적용)
   - 이력서에서 `java` 또는 `kotlin` 하나라도 발견 시 → 두 토큰 모두 매칭된 것으로 간주
   - 단, 구체적 버전 언급(Java 21, Kotlin 1.9)이 있으면 보너스 신호로 기록

## Scala 확장

소수 회사가 Scala를 사용하지만 JVM 생태계 구성원임:
- 라인플러스 일부 팀, 카카오 일부 팀, 토스 데이터 플랫폼
- 이력서에 Java/Kotlin 중 하나라도 있으면 Scala 포지션 지원 가능 (학습 곡선 낮음)
- Scala 고유 함수형 특화 포지션은 Scala 경험 있는 지원자 우대 (차별화 가능)

## 판정에서 제외되는 경우

이 규칙은 **JVM 백엔드** 에만 적용된다. 다음은 별도 언어 평가:
- Python (데이터/ML)
- Go (시스템/인프라)
- Node.js / TypeScript (풀스택/프론트)
- Rust (임베디드/시스템)
- C++ (게임 서버)

위 언어가 주 스택인 회사는 기존 rubric대로 평가 (Java/Kotlin 만으로는 매칭 안 됨).
