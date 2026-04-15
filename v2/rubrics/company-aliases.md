# Company Aliases & Subsidiary Resolution

> **목적**: 이력서에 등장하는 모호한 회사명을 canonical slug로 해소합니다.
> **권위**: `tier-ranking-2026.md`가 tier 배정의 단일 참조 소스입니다. 본 파일은 slug 해소 전용입니다.
> **사용처**: `company-stack-mapper` Step 0 (매핑 전 alias 해소), `resume-reviewer-judge` Phase 3/5 (다운시프트/업시프트 판정 전 계열사 분리).

---

## 토스 (Toss) family

| 이력서 표기 예시 | canonical slug | tier |
|-----------------|---------------|------|
| 토스 / 비바리퍼블리카 / 토스 본사 | `toss` | A |
| 토스증권 / 토스Securities / Toss Securities | `toss-securities` | AA |
| 토스뱅크 / 토스Bank / Toss Bank | `toss-bank` | AA |
| 토스페이먼츠 / 토스Payments / Toss Payments | `toss-payments` | C |
| 토스인슈어런스 / 토스플레이스 / 기타 토스 계열 | `toss-other` | C |

**확신 근거 (도메인 키워드)**:
- "여수신", "수신", "여신", "코어뱅킹", "인터넷은행" → `toss-bank`
- "위탁매매", "주식", "채권", "트레이딩", "호가", "MTS", "FIX프로토콜" → `toss-securities`
- "결제대행", "PG", "토스페이먼츠", "가맹점" → `toss-payments`
- 단서 없을 경우 → `toss` (본사)로 기본 매핑 + Open Question: "토스 본사/계열사 구분 필요"

---

## 카카오 (Kakao) family

| 이력서 표기 예시 | canonical slug | tier |
|-----------------|---------------|------|
| 카카오 / 카카오코퍼레이션 / Kakao Corp / 카카오 본사 | `kakao` | A |
| 카카오페이 / KakaoPay | `kakaopay` | AA |
| 카카오뱅크 / KakaoBank | `kakaobank` | AA |
| 카카오엔터프라이즈 / 카카오모빌리티 / 카카오게임즈 / 카카오브레인 / 카카오스타일 / 카카오페이지 | `kakao-sub` | B |

**확신 근거 (도메인 키워드)**:
- "간편결제", "카카오페이", "결제", "보험" → `kakaopay`
- "계좌", "이체", "여신", "수신", "코어뱅킹", "ISMS" → `kakaobank`
- "모빌리티", "대리", "퀵서비스", "카카오T" → `kakao-sub` (카카오모빌리티)
- "게임", "배틀" → `kakao-sub` (카카오게임즈)
- 단서 없을 경우 → `kakao` (본사)로 기본 매핑 + Open Question: "카카오 본사/계열사 구분 필요"

---

## 네이버 (Naver) family

| 이력서 표기 예시 | canonical slug | tier |
|-----------------|---------------|------|
| 네이버 / NAVER 본사 / NAVER Corp | `naver` | SS |
| 네이버클라우드 / NCP / Naver Cloud Platform | `naver-cloud` | SS |
| 네이버파이낸셜 / 네이버페이 / Naver Financial | `naver-financial` | SS |
| 라인플러스 / LINE / LINE Plus | `line` | S |
| 크림 / KREAM | `kream` | 닷컴 |
| 스노우 / 네이버제트 / 기타 네이버 손자회사 | `naver-grandchild` | B~닷컴 |

**확신 근거 (도메인 키워드)**:
- "클라우드", "IaaS", "PaaS", "k8s", "NCP", "GPU 클러스터" → `naver-cloud`
- "네이버페이", "정산", "PCI-DSS", "금융" → `naver-financial`
- "메신저", "라인", "글로벌", "다국어", "타임존", "multi-region" → `line`
- "한정판", "스니커즈", "검수", "KREAM" → `kream`
- 단서 없을 경우 → `naver` (본사)로 기본 매핑 + Open Question: "네이버 본사/계열사 구분 필요"

---

## 삼성 (Samsung) family

| 이력서 표기 예시 | canonical slug | tier |
|-----------------|---------------|------|
| 삼성전자 / 삼성전자 DX / 삼성전자 MX / 삼성전자 VD / 삼성전자 DA / 삼성전자 가전 / 삼성전자 영상디스플레이 | `samsung-dx` | S |
| 삼성SDS / Samsung SDS | `samsung-sds` | B |
| 삼성생명 IT / 삼성화재 IT / 삼성증권 IT | `samsung-finance-it` | B |

