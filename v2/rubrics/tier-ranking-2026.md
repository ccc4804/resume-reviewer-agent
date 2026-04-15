# Tier Ranking 2026 — 국내 IT 기업 계층 분류 (Blind 커뮤니티 기반)

> **출처**: Blind 2026년 커뮤니티 평판 집계 (보상·안정성·워라벨·복지·브랜드·문화 6축 종합)
> **기준일**: 2026-04-14
> **권위(Single Source of Truth)**: 이 파일이 v2 전체 시스템에서 tier 분류의 단일 참조 소스입니다.
> **rubric 연결**:
> - `bigtech-rubric.md` → SS + S + AA 범위 (네이버계열·두나무·SKT / 라인·삼성전자DX·쿠팡·현대차ICT / 배민·카카오뱅크·토스증권·토스뱅크)
> - `midtier-rubric.md` → A + B + 닷컴 + C + D + E + F 범위
> - 본 파일이 tier 배정의 권위 — rubric 파일들은 본 파일의 배정을 바탕으로 루브릭 기준을 세분화

---

## ⚠️ 언어 동등 원칙

본 파일의 각 회사 canonical signal 에서 `java`, `kotlin` 토큰은 **서로 대체 가능한 JVM 언어**로 처리한다. 이력서에 둘 중 하나가 있으면 두 토큰 모두 매칭된 것으로 간주한다. 상세는 `language-equivalence.md` 참고.

예: 회사 signal이 `kotlin, spring-boot, kafka` 인데 이력서에 `java, spring-boot, kafka` 가 있으면 **100% 매칭**으로 판정 (Kotlin 학습 권고는 `open_questions` 로만 표시).

---

## 평가 6축 정의

| 축 | 설명 |
|----|------|
| 보상 | 연봉 밴드, RSU/스톡옵션, 성과급 |
| 안정성 | 매출·이익·사업 모델 지속성, 레이오프 리스크 |
| 워라벨 | 실 근무시간, 온콜 부담, 연차 사용 자유도 |
| 복지 | 식대·건강검진·자기계발·육아지원 |
| 브랜드 | 채용 시장 내 인지도, 이직 시 레퍼런스 가치 |
| 문화 | 기술 깊이·자율성·수평문화·성장 기회 |

---

## 11-Tier 랭킹 표

### SSS — 실리콘밸리 글로벌 빅테크

> **범위 제외**: 해외 본사 기준 고용, 한국 이력서 매칭 대상에서 제외 (참고만)

| 회사 | 형태 | 핵심 스택/도메인 신호 | 비고 |
|------|------|----------------------|------|
| 구글 코리아 | 해외기업 한국법인 | ML/infra/distributed-systems/C++/Go/Python/검색/광고 | 본사 기준 |
| 몰로코 | 한국계 미국기업 | Go/Kotlin/ML/DSP/RTB/광고플랫폼/실시간입찰 | 성과급 최상위 |
| 아마존(AWS) | 해외기업 | Java/Golang/클라우드/인프라/MSA/대규모분산 | 한국R&D 운영 |
| 메타 코리아 | 해외기업 한국법인 | C++/Hack/Python/소셜그래프/광고 | 영업 위주 |
| 애플 코리아 | 해외기업 한국법인 | Swift/Objective-C/하드웨어연동 | 개발직 희소 |

---

### SS — 국내 최상위 IT (리텐션·보상·브랜드 최고)

| 회사/계열사 | 계열 | 핵심 스택/도메인 신호 | 평가 6축 특이점 |
|-------------|------|----------------------|----------------|
| 네이버(본사) | 네이버 | kotlin/java/spring-boot/대규모트래픽/elasticsearch/redis/msa/ncp/검색/추천/광고/내부플랫폼 | 브랜드·기술문화 최상위 |
| 네이버클라우드 | 네이버 | cloud-native/k8s/infra/IaaS/PaaS/DevOps/ncp/gpu클러스터 | 클라우드 기술 심화 |
| 네이버파이낸셜 | 네이버 | kotlin/spring/금융/결제/네이버페이/정산/보안/PCI-DSS | 핀테크+네이버 브랜드 |
| 두나무 | 독립 | go/kotlin/java/블록체인/암호화폐/upbit/실시간거래/지갑/거래엔진/KYC/AML/매칭엔진/WebSocket | 보상 최상위권, 거래소 도메인 희소 |
| SKT | SK | java/spring/kotlin/통신/에이닷/AI/클라우드/5G/네트워크/MSA | 안정성·복지·보상 균형 |

