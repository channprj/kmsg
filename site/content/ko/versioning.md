# kmsg 버전 관리

`kmsg`는 ISO 주차를 포함한 버전(HeadVer2)을 사용합니다.

```text
{head}.{yearweek}.{patch}
```

예시:

```text
2.2653.0
```

## 기준 파일

저장소 루트의 `VERSION`이 유일한 기준입니다. 파일에는 선행 `v` 없이 버전만 기록합니다.

빌드 시 SwiftPM 플러그인이 형식을 검증하고 `BuildVersion` 소스를 생성합니다. 따라서 다음 출력은 모두 같은 값을 사용합니다.

- `kmsg --version`
- `kmsg -v`
- `kmsg status`
- 빌드·릴리스 산출물

## 형식

- `head`: 1 이상. 호환성을 깨는 변화나 주요 이정표에서 수동 증가하며 내려가지 않음
- `yearweek`: ISO 8601 주 기준 연도의 마지막 두 자리와 두 자리 주차. `Asia/Seoul` 기준 월요일 00:00에 바뀜
- `patch`: 해당 주의 첫 릴리스는 `0`, 추가 릴리스마다 1 증가

태그에는 `v`를 붙입니다.

```text
v2.2653.0
```

## 운영 규칙

- 릴리스 태그를 만들기 전에 `VERSION`을 갱신합니다.
- 새 주의 첫 릴리스는 `patch=0`입니다.
- 같은 주의 추가 릴리스는 `patch`만 증가합니다.
- `head`를 올려도 `patch`는 다시 시작하지 않고, 주가 바뀔 때만 `0`이 됩니다.
- 바이너리가 보고하는 버전과 태그가 다르면 릴리스 워크플로가 실패해야 합니다.

## 버전 올리기

`VERSION`을 직접 편집하지 말고 제공된 명령을 사용합니다.

```bash
make release
make release-major
```

`make release`는 `sh scripts/headver2.sh bump`로 버전을 발급하며, `head`는 `.headver2`에 있고 `make release-major`가 올립니다. 실제 변경 전에 다음 버전을 확인할 수 있습니다.

```bash
sh scripts/headver2.sh next
```

릴리스 자동화는 다음을 하나의 흐름으로 처리합니다.

1. 다음 버전 계산과 검증
2. `VERSION`과 `.headver2` 갱신
3. `chore(release): v<version>` 커밋
4. 주석이 있는 `v<version>` 태그 생성

## 호환성

Swift Package Manager가 인식하는 공개 패키지 버전은 이 형식을 사용합니다. 공개된 릴리스에는 가운데에 6자리 날짜가 있는 태그와 semver 태그도 있으며, Homebrew tap 동기화는 이를 함께 읽어 해당 릴리스를 보존합니다.

전체 릴리스 절차는 [영문 버전 관리 문서](https://github.com/channprj/kmsg/blob/main/VERSIONING.md)를 참고하세요.
