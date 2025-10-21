# 재귀 하향 파서 Sub Agents

BNF 문법 기반 수식 계산기를 위한 Claude Code Sub Agents입니다.

## BNF 문법

```bnf
<expression>       ::= <number> <expression_prime>
<expression_prime> ::= '+' <number> <expression_prime> | ε
<number>           ::= <digit> { <digit> }
<digit>            ::= '0' | '1' | '2' | ... | '9'
```

## Sub Agents 구조

이 프로젝트는 4개의 specialized sub-agents로 구성되어 있습니다:

### 1. digit-parser
- **역할**: `<digit>` 규칙 처리
- **기능**: 단일 숫자 문자 ('0'-'9') 검증 및 파싱
- **파일**: `.claude/agents/digit-parser.md`

### 2. number-parser
- **역할**: `<number>` 규칙 처리
- **기능**: 하나 이상의 연속된 숫자를 정수로 파싱
- **의존성**: digit-parser 사용
- **파일**: `.claude/agents/number-parser.md`

### 3. expression-prime-parser
- **역할**: `<expression_prime>` 규칙 처리
- **기능**: 재귀적으로 덧셈 연산 처리
- **의존성**: number-parser 사용
- **파일**: `.claude/agents/expression-prime-parser.md`

### 4. expression-parser
- **역할**: `<expression>` 규칙 처리 (메인 entry point)
- **기능**: 전체 수식 파싱 및 계산 조정
- **의존성**: number-parser, expression-prime-parser 사용
- **파일**: `.claude/agents/expression-parser.md`

## 사용 방법

### Sub Agents 확인

```bash
# Claude Code에서 사용 가능한 agents 목록 확인
/agents
```

### 수식 파싱 요청

Claude Code 대화에서 expression-parser agent를 명시적으로 호출할 수 있습니다:

```
Use the expression-parser agent to parse and calculate: 1 + 2 + 3
```

또는 자연어로 요청하면 Claude가 자동으로 적절한 agent를 선택합니다:

```
Parse the expression "10 + 20 + 30" using the BNF grammar
```

## 파싱 예시

### 예시 1: 단일 숫자
```
입력: "42"
처리 흐름:
1. expression-parser 시작
2. number-parser → 42
3. expression-prime-parser(42) → 42 (epsilon)
결과: 42
```

### 예시 2: 간단한 덧셈
```
입력: "1 + 2"
처리 흐름:
1. expression-parser 시작
2. number-parser → 1
3. expression-prime-parser(1):
   - '+' 발견
   - number-parser → 2
   - 1 + 2 = 3
   - 재귀 호출 → epsilon
결과: 3
```

### 예시 3: 여러 덧셈
```
입력: "10 + 20 + 30"
처리 흐름:
1. expression-parser 시작
2. number-parser → 10
3. expression-prime-parser(10):
   - '+' 발견 → number-parser → 20
   - 10 + 20 = 30
   - 재귀: expression-prime-parser(30)
     - '+' 발견 → number-parser → 30
     - 30 + 30 = 60
     - 재귀: expression-prime-parser(60) → epsilon
결과: 60
```

## Agent 간 협업 흐름

```
User Request
    ↓
expression-parser (메인 조정자)
    ├─→ number-parser (첫 번째 숫자)
    │       └─→ digit-parser (각 숫자 문자)
    │
    └─→ expression-prime-parser (덧셈 처리)
            └─→ number-parser (각 추가 숫자)
                    └─→ digit-parser
```

## 에러 처리

각 agent는 다음과 같은 에러를 처리합니다:

- **digit-parser**: 숫자가 아닌 문자 발견
- **number-parser**: 숫자를 찾을 수 없음
- **expression-prime-parser**: 잘못된 연산자
- **expression-parser**: 빈 입력, 남은 문자 존재

## 제한사항

현재 구현은 다음 연산만 지원합니다:
- ✅ 덧셈 (+)
- ❌ 뺄셈, 곱셈, 나눗셈
- ❌ 괄호
- ❌ 음수

## 확장 방법

다른 연산을 추가하려면:

1. BNF 문법 확장
2. 해당 문법 규칙을 위한 새 agent 생성
3. `.claude/agents/` 디렉토리에 Markdown 파일 추가
4. 기존 agents 업데이트 (필요시)

## 디렉토리 구조

```
calc_agent/
├── .claude/
│   └── agents/
│       ├── digit-parser.md
│       ├── number-parser.md
│       ├── expression-prime-parser.md
│       └── expression-parser.md
└── README.md
```

## 참고 자료

- [Claude Code Sub-agents Documentation](https://docs.claude.com/en/docs/claude-code/sub-agents.md)
- [BNF Grammar](https://en.wikipedia.org/wiki/Backus%E2%80%93Naur_form)
- [Recursive Descent Parsing](https://en.wikipedia.org/wiki/Recursive_descent_parser)
