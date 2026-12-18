# GhostPass Android 키오스크 SDK — 개발자 문서

> **버전** 1.1.0 · **지원 플랫폼** Android API 23+ · **배포 형식** Maven repository
> **최종 업데이트** 2026년 12월 18일

---

## 목차

1. [개요](#1-개요)
2. [설치](#2-설치)
3. [사전 준비](#3-사전-준비)
4. [API Reference](#4-api-reference)
5. [운영 및 연동 주의사항](#5-운영-및-연동-주의사항)
6. [에러 처리](#6-에러-처리)
7. [FAQ](#7-faq)

---

## 1. 개요

### 1.1 GhostPass 키오스크 SDK란?

GhostPass 키오스크 SDK는 Android 키오스크 단말에 비접촉 얼굴 인증을 통합하기 위한 보안 SDK입니다. 인증 준비, 얼굴 검출, Liveness Detection, 얼굴 특징 추출, 서버 인증 연동을 SDK 내부에서 처리합니다.

초기화가 끝나면 인증 방식에 따라 다음 API를 사용합니다.

| 작업 | `GoPassKioskSdk` 호출 |
|---|---|
| 초기화 | `initialize(context, apiKey, kioskId, beaconConfig)` |
| 얼굴 인증 | 프레임마다 `detection()` 호출 |
| 휴대폰 인증 | `preparePhoneAuth()` 성공 후 `submitPhoneAuth(deviceId)` 호출 |
| 인증 대기 기기 확인 | `connectedDeviceIds` 구독 |
| 라이브니스 설정 | `setLivenessEnabled(enabled)`로 설정하고 `livenessEnabled`로 확인 |
| 자원 정리 | `reset()` |

### 1.2 주요 기능

| 기능 | 설명 |
|------|------|
| 근접 인증 지원 | 사용자 앱이 키오스크 인근에서 인증을 시작할 수 있도록 필요한 준비를 지원 |
| 얼굴 인증 | 카메라 프레임에서 얼굴 검출, 라이브니스 검사(선택), 특징 추출, 서버 인증까지 수행 |
| 휴대폰 인증 | 얼굴을 먼저 촬영한 뒤 `deviceId` 기반 단일 세션 인증 수행 |
| 인증 준비 상태 관리 | 초기화 후 인증에 필요한 서버 연동 상태를 SDK가 자동으로 유지 |
| 자동 복구 | 네트워크나 블루투스 상태 변화 시 필요한 기능을 자동으로 다시 활성화 |

### 1.3 동작 흐름

```text
① 서비스 등록 (1회)
   GhostPass 담당자에게 키오스크 정보 전달
   → API Key · KioskId · BeaconConfig 수령

② SDK 초기화 (앱 실행 시 1회)
   initialize()
   → 필요 시 키오스크 등록
   → 얼굴 인증 기능 준비
   → 근접 인증 기능 활성화
   → 인증 준비 완료

③ 얼굴 인증
   detection()
   → 얼굴 검출
   → 라이브니스 검사(활성화한 경우)
   → 특징 추출
   → Authenticating 반환 후 다음 프레임도 계속 전달
   → 이후 detection() 호출에서 최종 결과 확인

④ 휴대폰 인증
   preparePhoneAuth()
   → 얼굴 검증 및 휴대폰 인증 준비
   submitPhoneAuth(deviceId)
   → 휴대폰 인증 요청 및 결과 확인
```

### 1.4 실행 환경과 빌드 기준

| 항목 | 값 |
|------|----|
| Android `minSdk` | 23 |
| Android `compileSdk` | SDK 빌드 기준 35 |
| Kotlin | 2.1+ 권장 |
| Java / JVM | 17 |
| 네이티브 ABI | `arm64-v8a` |
| 카메라 입력 | NV21 포맷 프레임 |
| 블루투스 | BLE 비콘 송출 지원 |
| 최초 등록 | 네트워크 연결 및 Google Play 기기 무결성 확인이 가능한 환경 |

### 1.5 런타임 권한

Maven으로 SDK를 추가하면 아래 두 권한은 앱의 Manifest에 자동으로 병합됩니다. 앱에서는 사용 전에 허용 여부를 확인하고, 권한이 없으면 요청하세요.

| 권한 | 대상 | 확인 시점 |
|---|---|---|
| `BLUETOOTH_ADVERTISE` | Android 12 이상 | `initialize()` 호출 전 |
| `CAMERA` | Android 6 이상 | 얼굴 인증 또는 휴대폰 인증 준비를 위해 카메라를 열기 전 |

---

## 2. 설치

### 2.1 Maven 저장소 설정

파트너사 SDK는 모두 Public Pages 저장소를 사용합니다.

`settings.gradle.kts`

```kotlin
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
        maven {
            url = uri("https://ghostpass-ai.github.io/ghostpass-sdk-distribution-dev/kiosk-sdk")
        }
    }
}
```

### 2.2 SDK 의존성 추가

`app/build.gradle.kts`에 다음 의존성을 추가하세요.

```kotlin
dependencies {
    implementation("com.ghostpass:gopass-kiosk-sdk-dev:1.1.0")

    // 앱에서 코루틴과 CameraX 예제를 사용할 때 기존 의존성이 없으면 추가
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.9.0")
    implementation("androidx.camera:camera-core:1.4.1")
}
```

서버 통신에 필요한 `android.permission.INTERNET`이 앱의 Manifest에 없으면 추가하세요. 런타임 요청은 필요하지 않습니다.

---

## 3. 사전 준비

### 3.1 서비스 등록 및 API Key 발급

GhostPass 담당자에게 다음 정보를 전달합니다.

| 항목 | 예시 |
|------|------|
| 회사명 | (주)고스트패스 |
| 서비스명 | A사 편의점 페이 |
| 환경 | `dev` / `prod` |
| 담당자 이메일 | `dev@company.com` |
| Android `minSdk` | `23` |

발급 정보:

| 항목 | 설명 |
|------|------|
| `API Key` | SDK 초기화에 사용 |
| `KioskId` | 키오스크 고유 식별자 |
| `BeaconConfig` | 근접 인증 기능 설정값 |
| Maven 저장소 주소 | 환경별 저장소 URL |
| Artifact 좌표 | 환경별 dependency 좌표 |

현재 배포 경로 기준 예시는 아래와 같습니다.

| 구분 | 저장소 | Artifact |
|------|--------|----------|
| 파트너사용 | `https://ghostpass-ai.github.io/ghostpass-sdk-distribution-dev/kiosk-sdk` | `com.ghostpass:gopass-kiosk-sdk-dev:1.1.0` |

### 3.2 API Key 관리

아래 예제의 `BuildConfig.GHOSTPASS_API_KEY`는 앱의 빌드 설정에서 정의한 필드입니다. API Key를 소스 코드에 하드코딩하지 말고 `local.properties`, CI secret, 또는 안전한 런타임 주입 방식을 사용하세요.

```properties
GHOSTPASS_API_KEY=gp_dev_xxxxxxxxxxxxxxxxx
```

```kotlin
GoPassKioskSdk.initialize(
    context = applicationContext,
    apiKey = BuildConfig.GHOSTPASS_API_KEY,
    kioskId = kioskId,
    beaconConfig = beaconConfig
)
```

### 3.3 KioskId · BeaconConfig

#### KioskId

| 필드 | 타입 | 설명 |
|------|------|------|
| `svc` | `String` | 서비스 코드 |
| `region` | `String` | 지역 코드 |
| `branch` | `String` | 지점 코드 |
| `seq` | `String` | 단말 순번 |

#### BeaconConfig

| 필드 | 타입 | 설명 | 범위 |
|------|------|------|------|
| `uuid` | `String` | 표준 UUID 형식 | UUID 문자열 |
| `major` | `Int` | 발급받은 설정값 | `0..65535` |
| `minor` | `Int` | 발급받은 설정값 | `0..65535` |

API Key와 `KioskId`의 각 필드는 공백일 수 없습니다. UUID는 8-4-4-4-12자리의 16진수 형식으로 전달하세요.
필수 입력값이 비어 있거나 UUID 형식 또는 major/minor 범위가 맞지 않으면 `GP001`이 발생합니다. 서버에서 키오스크 ID 규격을 거부하면 `GP005`, API Key 인증에 실패하면 `GP903`을 받습니다.

---

## 4. API Reference

### 4.1 `initialize()`

```kotlin
@Throws(GoPassSdkException::class)
suspend fun initialize(
    context: Context,
    apiKey: String,
    kioskId: KioskId,
    beaconConfig: BeaconConfig
): Boolean
```

| 파라미터 | 타입 | 설명 |
|----------|------|------|
| `context` | `Context` | `applicationContext` 권장 |
| `apiKey` | `String` | 발급받은 API Key |
| `kioskId` | `KioskId` | 키오스크 식별자 |
| `beaconConfig` | `BeaconConfig` | 근접 인증 기능 설정 |

반환:

- `true`: 초기화 성공

동작:

- 입력값 검증
- 필요 시 키오스크 등록
- 얼굴 인증 기능 준비
- 근접 인증 기능 활성화
- 인증 가능 상태 준비

특징:

- 멱등성을 보장합니다. 동시에 여러 번 호출되어도 실제 초기화는 한 번만 수행됩니다.
- 실패 시 내부 상태를 정리하고 재시도가 가능합니다.

### 4.2 서버 연결 동작

`initialize()` 성공 후 인증 준비 상태와 서버 연결은 SDK가 자동 관리합니다.

연결이 일시적으로 불안정해지면 SDK가 복구를 시도합니다. `GoPassKioskSdk.connectedDeviceIds`는 현재 인증 세션의 기기 ID를 최신 세션 순으로 제공하는 `StateFlow<List<String>>`입니다. 목록이 비어 있어도 서버 연결이 끊겼다고 판단할 수 없습니다.

초기화 성공 후 구독하고, `reset()` 후 다시 초기화했다면 새로 구독하세요. 초기화 전에 이 속성에 접근하면 `GoPassSdkException`(`GP006`)이 발생합니다.

### 4.3 `detection()`

```kotlin
@Throws(GoPassSdkException::class)
suspend fun detection(
    faceImage: ByteArray?,
    width: Int,
    height: Int,
    rotationDegrees: Int
): GoPassAuthResult
```

요청:

| 파라미터 | 타입 | 설명 |
|----------|------|------|
| `faceImage` | `ByteArray?` | NV21 프레임 |
| `width` | `Int` | 프레임 너비 |
| `height` | `Int` | 프레임 높이 |
| `rotationDegrees` | `Int` | CameraX의 `image.imageInfo.rotationDegrees` 값(0, 90, 180, 270) |

반환 타입은 `GoPassAuthResult`입니다.

```kotlin
sealed class GoPassAuthResult {
    data class PrecheckGuide(val reasons: List<FailReason>) : GoPassAuthResult()

    data object Authenticating : GoPassAuthResult()

    data class Success(val deviceId: String) : GoPassAuthResult()

    data class ServerAuthFailed(
        val message: String,
        val errorCode: ErrorCode,
        val causeCode: String? = null,
    ) : GoPassAuthResult()
}
```

`Authenticating`은 얼굴 인증이 진행 중이라는 뜻입니다. 프레임 전달을 계속하고 이후 `detection()`이 `Success`를 반환할 때만 인증을 승인하세요.

`PrecheckGuide`의 주요 이유:

| FailReason | 설명 |
|------------|------|
| `NO_FACE` | 얼굴 미검출 |
| `INVALID_POSE_ROLL` | 얼굴 기울기 불량 |
| `INVALID_POSE_PITCH` | 상하 각도 불량 |
| `INVALID_POSE_YAW` | 좌우 각도 불량 |
| `INVALID_POSITION` | 얼굴 위치 불량 |
| `INVALID_SIZE_MAX` | 너무 가까움 |
| `INVALID_SIZE_MIN` | 너무 멂 |
| `LOW_FACE_QUALITY` | 얼굴 이미지 품질 부족 |
| `LOW_LANDMARK_CONFIDENCE` | 랜드마크 신뢰도 낮음 |
| `LIVENESS_NOT_CONFIRMED` | 라이브니스 검사 기준 미달. 다음 프레임에서 재시도 |
| `NO_SESSION` | 인증 대기 세션 없음 |
| `ALREADY_IN_PROGRESS` | 라이브니스 검사에 필요한 프레임 수집 중 또는 다른 인증 처리 중 |
| `OOM` | 메모리 부족 |
| `UNKNOWN` | 기타 일시 오류 |

반환 규칙:

| 결과 | 설명 |
|------|------|
| `PrecheckGuide` | 얼굴 상태나 인증 대기 상태 안내. 인증 가능한 사용자가 없으면 `NO_SESSION`이 포함될 수 있습니다. |
| `Authenticating` | 인증 진행 중 |
| `Success` | 얼굴 인증 성공 |
| `ServerAuthFailed(GP101)` | 인증 결과 대기 시간 초과 |
| `ServerAuthFailed(GP102)` | 인증 거절 또는 인증 실패 |
| `ServerAuthFailed(GP103)` | 인증 흐름 오류 |
| `ServerAuthFailed(GP104)` | 라이브니스 검사 연속 3회 실패 |
| `ServerAuthFailed(GP901)` | 네트워크 단절 또는 서버 연결 불안정 |
| `ServerAuthFailed(GP904)` | 인증 처리 오류 |

### 4.4 `preparePhoneAuth()`

```kotlin
@Throws(GoPassSdkException::class)
suspend fun preparePhoneAuth(
    faceImage: ByteArray?,
    width: Int,
    height: Int,
    rotationDegrees: Int
): GoPassAuthResult
```

용도:

- 얼굴 인증과 동일한 NV21 형식과 회전 각도로 프레임을 전달하세요. `PrecheckGuide`를 받으면 다음 프레임으로 `preparePhoneAuth()`를 다시 호출하세요.
- 성공 시 `submitPhoneAuth(deviceId)`를 호출할 수 있는 상태가 됩니다.
- 이때의 `Success`는 준비 완료를 뜻하며 `deviceId`는 빈 문자열입니다. 최종 인증은 `submitPhoneAuth()`의 결과로 판단하세요.

반환 규칙:

| 결과 | 설명 |
|------|------|
| `PrecheckGuide` | 얼굴 조건 미충족, 라이브니스 확인 중 또는 다른 인증 진행 중 |
| `Success` | 휴대폰 인증 준비 완료. 30초 안에 `submitPhoneAuth(deviceId)`를 호출하세요. |
| `ServerAuthFailed(GP103)` | `reset()` 진행 중 등 인증 준비가 불가능한 상태 |
| `ServerAuthFailed(GP104)` | 라이브니스 검사 연속 3회 실패 |
| `ServerAuthFailed(GP901)` | 네트워크 단절 |

### 4.5 `submitPhoneAuth()`

```kotlin
@Throws(GoPassSdkException::class)
suspend fun submitPhoneAuth(deviceId: String): GoPassAuthResult
```

용도:

- `preparePhoneAuth()` 이후 `deviceId`를 사용해 휴대폰 인증을 완료합니다.
- `deviceId`에는 [파트너 서버에 등록한 사용자 기기 ID](../../README.md#14-deviceid와-유저-매핑)를 전달하세요. 휴대폰 번호나 준비 결과의 빈 문자열을 전달하지 마세요.

반환 규칙:

| 결과 | 설명 |
|------|------|
| `Success` | 휴대폰 인증 성공 |
| `PrecheckGuide(ALREADY_IN_PROGRESS)` | 인증 진행 중 |
| `ServerAuthFailed(GP101)` | 결과 대기 시간 초과 |
| `ServerAuthFailed(GP102)` | 인증 거절 또는 인증 처리 실패 |
| `ServerAuthFailed(GP103)` | 인증 준비가 되지 않았거나 인증 흐름에 오류 발생 |
| `ServerAuthFailed(GP201)` | 준비한 얼굴 정보의 유효 시간 만료 |
| `ServerAuthFailed(GP901)` | 네트워크 연결 또는 요청 처리 실패 |
| `ServerAuthFailed(GP902)` | 서버 응답 오류 |
| `ServerAuthFailed(GP903)` | API Key 인증 실패 |
| `ServerAuthFailed(GP904)` | 세션 구성 또는 인증 처리 오류 |

추가 참고:

- 인증 결과 대기 시간은 최대 8초입니다. 세션 생성과 전송에 걸리는 시간은 별도입니다.
- `preparePhoneAuth()`가 먼저 성공해야 합니다. 휴대폰 인증에서 `GP104`는 라이브니스를 검사하는 준비 단계에서만 반환됩니다.
- `preparePhoneAuth()` 성공 후 30초 이내에 `submitPhoneAuth(deviceId)`를 호출하세요.
- 유효 시간이 만료되거나 인증에 실패해 다시 시도할 때는 `preparePhoneAuth()`부터 진행하세요.
- 인증이 진행 중이면 중복 제출하지 말고 진행 중인 요청의 결과를 기다리세요.

### 4.6 `reset()`

```kotlin
@Throws(GoPassSdkException::class)
suspend fun reset(): Boolean
```

동작:

- SDK가 사용 중인 자원을 정리합니다.
- 이후 다시 `initialize()`를 호출해 재초기화할 수 있습니다.

반환:

- `true`는 정상 정리 완료를 뜻합니다.
- 초기화 전에는 `GP006`, 자원 정리에 실패하면 `GP905` 예외가 발생합니다. `GP905`가 발생한 뒤에도 `initialize()`를 다시 호출할 수 있습니다.

권장 호출 시점:

- 다른 `KioskId` 또는 `BeaconConfig`로 재초기화해야 할 때
- 앱에서 SDK 상태를 완전히 초기화해야 할 때
- 복구 불가 상태에서 명시적으로 자원을 정리할 때

### 4.7 라이브니스 설정

라이브니스 검사는 기본적으로 꺼져 있습니다. 활성화하면 `detection()`과 `preparePhoneAuth()`에서 검사합니다. 연속 3회 실패하면 두 API 모두 `ServerAuthFailed`로 `GP104`를 반환합니다.

```kotlin
GoPassKioskSdk.setLivenessEnabled(true)
val enabled = GoPassKioskSdk.livenessEnabled
```

초기화 전에도 설정할 수 있으며 같은 앱 프로세스에서 `reset()` 후에도 설정이 유지됩니다.

---

## 5. 운영 및 연동 주의사항

### 5.1 카메라 입력 처리

- `detection()`과 `preparePhoneAuth()`는 메인 스레드가 아니라 별도 analyzer/executor에서 호출하세요.
- 이전 호출이 끝나기 전에 다음 프레임을 보내지 않도록 중복 호출 방지 처리를 권장합니다.
- 권장 입력 해상도는 `960x1280`입니다.
- 입력 프레임은 NV21 변환 후 전달하세요.
- 인증을 종료하거나 `reset()`을 호출하기 전에 프레임 전달을 중지하세요. 초기화가 끝나기 전에는 인증 API를 호출하지 마세요.
- 휴대폰 인증 준비에 성공하면 프레임 전달을 멈추고 `submitPhoneAuth()`를 한 번만 호출하세요. 새 인증을 시작할 때 프레임 전달을 재개하세요.

### 5.2 자동 복구 정책

- 블루투스가 꺼지면 근접 인증 관련 기능이 제한될 수 있습니다.
- 블루투스나 네트워크가 복구되면 필요한 기능을 자동으로 다시 활성화할 수 있습니다.
- 앱에서 별도의 복구 로직을 강제하지 않도록 설계되어 있습니다.

### 5.3 시간 정책

| 항목 | 값 |
|------|----|
| 얼굴 인증 결과 대기 시간 | 7초 |
| 휴대폰 인증 준비 유효 시간 | 30초 |
| 휴대폰 인증 결과 대기 시간 | 8초 |

### 5.4 `GoPassSdkException`이 발생하는 경우

대표적인 예외 발생 조건입니다. `reset()`을 마친 뒤에는 다시 초기화해야 합니다.

- `initialize()` 이전에 `detection()` 호출
- `initialize()` 이전에 `preparePhoneAuth()` 호출
- `initialize()` 이전에 `submitPhoneAuth()` 호출
- `initialize()` 이전에 `reset()` 호출 또는 `connectedDeviceIds` 접근
- `reset()` 중 자원 정리 실패
- 초기화 중 입력값 검증 실패
- 필수 블루투스 권한 부족, 블루투스 비활성, 지원되지 않는 기기 환경

---

## 6. 에러 처리

### 6.1 예외와 인증 결과

```kotlin
class GoPassSdkException(
    val code: String,
    override val message: String,
    val causeCode: String? = null,
) : Exception(message)
```

- `GoPassSdkException`을 받으면 `code`로 오류를 구분하세요.
- `GoPassAuthResult.ServerAuthFailed`를 받으면 `errorCode`로 분기하세요. 표의 GP 번호는 `errorCode.externalCode`에서 확인할 수 있습니다.
- 두 타입 모두 `causeCode`는 기술 지원용입니다. 값이 있으면 문의 시 GP 코드와 함께 전달하세요.

### 6.2 외부 에러 코드

[키오스크 SDK 에러 코드](../error_codes.md#3-kiosk-sdk)에서 호출한 API에 맞는 조치와 재시도 시점을 확인하세요.

### 6.3 처리 예시

```kotlin
try {
    GoPassKioskSdk.initialize(
        context = applicationContext,
        apiKey = BuildConfig.GHOSTPASS_API_KEY,
        kioskId = kioskId,
        beaconConfig = beaconConfig
    )
} catch (e: GoPassSdkException) {
    Log.e(TAG, "code=${e.code}, causeCode=${e.causeCode}, message=${e.message}")
    // → "code=GP006, causeCode=IN-1101, message=초기화 중 문제가 발생하였습니다."
}
```

```kotlin
when (val result = GoPassKioskSdk.detection(nv21, width, height, rotation)) {
    GoPassAuthResult.Authenticating -> Unit // 다음 프레임도 계속 전달
    is GoPassAuthResult.Success -> handleSuccess()
    is GoPassAuthResult.PrecheckGuide -> showGuide(result.reasons.firstOrNull()?.message.orEmpty())
    is GoPassAuthResult.ServerAuthFailed -> {
        Log.e(TAG, "errorCode=${result.errorCode}, externalCode=${result.errorCode.externalCode}, causeCode=${result.causeCode}, message=${result.message}")
        // → "errorCode=LIVENESS_FAILED, externalCode=GP104, causeCode=IN-2012, message=라이브니스 인증에 실패하였습니다."
        showError(result.message)
    }
}
```

---

## 7. FAQ

**Q1. `initialize()` 호출 후 근접 인증 기능이 정상 동작하지 않습니다.**
A. Android 12 이상에서는 `BLUETOOTH_ADVERTISE` 런타임 권한이 허용되어 있어야 합니다. 초기화 호출 전에 권한 요청을 완료했는지 확인하세요.

---

**Q2. `PrecheckGuide`에 `NO_SESSION`이 계속 반환됩니다.**
A. 현재 인증 가능한 사용자가 준비되지 않은 상태일 때 반환됩니다. 인증 시작 조건이 충족된 뒤 다시 시도해 주세요.

---

**Q3. `detection()` 호출 시 `ALREADY_IN_PROGRESS`가 반환됩니다.**
A. 다른 호출이 진행 중이거나 라이브니스 검사에 필요한 프레임을 수집할 때 반환됩니다. 호출이 겹치지 않도록 한 번에 한 프레임씩 계속 전달하세요.

---

**Q4. 에뮬레이터에서 테스트할 수 있나요?**
A. 에뮬레이터는 블루투스와 카메라 기능이 제한적이므로 정상 동작을 보장하지 않습니다. 반드시 **실기기**에서 테스트하세요.

---

**Q5. `initialize()`를 여러 번 호출하면 어떻게 되나요?**
A. 이미 초기화가 진행 중이거나 완료된 경우 내부적으로 중복 실행을 방지합니다. 단, 초기화 실패 후에는 재시도가 가능합니다.

---

**Q6. `reset()`은 언제 호출해야 하나요?**
A. 다른 `KioskId`/`BeaconConfig` 로 재초기화해야 하거나, 앱에서 SDK 상태를 완전히 정리한 뒤 다시 시작해야 할 때 호출합니다. `reset()` 이후에는 `initialize()` 를 다시 호출해야 합니다.

---

**Q7. 문의 시 어떤 정보를 전달해야 하나요?**
A. 예외는 `code`, 인증 실패는 `errorCode`와 `errorCode.externalCode`를 알려 주세요. 두 경우 모두 `message`와 함께 `causeCode`가 있으면 그 값도 전달해 주세요.

```kotlin
// GoPassSdkException 로그 예시
Log.e(TAG, "code=${e.code}, causeCode=${e.causeCode}, message=${e.message}")
// → "code=GP006, causeCode=IN-1101, message=초기화 중 문제가 발생하였습니다."
```

---

*© GhostPass AI. All rights reserved.*
