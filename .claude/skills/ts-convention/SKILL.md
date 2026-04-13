---
name: ts-convention
description: TypeScript 코드 작성 시 따라야 할 컨벤션과 모범 사례. TS/TSX 파일 작성, 리뷰, 리팩터링 시 사용.
user-invocable: false
---

TypeScript 코드를 작성할 때 아래 컨벤션을 반드시 따르세요.

## 참고 공식 문서

- [TypeScript Handbook](https://www.typescriptlang.org/docs/handbook/intro.html) — 공식 언어 가이드
- [TSConfig Reference](https://www.typescriptlang.org/tsconfig) — 컴파일러 옵션 레퍼런스
- [typescript-eslint](https://typescript-eslint.io/rules/) — TypeScript ESLint 규칙

## 네이밍 컨벤션

- 변수 / 함수: `camelCase`
- 클래스 / 인터페이스 / 타입 / 열거형: `PascalCase`
- 상수: `SCREAMING_SNAKE_CASE`
- 파일명: `kebab-case.<폴더명 단수형>.ts` — 폴더명을 suffix로 사용

```
services/user.service.ts
controllers/user.controller.ts
repositories/user.repository.ts
dtos/create-user.dto.ts
```

## 타입 안전성

`any` 절대 금지 — 타입을 알 수 없을 경우 `unknown` 사용:

```typescript
// 잘못된 예
function parse(data: any) { ... }

// 올바른 예
function parse(data: unknown) {
  if (typeof data !== "object" || data === null) throw new TypeError("...")
  ...
}
```

모든 함수에 반환 타입 명시:

```typescript
// 잘못된 예
function getUser(id: string) { ... }

// 올바른 예
function getUser(id: string): Promise<User | null> { ... }
```

Non-null assertion(`!`) 금지 — 명시적으로 null을 체크:

```typescript
// 잘못된 예
const name = user!.name

// 올바른 예
const name = user?.name ?? "Unknown"
```

## interface vs type

- 객체 구조 정의 → `interface`
- 유니온, 인터섹션, 원시 타입 별칭 → `type`

```typescript
interface User {
  id: string
  name: string
}

type UserId = string
type Result<T> = { data: T } | { error: Error }
```

## 불변성

객체 속성은 `readonly` 명시, 리터럴은 `as const` 사용:

```typescript
interface Point {
  readonly x: number
  readonly y: number
}

const DIRECTIONS = ["up", "down", "left", "right"] as const
type Direction = typeof DIRECTIONS[number]
```

## Enum 대신 as const

일반 enum은 런타임 코드를 생성하므로 `as const` 객체 사용:

```typescript
// 지양
enum Status { Active = "ACTIVE", Inactive = "INACTIVE" }

// 권장
const STATUS = {
  Active: "ACTIVE",
  Inactive: "INACTIVE",
} as const
type Status = typeof STATUS[keyof typeof STATUS]
```

## Barrel Export (index.ts)

각 폴더에 반드시 `index.ts`를 만들어 내부 모듈을 모아서 re-export:

```
services/
├── user.service.ts
├── auth.service.ts
└── index.ts        ← 반드시 작성
```

```typescript
// services/index.ts
export { UserService } from "./user.service"
export { AuthService } from "./auth.service"
```

import는 반드시 `index.ts` 기준으로:

```typescript
// 잘못된 예
import { UserService } from "./services/user.service"

// 올바른 예
import { UserService } from "./services"
```

## import

타입만 가져올 경우 `import type` 사용:

```typescript
import type { User } from "./types"
import { getUser } from "./user"
```

## 예외 처리

### 의도적 묵살 (Intentional Ignore)

에러를 무시해야 할 경우, 변수명을 반드시 `ignored`로 지정하고 이유와 날짜를 주석으로 명시:

```typescript
try {
  await cleanupTempFile(path)
} catch (ignored) {
  // 임시 파일이 이미 삭제된 경우에도 정상 흐름이므로 무시
  // 이 오류가 상위 로직에 영향을 주지 않음을 확인함 (2026-04-13)
}
```

### Custom Error

일반 `Error`를 throw하지 말고, 의미가 명확한 커스텀 에러를 정의해서 사용:

```typescript
// 잘못된 예
throw new Error("not found")

// 올바른 예
class UserNotFoundError extends Error {
  constructor(userId: string) {
    super(`User not found: ${userId}`)
    this.name = "UserNotFoundError"
  }
}
```

웹 프로그램의 경우 `statusCode`를 포함한 커스텀 에러 사용:

```typescript
class HttpError extends Error {
  constructor(
    public readonly statusCode: number,
    message: string,
  ) {
    super(message)
    this.name = "HttpError"
  }
}

class UserNotFoundError extends HttpError {
  constructor(userId: string) {
    super(404, `User not found: ${userId}`)
    this.name = "UserNotFoundError"
  }
}
```

## 안티패턴 금지

**`var` 금지 — `const` / `let` 사용:**

```typescript
// 잘못된 예
var count = 0

// 올바른 예
let count = 0
const MAX = 100
```

**`||` 대신 `??` 사용 (falsy 오동작 방지):**

```typescript
// 잘못된 예 — count가 0이면 10으로 덮어씀
const count = input.count || 10

// 올바른 예
const count = input.count ?? 10
```
