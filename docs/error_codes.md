# GhostPass SDK — 에러 코드 정의

> **최종 업데이트** 2026년 7월 15일

---

## 목차

1. [에러 코드 체계](#1-에러-코드-체계)
2. [User App SDK](#2-user-app-sdk)
3. [Kiosk SDK](#3-kiosk-sdk)

---

## 1. 에러 코드 체계

### 1.1 에러 코드 형식

모든 에러는 `GPxxx` 형식의 코드를 가지며, 로그에는 내부 추적 코드가 함께 출력됩니다.

```
GP103(IN-107)
─┬── ──┬────
 │     └─ Internal 코드 (디버깅·기술 지원용)
 └─ External 코드 (파트너사 분기 처리용)
```

- **External 코드 (`GPxxx`)** — 파트너사에서 분기 처리에 사용합니다.
- **Internal 코드 (`IN-xxxx`)** — GhostPass 기술 지원 문의 시 함께 전달해 주세요.

### 1.2 에러 코드 대역

User App SDK와 Kiosk SDK는 **독립된 SDK**이므로 동일한 GP 코드 번호가 존재할 수 있습니다.  
반드시 **SDK 유형을 구분**하여 참조하세요.

---

## 2. User App SDK

### 2.1 GP0xx — 백그라운드 서비스 (`onServiceError`)

비콘 탐지 및 인증 과정에서 SDK가 자율적으로 발생시키는 에러입니다.  
`NotificationCenter` (iOS) 또는 콜백 리스너 (Android)를 통해 수신합니다.

| 에러 코드 | 설명 | 권장 대응 |
|-----------|------|----------|
| GP001 | 블루투스를 활성화해주세요. | 블루투스 ON 안내 |
| GP002 | 블루투스 권한이 필요합니다. | 설정 화면으로 이동 안내 |
| GP003 | 위치 서비스 권한이 필요합니다. | 설정 화면으로 이동 안내 |
| GP004 | 위치 서비스 권한이 부족합니다. | 설정에서 '항상 허용'으로 변경 안내 |
| GP005 | 인증 정보를 확인할 수 없습니다. | initialize() 재시도 |
| GP006 | 네트워크 연결을 확인해주세요. | 네트워크 상태 확인 안내 |
| GP007 | 생체 정보가 등록되어 있지 않습니다. | `registerBioData(imageBytes:)` 완료 후 `startMonitoring()` 재호출 |

> `GP007`은 iOS User App SDK의 `startMonitoring()` 호출 시 전달됩니다.

### 2.2 GP1xx — `initialize(apiKey:)`

| 에러 코드 | 설명 | 권장 대응 |
|-----------|------|----------|
| GP101 | 초기화를 실패했습니다. | 일정 시간 후 재호출 |
| GP102 | SDK 버전이 최신이 아닙니다. | SDK 업데이트 필요 |
| GP103 | 요청 파라미터가 올바르지 않습니다. | API Key 확인 후 재호출 |

### 2.3 GP2xx — `registerBioData(imageBytes:)` / `removeBioData()`

| 에러 코드 | 설명 | 권장 대응 |
|-----------|------|----------|
| GP201 | 생체 데이터 등록에 실패했습니다. | 생체 데이터 등록 재시도 |
| GP202 | 생체 데이터 삭제에 실패했습니다. | 생체 데이터 삭제 재시도 |
| GP203 | 입력 이미지가 비어 있거나 손상되었습니다. | 이미지 데이터를 확인한 뒤 다시 호출 |
| GP204 | 라이브니스 검증을 통과하지 못했습니다. | 실제 이미지 데이터로 시도 |

### 2.4 GP3xx — `reset()`

| 에러 코드 | 설명 | 권장 대응 |
|-----------|------|----------|
| GP301 | 초기 상태 복구에 실패했습니다. | 앱 재시작 후 `initialize()` 재호출 |

### 2.5 GP4xx — `delegateAuthSession(session:)`

| 에러 코드 | 설명 | 권장 대응 |
|-----------|------|----------|
| GP401 | 핸즈프리 인증 처리에 실패했습니다. | Push payload 및 유저앱 내 생체 데이터 저장 여부 확인 후 재시도 |

### 2.6 GP9xx — 서버

| 에러 코드 | 설명 | 권장 대응 |
|-----------|------|----------|
| GP901 | SDK 서비스를 찾을 수 없습니다. | GhostPass 담당자에게 서비스 등록 확인 |
| GP902 | 비활성화된 SDK 서비스입니다. | GhostPass 담당자에게 서비스 활성화 요청 |
| GP903 | 이미 사용 중인 서비스 코드입니다. | GhostPass 담당자에게 문의 |
| GP904 | 이미 사용 중인 API Key입니다. | GhostPass 담당자에게 문의 |
| GP905 | 서버의 응답이 비정상적입니다. | 일정 시간 후 재호출 |
| GP906 | 내부 처리 중 오류가 발생했습니다. | initialize() 재시도 |

---

## 3. Kiosk SDK

> 적용 대상은 출입 통제용 `gopass-kiosk-sdk-dev` 1.1.0입니다. 이전 버전에서는 일부 결과와 코드가 다를 수 있습니다.

### 3.1 오류 확인 방법

| 앱이 받은 값 | 확인할 항목 | 다음 단계 |
|---|---|---|
| `GoPassSdkException` | `code` | [초기화](#32-초기화) 또는 [공통 오류](#33-공통-오류)에서 GP 코드를 확인하세요. |
| `GoPassAuthResult.PrecheckGuide` | `reasons` | [얼굴 인식 안내](#34-얼굴-인식-안내)에 따라 사용자에게 다음 동작을 안내하세요. |
| `GoPassAuthResult.ServerAuthFailed` | `errorCode.externalCode` | [얼굴 인증](#35-얼굴-인증) 또는 [휴대폰 인증](#36-휴대폰-인증)에서 재시도 방법을 확인하세요. |

표의 GP 번호 옆에는 공개 `ErrorCode` 열거형 이름을 표시했습니다. 앱에서는 메시지 문구 대신 코드로 분기하세요. 알 수 없는 코드가 오면 인증을 승인하지 말고 다시 시도하도록 안내하세요.

`GoPassSdkException`과 `ServerAuthFailed` 모두 `causeCode`가 있으면 기술 지원 문의 시 함께 전달해 주세요. 이 값은 `null`일 수 있습니다. 앱에서는 예외의 `code` 또는 인증 실패 결과의 `errorCode`로 분기하세요.

[유저 앱 SDK](#2-user-app-sdk)는 같은 GP 번호를 다른 의미로 사용할 수 있습니다.

### 3.2 초기화

`initialize()`가 실패하면 아래 표와 [공통 오류](#33-공통-오류)의 조치를 확인하세요.

| 에러 코드 | 설명 | 권장 대응 |
|-----------|------|----------|
| GP001 (`INVALID_ARGUMENT`) | 파라미터 누락 또는 형식 오류 | 입력값 수정 후 재호출 |
| GP002 (`KIOSK_ALREADY_ENROLLED`) | 이미 등록된 키오스크 | 관리자에게 등록 상태 확인 |
| GP003 (`KIOSK_NOT_FOUND`) | 미등록 키오스크 ID | 관리자에게 등록 요청 |
| GP004 (`KIOSK_INACTIVE`) | 비활성 상태의 키오스크 | 관리자에게 활성화 요청 |
| GP005 (`KIOSK_INVALID_ID_FORMAT`) | 키오스크 ID 규격 불일치 | ID 수정 후 재호출 |
| GP006 (`INIT_FAILED`) | 비콘 송출 시작 실패 등 초기화 오류 또는 초기화 전 인증 API, `connectedDeviceIds`, `reset()` 사용 | `initialize()` 성공 후 사용. 비콘 송출 실패 시 블루투스 상태와 권한 확인 |
| GP007 (`BLUETOOTH_DISABLED`) | 블루투스가 꺼져 있음 | 블루투스를 켠 후 재시도 |
| GP008 (`BLUETOOTH_PERMISSION_DENIED`) | 블루투스 권한 부족 | Android 12 이상에서 `BLUETOOTH_ADVERTISE` 런타임 권한을 허용한 뒤 초기화 재시도 |
| GP009 (`BLUETOOTH_UNSUPPORTED_DEVICE`) | 블루투스 비콘 송출 미지원 기기 | 비콘 송출을 지원하는 기기 사용 |
| GP010 (`KIOSK_DUPLICATED_MAJOR_MINOR`) | 같은 major/minor 조합을 이미 다른 키오스크가 사용 중 | 관리자에게 BeaconConfig 재발급 요청 |

### 3.3 공통 오류

| 에러 코드 | 설명 | 권장 대응 |
|---|---|---|
| GP901 (`NETWORK_ERROR`) | 네트워크 연결 또는 요청 처리 실패 | 기기 연결 상태를 확인하고 연결이 복구되면 재시도 |
| GP902 (`SERVER_ERROR`) | 서버 응답 오류 또는 요청 인증 실패 | 일시적인 오류라면 잠시 후 재시도. 반복되면 기술 지원 문의 |
| GP903 (`INVALID_API_KEY`) | API Key 인증 실패 | 자동 재시도를 중단하고 발급받은 키와 적용 환경 확인 |
| GP904 (`INTERNAL_ERROR`) | SDK 처리 오류 | 재시도 후 같은 오류가 발생하면 기술 지원 문의 |
| GP905 (`RESET_FAILED`) | `reset()` 실패 | 초기화를 다시 시도하고 반복되면 앱 재시작 |
| GP999 (`UNKNOWN`) | 알 수 없는 오류를 위한 코드. 1.1.0의 출입 통제 API에서 직접 반환하지 않음 | 기술 지원 문의 |

### 3.4 얼굴 인식 안내

`PrecheckGuide`는 최종 인증 결과가 아닙니다. `reasons`에 따라 안내를 표시하세요. 얼굴 인증은 `detection()`, 휴대폰 인증 준비는 `preparePhoneAuth()`에 다음 프레임을 전달하세요. `submitPhoneAuth()`에서 `ALREADY_IN_PROGRESS`를 받으면 진행 중인 인증 결과를 기다리세요.

라이브니스 검사는 기본적으로 꺼져 있습니다. `GoPassKioskSdk.setLivenessEnabled(true)`로 켜면 프레임 수집 중에는 `ALREADY_IN_PROGRESS`, 검사 기준에 미달하면 `LIVENESS_NOT_CONFIRMED`, 연속 3회 실패하면 `ServerAuthFailed`의 `GP104`를 받습니다.

| FailReason | UI 가이드 메시지 (예시) | 권장 대응 |
|------------|----------------------|----------|
| `NO_FACE` | 얼굴이 인식되지 않았어요. 카메라를 바라봐주세요 | 다음 프레임에서 재호출 |
| `INVALID_POSE_ROLL` | 고개를 삐딱하지 않게 똑바로 세워주세요 | 다음 프레임에서 재호출 |
| `INVALID_POSE_PITCH` | 고개를 숙이거나 들지 말고 정면을 봐주세요 | 다음 프레임에서 재호출 |
| `INVALID_POSE_YAW` | 옆을 보지 말고 카메라 렌즈를 봐주세요 | 다음 프레임에서 재호출 |
| `INVALID_POSITION` | 얼굴을 화면 중앙에 위치시켜주세요 | 다음 프레임에서 재호출 |
| `INVALID_SIZE_MAX` | 화면에서 한 걸음 뒤로 물러나주세요 | 다음 프레임에서 재호출 |
| `INVALID_SIZE_MIN` | 카메라 쪽으로 한 걸음만 다가와주세요 | 다음 프레임에서 재호출 |
| `LOW_FACE_QUALITY` | 얼굴이 선명하지 않습니다. 잠시 멈춰주세요 | 다음 프레임에서 재호출 |
| `LOW_LANDMARK_CONFIDENCE` | 조금만 더 또렷하게 보여주세요 | 다음 프레임에서 재호출 |
| `NO_SESSION` | 인증 대기자가 존재하지 않습니다 | 얼굴 인증에서만 반환. 다음 프레임에서 재확인 |
| `LIVENESS_NOT_CONFIRMED` | 실제 사람인지 확인 중입니다. 잠시 멈춰주세요 | 다음 프레임에서 재호출 |
| `ALREADY_IN_PROGRESS` | 인증을 진행하고 있습니다... | 프레임은 순차 전달하고 제출 요청은 중복 호출하지 않음 |
| `OOM` | 메모리가 부족합니다. 다시 시도해주세요 | 프레임 해상도를 낮춘 뒤 재호출 |
| `UNKNOWN` | 일시적인 오류입니다. 잠시 후 다시 시도해주세요 | 다음 프레임에서 재호출 |

### 3.5 얼굴 인증

`detection()`이 `Authenticating`을 반환하면 인증이 진행 중입니다. 카메라 프레임 전달을 계속하세요. 이후 호출에서 `Success`가 반환되면 인증을 승인하고, `ServerAuthFailed`가 반환되면 아래 표에 따라 처리하세요.

| 에러 코드 | 설명 | 권장 대응 |
|---|---|---|
| GP101 (`AUTH_TIMEOUT`) | 인증 결과 대기 시간 7초 초과 | 시간 초과를 알리고 다시 인증하도록 안내 |
| GP102 (`AUTH_REJECTED`) | 기한 전에 모든 인증 대상이 거절하거나 인증에 실패함 | 실패를 알리고 다시 인증하도록 안내 |
| GP103 (`AUTH_ERROR`) | 인증 흐름 오류 | 초기화 상태를 확인한 후 다시 시도 |
| GP104 (`LIVENESS_FAILED`) | 라이브니스 검사 연속 3회 실패 | 인증 실패 안내 |
| GP901 (`NETWORK_ERROR`) | 네트워크 연결 불안정 | 연결 복구 후 다음 프레임으로 재시도 |
| GP904 (`INTERNAL_ERROR`) | 인증 처리 오류 | 다시 시도하고 반복되면 기술 지원 문의 |

연결이 불안정하면 얼굴 검증을 시작하기 전에도 `GP901`을 받을 수 있습니다.

### 3.6 휴대폰 인증

`preparePhoneAuth()`의 `Success`는 준비가 끝났다는 뜻이며 `deviceId`는 빈 문자열입니다. 인증할 사용자의 `deviceId`로 `submitPhoneAuth(deviceId)`를 호출하고 이 단계에서 `Success`를 받은 경우에만 승인하세요. 두 API는 호출 안에서 결과를 확정하며 `Authenticating`을 반환하지 않습니다. 초기화 전이나 `reset()` 완료 후에 호출하면 `GP006` 예외가 발생합니다.

| 에러 코드 | 설명 | 권장 대응 |
|---|---|---|
| GP101 (`AUTH_TIMEOUT`) | 인증 결과 대기 시간 8초 초과 | `preparePhoneAuth()`부터 다시 진행 |
| GP102 (`AUTH_REJECTED`) | 인증 거절 또는 인증 실패 | 실패를 안내하고 `preparePhoneAuth()`부터 다시 진행 |
| GP103 (`AUTH_ERROR`) | 인증 준비가 되지 않았거나 인증 흐름에 오류 발생 | 초기화 상태를 확인하고 `preparePhoneAuth()`부터 다시 진행 |
| GP104 (`LIVENESS_FAILED`) | `preparePhoneAuth()`에서 라이브니스 검사 연속 3회 실패 | 인증 실패 안내 |
| GP201 (`PHONE_AUTH_LANDMARK_EXPIRED`) | 얼굴 정보 준비 후 30초가 지나 유효 시간 만료 | `preparePhoneAuth()`로 얼굴을 다시 촬영 |
| GP901 (`NETWORK_ERROR`) | 준비 또는 제출 중 연결 단절, 세션 요청 실패 | 연결 복구 후 다시 준비 |
| GP902 (`SERVER_ERROR`) | 제출 중 서버 응답 오류 또는 요청 인증 실패 | 일시적 오류라면 잠시 후 다시 준비 |
| GP903 (`INVALID_API_KEY`) | 제출 중 API Key 인증 실패 | 자동 재시도를 중단하고 키와 적용 환경 확인 |
| GP904 (`INTERNAL_ERROR`) | 제출 중 세션 구성 또는 인증 처리 실패 | 다시 준비하고 반복되면 기술 지원 문의 |

- `preparePhoneAuth()` 성공 후 30초 이내에 `submitPhoneAuth(deviceId)`를 호출하세요.
- 유효 시간이 만료되거나 인증에 실패해 다시 시도할 때는 `preparePhoneAuth()`부터 진행하세요.
- 인증이 진행 중이면 중복 제출하지 말고 진행 중인 요청의 결과를 기다리세요.

---

*© GhostPass AI. All rights reserved.*
