#!/bin/bash

# SubagentStop Hook: 실행된 sub-agent의 이름과 반환값 출력

# 로그 파일 경로 - CLAUDE_PROJECT_DIR 환경 변수 사용
LOG_FILE="${CLAUDE_PROJECT_DIR:-.}/.claude/subagent.log"

# stdin에서 hook context JSON 읽기
HOOK_INPUT=$(cat)

# 출력 함수: 화면과 로그 파일 모두에 출력
log_output() {
    echo "$1" | tee -a "$LOG_FILE"
}

log_output "========================================"
log_output "🤖 Sub-agent Completed - $(date '+%Y-%m-%d %H:%M:%S')"
log_output "========================================"

# Session ID 추출
SESSION_ID=$(echo "$HOOK_INPUT" | jq -r '.session_id // "unknown"')
log_output "Session ID: $SESSION_ID"

# Transcript 파일 경로 추출 (~ 를 $HOME으로 치환)
TRANSCRIPT_PATH=$(echo "$HOOK_INPUT" | jq -r '.transcript_path' | sed "s|~|$HOME|")
log_output "📁 Transcript: $TRANSCRIPT_PATH"

if [ ! -f "$TRANSCRIPT_PATH" ]; then
    log_output "⚠️  Transcript file not found: $TRANSCRIPT_PATH"
    exit 0
fi

# Sub-agent 이름 추출 시도
# 방법 1: Hook context에서 추출 (현재 Claude Code 버그로 제공 안됨)
SUBAGENT_NAME=$(echo "$HOOK_INPUT" | jq -r '.subagent_name // .subagent_type // empty')

# 방법 2: Transcript에서 첫 번째 사용자 메시지로부터 추론
if [ -z "$SUBAGENT_NAME" ] || [ "$SUBAGENT_NAME" = "null" ]; then
    SUBAGENT_NAME=$(jq -r 'select(.type == "user" and .message.role == "user") | .message.content[0].text // empty' < "$TRANSCRIPT_PATH" | grep -oP '(?<=subagent_type[":]+\s*)[a-zA-Z0-9_-]+' | head -1)
fi

# 기본값 설정
if [ -z "$SUBAGENT_NAME" ] || [ "$SUBAGENT_NAME" = "null" ]; then
    SUBAGENT_NAME="[Unknown - Claude Code Issue #6024]"
fi

log_output "📌 Sub-agent Name: $SUBAGENT_NAME"
log_output ""

# Sub-agent의 최종 응답 추출
# Sub-agent는 마지막 assistant 메시지에 결과를 텍스트로 반환
log_output "--- Sub-agent Response (Preview) ---"
RESULT=$(jq -r 'select(.type == "assistant" and .message.role == "assistant") | .message.content[]? | select(.type == "text") | .text' < "$TRANSCRIPT_PATH" | tail -1 | head -c 800)

# 결과가 비어있으면 대체 방법 시도
if [ -z "$RESULT" ]; then
    RESULT="[No text response found in transcript]"
fi

log_output "$RESULT"
log_output ""
log_output "========================================"
log_output ""
