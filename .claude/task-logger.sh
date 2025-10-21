#!/bin/bash

# PostToolUse(Task) Hook: Task tool이 완료될 때 sub-agent 정보 로깅

# 로그 파일 경로
LOG_FILE="${CLAUDE_PROJECT_DIR:-.}/.claude/task-completion.log"

# stdin에서 hook context JSON 읽기
HOOK_INPUT=$(cat)

# 출력 함수: 화면과 로그 파일 모두에 출력
log_output() {
    echo "$1" | tee -a "$LOG_FILE"
}

log_output "========================================"
log_output "📋 Task Completed - $(date '+%Y-%m-%d %H:%M:%S')"
log_output "========================================"

# Session ID 추출
SESSION_ID=$(echo "$HOOK_INPUT" | jq -r '.session_id // "unknown"')
log_output "Session ID: $SESSION_ID"

# Tool input에서 sub-agent 타입 추출
SUBAGENT_TYPE=$(echo "$HOOK_INPUT" | jq -r '.tool_input.subagent_type // "unknown"')
log_output "📌 Sub-agent Type: $SUBAGENT_TYPE"

# Task description 추출
TASK_DESC=$(echo "$HOOK_INPUT" | jq -r '.tool_input.description // "N/A"')
log_output "📝 Task Description: $TASK_DESC"
log_output ""

# Tool response에서 sub-agent 반환값 추출
log_output "--- Sub-agent Result (Preview) ---"
RESULT=$(echo "$HOOK_INPUT" | jq -r '.tool_response // empty' | head -c 1000)

if [ -z "$RESULT" ]; then
    RESULT="[No response data]"
fi

log_output "$RESULT"
log_output ""

# 추가 통계 정보
PROMPT_LENGTH=$(echo "$HOOK_INPUT" | jq -r '.tool_input.prompt // ""' | wc -c)
log_output "📊 Statistics:"
log_output "  - Prompt length: $PROMPT_LENGTH characters"
log_output ""
log_output "========================================"
log_output ""