---

### S — 국내 1군 (기술 브랜드 + 보상 우수)

| 회사/계열사 | 계열 | 핵심 스택/도메인 신호 | 평가 6축 특이점 |
|-------------|------|----------------------|----------------|
| 라인 | 라인야후 | java/kotlin/spring-boot/kafka/grpc/msa/mysql/redis/multi-region/글로벌트래픽/다국어/타임존/메신저/결제/콘텐츠 | 글로벌 운영 경험 희소 가치 |
| 삼성전자(DX부문) | 삼성 | kotlin/java/embedded/android/tizen/AI/bixby/온디바이스ML/대규모시스템/글로벌 | 안정성·복지 최상위, 관료적 문화 |
| 쿠팡 | 쿠팡 | java/kotlin/spring-boot/kafka/mysql/redis/aws/정산/결제/물류/대규모배치/MSA/분산트랜잭션/고처리량 | 기술부채 많으나 보상·도메인 강점 |
| 현대차(ICT본부) | 현대 | java/AUTOSAR/자동차SW/커넥티드카/OTA/실시간/모빌리티/차량제어/C++/임베디드 | 자동차SW 희소 도메인, 안정성 최상위 |

---

### AA — 준1군 (기술문화·도메인 특화 강점)

| 회사/계열사 | 계열 | 핵심 스택/도메인 신호 | 평가 6축 특이점 |
|-------------|------|----------------------|----------------|
| 우아한형제들(배민) | 딜리버리히어로 | java/kotlin/spring/실시간주문/배차/광고시스템/MSA/피크트래픽/kafka/redis/mysql/querydsl | 기술문화·워라벨 높음 |
| 카카오뱅크 | 카카오 | kotlin/spring/금융/계좌/이체/여신/코어뱅킹/정산/동시성/이중지불방지/ISMS/금융규제 | 핀테크 최상위, 금융규제 도메인 |
| 토스증권 | 비바리퍼블리카 | kotlin/spring/주식/채권/증권/트레이딩/실시간호가/MTS/정산/금융규제/FIX프로토콜 | 증권 도메인 희소, 보상 최상위 |
| 토스뱅크 | 비바리퍼블리카 | kotlin/spring/인터넷은행/여신/수신/코어뱅킹/금융규제/동시성/분산트랜잭션 | 인터넷은행 도메인, 토스 브랜드 |

---

### A — 상위 중견 (기술·보상 균형)

| 회사/계열사 | 계열 | 핵심 스택/도메인 신호 | 평가 6축 특이점 |
|-------------|------|----------------------|----------------|
| 카카오(본사) | 카카오 | kotlin/spring/msa/ddd/kafka/redis/mysql/grpc/메시징/커머스/플랫폼/카카오톡 | 브랜드 강하나 워라벨 논란 |
| 토스(본사·코어) | 비바리퍼블리카 | kotlin/spring/jpa/kafka/redis/금융도메인/msa/event-driven/ddd/테스트문화/이중지불방지/동시성 | TDD·코드리뷰 문화 최상위 |
| 하이퍼커넥트(Azar) | Match Group | node/go/kotlin/webrtc/실시간영상/글로벌/AI/peer-to-peer/WebSocket/스트리밍/매칭알고리즘 | 글로벌·WebRTC 희소 도메인 |

---

### B — 중상위 (도메인 특화, 기술 수준 양호)