**확신 근거 (도메인 키워드)**:
- "Android", "Tizen", "Bixby", "온디바이스ML", "임베디드", "스마트TV", "가전", "MX사업부" → `samsung-dx`
- "ERP", "SI", "엔터프라이즈", "금융SI", "공공SI", "ISMS" → `samsung-sds`
- 단서 없을 경우 → `samsung-dx` 기본 매핑 + Open Question: "삼성전자 사업부 / SDS / 금융 IT 구분 필요"

---

## 현대/기아 (Hyundai/Kia) family

| 이력서 표기 예시 | canonical slug | tier |
|-----------------|---------------|------|
| 현대차 ICT / 현대자동차 ICT본부 / 기아 ICT / 기아자동차 ICT본부 | `hyundai-ict` | S |
| 현대오토에버 / Hyundai AutoEver / 현대AutoEver | `hyundai-autoever` | B |
| 현대오토에버 자회사 / 현대오토에버 협력사 IT | `hyundai-autoever` | B |

**확신 근거 (도메인 키워드)**:
- "커넥티드카", "OTA", "AUTOSAR", "CAN", "차량제어", "자율주행" → `hyundai-ict` 또는 `hyundai-autoever` (규모/소속 단서 추가 필요)
- "ICT본부", "사내" → `hyundai-ict`
- "오토에버", "AutoEver", "아웃소싱" → `hyundai-autoever`

---

## LG family

| 이력서 표기 예시 | canonical slug | tier |
|-----------------|---------------|------|
| LG CNS / LG씨엔에스 | `lg-cns` | B |
| LG유플러스 / LGU+ / LG U+ | `lg-uplus` | 닷컴 |
| LG전자 / LG Electronics | `lg-electronics` | midtier |

**확신 근거 (도메인 키워드)**:
- "SI", "공공SI", "금융SI", "클라우드 전환", "디지털전환", "엔터프라이즈" → `lg-cns`
- "통신", "IPTV", "5G", "구독", "미디어" → `lg-uplus`
- "가전", "스마트홈", "ThinQ" → `lg-electronics`

---

## CJ family

| 이력서 표기 예시 | canonical slug | tier |
|-----------------|---------------|------|
| CJ올리브네트웍스 / CJ Olivenetworks | `cj-olivenetworks` | D |
| CJ올리브영 / 올리브영 / CJ Olive Young | `oliveyoung` | D |
| CJ대한통운 IT / CJ Logistics IT | `cj-logistics-it` | midtier 물류 |

**주의**: CJ올리브네트웍스(IT서비스)와 CJ올리브영(뷰티 커머스)은 별개 법인입니다. 도메인 키워드로 반드시 분리하십시오.

**확신 근거 (도메인 키워드)**:
- "뷰티", "올리브영", "매장연동", "O2O", "POS", "옴니채널" → `oliveyoung`
- "IT아웃소싱", "SCM", "ERP", "물류IT" → `cj-olivenetworks`
- "배송", "WMS", "풀필먼트", "대한통운" → `cj-logistics-it`

---

## Rules

1. **기본 매핑 원칙**: 이력서에 모회사명만 있고 계열사 구분 단서가 없으면 → 가장 일반적인 slug에 매핑 + Open Question 추가.
   - 예: "토스에서 4년" (계열사 단서 없음) → `toss` (본사) + Open Question: "토스 본사/계열사 구분 필요"

2. **확신 기준**: 팀명, 도메인 키워드, 사업부명 중 1개 이상이 이력서에 명시된 경우에만 하위 계열사 slug로 확정한다. 추측으로 계열사를 단정하지 않는다.

3. **tier 판정 금지**: 단순 모회사명만으로 tier를 판정하지 않는다. 반드시 slug까지 확정 후 `tier-ranking-2026.md`에서 해당 slug의 tier를 조회한다.
   - 잘못된 예: "토스 출신 → A tier" (토스증권이면 AA, 토스페이먼츠면 C)
   - 올바른 예: slug 확정 → `tier-ranking-2026.md` 조회 → tier 확정

4. **Open Question 형식**: `"[회사명] 본사/계열사 구분 필요 — [확신 근거가 될 키워드] 확인 요망"`
