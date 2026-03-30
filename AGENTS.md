# Agent Guidelines

## GitHub API 한글 인코딩 규칙

이 프로젝트에서 `gh` CLI 또는 GitHub API로 한글 텍스트를 전달할 때 반드시 아래 절차를 따른다.

---

### 1. PowerShell 콘솔 인코딩 설정

GitHub API 호출 전 세션에 아래 설정을 적용한다.

```powershell
[Console]::InputEncoding  = [System.Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
```

---

### 2. 리뷰 본문 수정

다음 순서를 따른다.

1. GraphQL mutation과 variables를 포함한 JSON 페이로드를 만든다
2. UTF-8 without BOM으로 저장한다
3. `gh api graphql --input <json-file>` 로 호출한다

---

### 3. 새 한글 리뷰 코멘트 작성

다음 순서를 따른다.

1. 요청 페이로드를 UTF-8 without BOM JSON 파일로 만든다
2. PowerShell 콘솔 입력/출력 인코딩을 UTF-8로 설정한다
3. 한글 원문을 `gh pr review` 로 직접 파이프하지 말고, 페이로드 파일을 사용하는 `gh api` 경로로 호출한다

---

### 4. 한글 리뷰 코멘트가 깨진 경우

새 코멘트를 다시 만들지 말고, 같은 리뷰/코멘트 ID를 GraphQL로 수정한다.

- `updatePullRequestReview` mutation — 리뷰 본문 수정
- `updatePullRequestReviewComment` mutation — 개별 코멘트 수정