| 회사/계열사 | 계열 | 핵심 스택/도메인 신호 | 평가 6축 특이점 |
|-------------|------|----------------------|----------------|
| 카카오(계열사) | 카카오 | kotlin/spring/msa/redis/도메인별스택/카카오엔터/카카오모빌리티/카카오페이지 | 회사마다 스택 상이 |
| 당근(당근마켓) | 독립 | kotlin/go/spring-boot/redis/mysql/aws/중고거래/event-driven/거래안전/신뢰시스템/위치기반/실시간알림 | 기술문화·워라벨 우수 |
| 넥슨 | NXC | c++/java/kotlin/spring-boot/redis/mysql/게임서버/라이브운영/실시간/글로벌/어뷰징방지 | 게임 최상위, 레거시 존재 |
| 삼성SDS | 삼성 | java/spring/legacy/엔터프라이즈/ERP/SI/보안/ISMS/공공/금융SI/제조IT | 안정성·복지, 기술문화 다소 보수 |
| 현대오토에버 | 현대 | java/AUTOSAR/자동차SW/커넥티드카/OTA/실시간/모빌리티/임베디드/C++/CAN/차량통신 | 자동차SW 도메인, 현대그룹 안정성 |
| LG CNS | LG | java/spring/엔터프라이즈SI/클라우드전환/금융SI/공공SI/AWS/클라우드/디지털전환 | 대형SI 최상위, 안정성 우수 |
| SSG닷컴(신세계) | 신세계 | java/spring/커머스/신세계/오프라인연동/정산/재고/검색/이커머스/옴니채널 | 유통·커머스 도메인 |

---

### 닷컴 — A/B 사이 (커머스·통신 플랫폼 특화)

| 회사/계열사 | 계열 | 핵심 스택/도메인 신호 | 평가 6축 특이점 |
|-------------|------|----------------------|----------------|
| 지마켓 | eBay코리아/신세계 | java/spring/커머스/경매/정산/대규모트래픽/검색/추천/입점 | 커머스 레거시 + 전환 과도기 |
| LG유플러스 | LG | java/spring/통신/IPTV/스트리밍/미디어/5G/구독서비스/네트워크 | 통신 도메인, LG 안정성 |
| 크림(KREAM) | 네이버 손자 | kotlin/spring/한정판/스니커즈/커머스/검수시스템/정산/재고/실시간가격 | 버티컬커머스 성장세 |

---

### C — 중견 게임·숙박·통신 AI

| 회사/계열사 | 계열 | 핵심 스택/도메인 신호 | 평가 6축 특이점 |
|-------------|------|----------------------|----------------|
| 토스(나머지 계열) | 비바리퍼블리카 | kotlin/spring/도메인별스택/토스페이먼츠/토스플레이스 | 토스 브랜드나 SS tier 대비 낮음 |
| 야놀자 | 독립 | kotlin/spring/숙박/글로벌/예약동시성/PMS/GDS/다국어/OTA연동/결제 | 글로벌 확장, 숙박SaaS 전환 |
| 엔씨소프트 | 독립 | c++/java/게임서버/MMO/실시간/라이브운영/AI/NLP/글로벌서비스 | 게임 최상위, 구조조정 이슈 |
| 크래프톤 | 독립 | c++/unreal/언리얼엔진/게임서버/실시간/글로벌/배틀그라운드/피지컬연산 | 게임 최상위, 글로벌 IP |
| KT AX | KT | kotlin/spring/AI/통신/클라우드/디지털전환/MLOps/데이터플랫폼 | AI 전환 중, KT 안정성 |

---

### D — 중견 하위 / 대기업 SI 하위 / 핀테크·커머스 버티컬

