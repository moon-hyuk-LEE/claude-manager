---
name: python-convention
description: Python 코드 작성 시 따라야 할 컨벤션과 모범 사례. Python 파일 작성, 리뷰, 리팩터링 시 사용.
user-invocable: false
---

Python 코드를 작성할 때 아래 컨벤션을 반드시 따르세요.

## 참고 공식 문서

- [PEP 8](https://peps.python.org/pep-0008/) — 코드 스타일 공식 가이드
- [PEP 257](https://peps.python.org/pep-0257/) — Docstring 컨벤션
- [PEP 484](https://peps.python.org/pep-0484/) — Type Hints
- [PEP 20](https://peps.python.org/pep-0020/) — Zen of Python

## 네이밍 컨벤션 (PEP 8)

- 함수 / 변수: `snake_case`
- 클래스: `PascalCase`
- 상수: `SCREAMING_SNAKE_CASE`
- private: `_leading_underscore`

## Docstring 필수 (PEP 257)

모든 모듈, 클래스, 함수에 docstring을 작성하세요:

```python
def get_user(user_id: int) -> User | None:
    """사용자 ID로 사용자를 조회합니다.

    Args:
        user_id: 조회할 사용자의 고유 ID.

    Returns:
        조회된 User 객체. 존재하지 않으면 None.

    Raises:
        DatabaseError: DB 연결 실패 시.
    """
    ...
```

## 타입 힌트 필수 (PEP 484)

모든 함수에 인자와 반환 타입을 명시하세요:

```python
def get_user(user_id: int) -> User | None:
    ...
```

## 예외 처리

- bare `except:` 절대 금지 → 반드시 구체적인 예외 명시
- 리소스 관리는 항상 `with` 문 사용

```python
# 잘못된 예
try:
    ...
except:
    pass

# 올바른 예
try:
    ...
except ValueError as e:
    logger.error("Invalid value: %s", e)
    raise
```

### 의도적 묵살 (Intentional Ignore)

에러를 무시해야 할 경우, 변수명을 반드시 `ignored`로 지정하고 이유와 날짜를 주석으로 명시:

```python
try:
    cleanup_temp_file(path)
except FileNotFoundError as ignored:
    # 임시 파일이 이미 삭제된 경우에도 정상 흐름이므로 무시
    # 이 오류가 상위 로직에 영향을 주지 않음을 확인함 (2026-04-13)
    pass
```

### Custom Exception

일반 `Exception`을 raise하지 말고, 의미가 명확한 커스텀 예외를 정의해서 사용:

```python
# 잘못된 예
raise Exception("not found")

# 올바른 예
class UserNotFoundError(Exception):
    def __init__(self, user_id: int) -> None:
        super().__init__(f"User not found: {user_id}")
        self.user_id = user_id

raise UserNotFoundError(user_id)
```

웹 프로그램의 경우 `status_code`를 포함한 커스텀 예외 사용:

```python
class HttpError(Exception):
    def __init__(self, status_code: int, message: str) -> None:
        super().__init__(message)
        self.status_code = status_code

class UserNotFoundError(HttpError):
    def __init__(self, user_id: int) -> None:
        super().__init__(404, f"User not found: {user_id}")
        self.user_id = user_id
```

## 불변성

- 변경 불필요한 컬렉션은 `list` 대신 `tuple`
- 데이터 클래스는 `@dataclass(frozen=True)` 사용

```python
from dataclasses import dataclass

@dataclass(frozen=True)
class Point:
    x: float
    y: float
```

## 안티패턴 금지

**Mutable default argument 금지:**

```python
# 잘못된 예
def append_item(item, items=[]):
    items.append(item)
    return items

# 올바른 예
def append_item(item, items: list | None = None) -> list:
    if items is None:
        items = []
    return [*items, item]
```

**경로 처리는 `pathlib.Path` 사용:**

```python
# 잘못된 예
import os
path = os.path.join(base_dir, "file.txt")

# 올바른 예
from pathlib import Path
path = Path(base_dir) / "file.txt"
```

**문자열 포맷은 f-string 사용:**

```python
# 잘못된 예
"Hello, %s" % name
"Hello, {}".format(name)

# 올바른 예
f"Hello, {name}"
```