| 회사/계열사 | 계열 | 핵심 스택/도메인 신호 | 평가 6축 특이점 |
|-------------|------|----------------------|----------------|
| 여기어때 | 독립 | kotlin/spring/숙박/예약동시성/OTA/결제/재고/MSA | 야놀자 대비 규모 소 |
| 넷마블 | 독립 | java/kotlin/spring/실시간/게임서버/광고플랫폼/글로벌/라이브운영 | 게임 중견, 수익성 이슈 |
| 롯데이노베이트 | 롯데 | java/spring/SI/리테일/유통/POS/재고/ERP/레거시전환 | 대기업SI, 안정성 중간 |
| 한화시스템 | 한화 | java/c++/국방SI/엔터프라이즈/레이더/방산/보안/항공전자 | 방산SI 희소 도메인 |
| CJ올리브네트웍스 | CJ | java/spring/SI/커머스/ERP/IT아웃소싱/SCM/물류IT | 대기업IT서비스, 안정성 우선 |
| 올리브영(CJ올리브영) | CJ | java/spring/커머스/재고/POS/매장연동/옴니채널/뷰티/대량트래픽/오프라인연동/광복절세일/MSA전환 | 뷰티커머스 O2O 희소 도메인, 오프라인 연동 경험 가치 |
| 뱅크샐러드 | 독립 | kotlin/spring/마이데이터/금융/MyData/오픈뱅킹/신용/정산/ISMS | 마이데이터 선도, 규모 소 |
| 무신사 | 독립 | kotlin/spring/패션커머스/검색/추천/정산/재고/커뮤니티/브랜드입점 | 패션버티컬 1위 |
| KT | KT | java/spring/통신/IPTV/공공/레거시/엔터프라이즈/네트워크 | KT AX 대비 구조 보수적 |
| 11번가 | SK | java/spring/커머스/검색/추천/정산/재고/입점/오픈마켓 | SK계열 커머스, 경쟁 심화 |
| 빗썸 | 독립 | go/kotlin/java/거래소/실시간/매칭엔진/WebSocket/KYC/AML/암호화폐/주문장부 | 거래소 도메인, 규제 리스크 |

---

### E — 중소 성장 플랫폼 / 스타트업

| 회사/계열사 | 계열 | 핵심 스택/도메인 신호 | 평가 6축 특이점 |
|-------------|------|----------------------|----------------|
| 컬리(마켓컬리) | 독립 | kotlin/spring/새벽배송/물류/신선식품/재고/WMS/정산/배치 | 물류+커머스 도메인, 수익성 과도기 |
| 직방 | 독립 | java/kotlin/spring/부동산/지도/매물/실거래/공간데이터/중개플랫폼 | 부동산 버티컬 1위 |
| 리디 | 독립 | kotlin/spring/콘텐츠/DRM/구독/전자책/추천/CDN/크리에이터 | 콘텐츠 DRM 희소 도메인 |
| NHN | NHN | java/kotlin/spring/게임/커머스/클라우드/결제/NHN페이코/멀티도메인 | 다양한 도메인, 게임 레거시 |
| 마이리얼트립 | 독립 | kotlin/spring/여행/예약/글로벌/다국어/환율/항공/숙박API연동 | 여행 버티컬, 코로나 이후 회복세 |
| 버킷플레이스(오늘의집) | 독립 | ruby/rails/kotlin/spring/커머스/콘텐츠/커뮤니티/인테리어/UGC/추천 | Ruby 레거시+Kotlin 전환, UGC 도메인 |
| 원티드랩 | 독립 | kotlin/spring/채용/SaaS/매칭AI/B2B/HR테크/구독/API | HR테크 SaaS, 성장세 |
| 쏘카 | 독립 | kotlin/spring/모빌리티/차량/결제/예약동시성/IoT/차량제어/위치기반 | 모빌리티 IoT 도메인 |
| 에이블리 | 독립 | kotlin/spring/패션커머스/콘텐츠/추천/개인화/검색/크리에이터 | 여성패션 버티컬 |
| 라포랩스(스푼라디오) | 독립 | kotlin/spring/콘텐츠/오디오스트리밍/글로벌/라이브/CDN/후원경제 | 오디오스트리밍 도메인 |
| 와드 | 독립 | kotlin/spring/스포츠/데이터/경기분석/커뮤니티 | 스포츠테크 소규모 |

---

### F — 중소 SI / 솔루션 / 쇼핑몰

| 회사/계열사 | 계열 | 핵심 스택/도메인 신호 | 평가 6축 특이점 |
|-------------|------|----------------------|----------------|
| 카페24 | 독립 | php/java/spring/쇼핑몰솔루션/SaaS/멀티테넌시/입점/결제/PG연동 | 쇼핑몰SaaS 레거시 PHP |
| 가비아 | 독립 | java/spring/도메인등록/호스팅/클라우드/DNS/IDC운영 | 인프라·호스팅 도메인 |
| 중소 SI | 다수 | java/spring/legacy/jsp/oracle/svn/mybatis/공공/금융/제조SI | 레거시 경험, 기술문화 낮음 |

---

## 회사별 canonical signal 상세

아래 표는 `company-stack-mapper`가 참조하는 canonical signal 목록입니다.
각 회사의 slug는 mapper의 `company_signals` 키와 일치해야 합니다.

| 회사 slug | Canonical Signals (stack token + domain keyword) |
|-----------|--------------------------------------------------|
| `naver` | kotlin, java, spring-boot, large-scale-traffic, elasticsearch, redis, msa, ncp, 검색, 추천, 광고, 내부플랫폼 |
| `naver-cloud` | cloud-native, k8s, kubernetes, infra, IaaS, PaaS, DevOps, ncp, gpu, 클라우드 |
| `naver-financial` | kotlin, spring, 금융, 결제, 네이버페이, 정산, 보안, PCI-DSS |
| `dunamu` | go, kotlin, java, 블록체인, 암호화폐, upbit, 실시간거래, 지갑, 거래엔진, KYC, AML, 매칭엔진, WebSocket |
| `skt` | java, spring, kotlin, 통신, 에이닷, AI, 클라우드, 5G, 네트워크, msa |
| `line` | java, kotlin, spring-boot, kafka, grpc, msa, mysql, redis, multi-region, 글로벌트래픽, 다국어, 타임존, 메신저, 결제, 콘텐츠 |
| `samsung-dx` | kotlin, java, android, tizen, AI, bixby, 온디바이스ML, 글로벌, 임베디드 |
| `coupang` | java, kotlin, spring-boot, kafka, mysql, redis, aws, 정산, 결제, 물류, 대규모배치, msa, 분산트랜잭션, high-throughput |
| `hyundai-ict` | java, AUTOSAR, 자동차SW, 커넥티드카, OTA, 실시간, 모빌리티, 임베디드, c++, CAN |
| `baemin` | java, kotlin, spring, 실시간주문, 배차, 광고시스템, msa, 피크트래픽, kafka, redis, mysql, querydsl |
| `kakaobank` | kotlin, spring, 금융, 계좌, 이체, 여신, 코어뱅킹, 정산, 동시성, 이중지불방지, ISMS, 금융규제 |
| `toss-securities` | kotlin, spring, 주식, 채권, 증권, 트레이딩, 실시간호가, MTS, 정산, 금융규제, FIX프로토콜 |
| `toss-bank` | kotlin, spring, 인터넷은행, 여신, 수신, 코어뱅킹, 금융규제, 동시성, 분산트랜잭션 |
| `kakao` | kotlin, spring, msa, ddd, kafka, redis, mysql, grpc, 메시징, 커머스, 플랫폼 |
| `toss` | kotlin, spring, jpa, kafka, redis, 금융도메인, msa, event-driven, ddd, 테스트문화, 이중지불방지, 동시성 |
| `hyperconnect` | node, go, kotlin, webrtc, 실시간영상, 글로벌, AI, peer-to-peer, WebSocket, 스트리밍, 매칭알고리즘 |
| `kakao-sub` | kotlin, spring, msa, redis, 카카오엔터, 카카오모빌리티, 카카오페이지 |
| `danggn` | kotlin, go, spring-boot, redis, mysql, aws, 중고거래, event-driven, 거래안전, 신뢰시스템, 위치기반, 실시간알림 |
| `nexon` | c++, java, kotlin, spring-boot, redis, mysql, 게임서버, 라이브운영, 실시간, 글로벌, 어뷰징방지 |
| `samsung-sds` | java, spring, legacy, 엔터프라이즈, ERP, SI, 보안, ISMS, 공공, 금융SI, 제조IT |
| `hyundai-autoever` | java, AUTOSAR, 자동차SW, 커넥티드카, OTA, 실시간, 모빌리티, 임베디드, c++, CAN, 차량통신 |
| `lg-cns` | java, spring, 엔터프라이즈SI, 클라우드전환, 금융SI, 공공SI, aws, 클라우드, 디지털전환 |
| `ssg` | java, spring, 커머스, 신세계, 오프라인연동, 정산, 재고, 검색, 이커머스, 옴니채널 |
| `gmarket` | java, spring, 커머스, 경매, 정산, 대규모트래픽, 검색, 추천, 입점 |
| `lg-uplus` | java, spring, 통신, IPTV, 스트리밍, 미디어, 5G, 구독서비스, 네트워크 |
| `kream` | kotlin, spring, 한정판, 스니커즈, 커머스, 검수시스템, 정산, 재고, 실시간가격 |
| `toss-etc` | kotlin, spring, 토스페이먼츠, 토스플레이스, 결제 |
| `yanolja` | kotlin, spring, 숙박, 글로벌, 예약동시성, PMS, GDS, 다국어, OTA연동, 결제 |
| `ncsoft` | c++, java, 게임서버, MMO, 실시간, 라이브운영, AI, NLP, 글로벌서비스 |
| `krafton` | c++, unreal, 언리얼엔진, 게임서버, 실시간, 글로벌, 배틀그라운드, 피지컬연산 |
| `kt-ax` | kotlin, spring, AI, 통신, 클라우드, 디지털전환, MLOps, 데이터플랫폼 |
| `yogiyo` | kotlin, spring, 숙박, 예약동시성, OTA, 결제, 재고, msa |
| `netmarble` | java, kotlin, spring, 실시간, 게임서버, 광고플랫폼, 글로벌, 라이브운영 |
| `lotte-innovate` | java, spring, SI, 리테일, 유통, POS, 재고, ERP, 레거시전환 |
| `hanwha-systems` | java, c++, 국방SI, 엔터프라이즈, 방산, 보안, 항공전자 |
| `cj-olivenetworks` | java, spring, SI, 커머스, ERP, IT아웃소싱, SCM, 물류IT |
| `oliveyoung` | java, spring, 커머스, 재고, POS, 매장연동, 옴니채널, 뷰티, 대량트래픽, 오프라인연동, msa전환 |
| `banksalad` | kotlin, spring, 마이데이터, 금융, MyData, 오픈뱅킹, 신용, 정산, ISMS |
| `musinsa` | kotlin, spring, 패션커머스, 검색, 추천, 정산, 재고, 커뮤니티, 브랜드입점 |
| `kt` | java, spring, 통신, IPTV, 공공, 레거시, 엔터프라이즈, 네트워크 |
| `11st` | java, spring, 커머스, 검색, 추천, 정산, 재고, 입점, 오픈마켓 |
| `bithumb` | go, kotlin, java, 거래소, 실시간, 매칭엔진, WebSocket, KYC, AML, 암호화폐, 주문장부 |
| `kurly` | kotlin, spring, 새벽배송, 물류, 신선식품, 재고, WMS, 정산, 배치 |
| `zigbang` | java, kotlin, spring, 부동산, 지도, 매물, 실거래, 공간데이터, 중개플랫폼 |
| `ridi` | kotlin, spring, 콘텐츠, DRM, 구독, 전자책, 추천, CDN, 크리에이터 |
| `nhn` | java, kotlin, spring, 게임, 커머스, 클라우드, 결제, NHN페이코 |
| `myrealtrip` | kotlin, spring, 여행, 예약, 글로벌, 다국어, 환율, 항공, 숙박API연동 |
| `bucketplace` | ruby, rails, kotlin, spring, 커머스, 콘텐츠, 커뮤니티, 인테리어, UGC, 추천 |
| `wanted` | kotlin, spring, 채용, SaaS, 매칭AI, B2B, HR테크, 구독, API |
| `socar` | kotlin, spring, 모빌리티, 차량, 결제, 예약동시성, IoT, 차량제어, 위치기반 |
| `ably` | kotlin, spring, 패션커머스, 콘텐츠, 추천, 개인화, 검색, 크리에이터 |
| `raporlabs` | kotlin, spring, 콘텐츠, 오디오스트리밍, 글로벌, 라이브, CDN, 후원경제 |
| `cafe24` | php, java, spring, 쇼핑몰솔루션, SaaS, 멀티테넌시, 입점, 결제, PG연동 |
| `gabia` | java, spring, 도메인등록, 호스팅, 클라우드, DNS, IDC운영 |

---

## 평가 사용 지침

### 1. 이력서 tier auto-detection 기준

지원자의 과거 경력에서 회사명을 감지하여 tier를 추론합니다.

| 과거 경력 tier | 재직기간 | 추론 |
|---------------|---------|------|
| SS/S tier | ≥ 2년 | 고tier 경험 보유 — bigtech 기준 적용 권장 |
| SS/S tier | < 2년 | 다운시프트 가능성 — Open Questions로 이동 |
| AA/A tier | ≥ 1.5년 | 상위 중견 경험 — bigtech or midtier 상위 기준 |
| B/닷컴 tier | — | midtier-rubric 적용 |
| C tier 이하 | — | midtier-rubric 적용, 도메인 가중 |

**추론 방법**: 이력서에서 회사명을 Grep → 본 파일 조회 → tier 배정.
tier를 명시적으로 확인할 수 없는 경우 bigtech 기준 적용 (high bar 원칙).

### 2. 지원 대상 tier에 따른 rubric 선택

| 지원 대상 | 적용 rubric |
|----------|------------|
| SS + S + AA tier | `bigtech-rubric.md` |
| A + B + 닷컴 tier | 상황에 따라 `bigtech-rubric.md` 또는 `midtier-rubric.md` — judge 판단 |
| C + D + E + F tier | `midtier-rubric.md` |

### 3. tier=ranked 시 상세 매칭

`tier=ranked`가 명시적으로 요청된 경우, 본 파일의 전체 회사 목록을 참조하여
SS~B+닷컴 범위 개별 회사에 대한 5점 매칭을 수행합니다 (고비용 — 사용자 명시 요청 시에만 활성화).
C~F tier 회사는 `midtier-rubric.md` 카테고리 기반 평가로 처리합니다.

**근거 라인 인용 규칙**: 점수 ≥ 3은 반드시 이력서 line_ref 인용. 근거 없으면 `?/5`.

### 4. 다운시프트/업시프트 감지

- **다운시프트** (고tier 출신 → 저tier 지원): 오버스펙/단기 퇴사 리스크를 감점 사유로 기록 금지. 대신 Open Questions: "왜 다운시프트하는가", "연봉 기대치가 해당 tier 밴드와 맞는가".
- **업시프트** (저tier 출신 → 고tier 지원): 평가 기준을 상향. 스택/도메인 gap을 MAJOR 이상으로 지적 가능.
- **오버스펙/언더스펙 리스크**: 감점 금지 — Open Questions로 이동.

### 5. 유효 기간 및 업데이트

본 파일은 **2026년 기준**입니다. Blind 커뮤니티 평판, 기업 인수합병, 신규 공채 정책 변화 시
해당 tier 행을 수정하십시오. tier 변동 이력은 아래 변경 이력 섹션에 기록합니다.

---

## 변경 이력

| 버전 | 일자 | 변경 내용 |
|------|------|----------|
| v1.0 | 2026-04-14 | 최초 작성 — Blind 2026 11-tier 기준, ~40개 회사, 올리브영 D tier 독립 항목으로 추가 |
