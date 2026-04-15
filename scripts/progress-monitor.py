#!/usr/bin/env python3
import sys
import json
import time
import threading
from collections import OrderedDict

AGENT_NAMES = {
    'resume-reviewer-coordinator': '🎯 Coordinator',
    'resume-prescan-extractor': '📋 Prescan',
    'korean-language-linter': '🇰🇷 한국어 검토',
    'company-stack-mapper': '🏢 회사 매핑',
    'jd-analyzer': '📝 JD 분석',
    'resume-reviewer-judge': '⚖️  Judge (Opus)',
    'critic-verifier': '✅ Critic',
}

SPINNER = ['⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏']


class Monitor:
    def __init__(self):
        self.start_time = time.time()
        self.active_agents = OrderedDict()  # tool_use_id → agent_slug
        self.completed_agents = []          # list of (slug, duration)
        self.agent_start = {}               # tool_use_id → start time
        self.stop = threading.Event()
        self.lock = threading.Lock()
        self.current_status = "세션 초기화 중"
        self.final_result_parts = []        # collect text chunks for fallback
        self.result_written = False
        self.events_received = 0
        self.bytes_received = 0
        self.hook_events = 0
        self.last_event_time = time.time()

    def elapsed_str(self):
        e = int(time.time() - self.start_time)
        return f"{e // 60:02d}:{e % 60:02d}"

    def fmt_line(self, spinner_char):
        with self.lock:
            stale_sec = int(time.time() - self.last_event_time)
            stale_warn = f" — {stale_sec}초째 이벤트 없음 — 첫 실행 시 캐시 워밍업으로 2-5분 소요 가능" if stale_sec > 90 else ""

            bytes_kb = self.bytes_received / 1024
            event_info = f"이벤트 {self.events_received}건"
            if bytes_kb > 0.1:
                event_info += f" · {bytes_kb:.1f}KB 수신"

            if self.active_agents:
                agents = ' + '.join(
                    AGENT_NAMES.get(slug, slug)
                    for slug in self.active_agents.values()
                )
                status = f"{agents} 실행 중 · {event_info}"
            else:
                stale_prefix = "⚠️ " if stale_sec > 90 else ""
                status = f"{stale_prefix}{self.current_status} · {event_info}{stale_warn}"
        return f"\r\033[K{spinner_char} [{self.elapsed_str()}] {status}"

    def emit_stage(self, line):
        # Persistent line with timestamp, newline
        sys.stderr.write(f"\r\033[K[{self.elapsed_str()}] {line}\n")
        sys.stderr.flush()

    def spinner_loop(self):
        idx = 0
        while not self.stop.wait(0.1):
            sys.stderr.write(self.fmt_line(SPINNER[idx]))
            sys.stderr.flush()
            idx = (idx + 1) % len(SPINNER)
        # final clear
        sys.stderr.write("\r\033[K")
        sys.stderr.flush()

    def handle_tool_use(self, tool_use_id, name, input_dict):
        if name == 'Task':
            slug = input_dict.get('subagent_type', '')
            if slug in AGENT_NAMES:
                with self.lock:
                    self.active_agents[tool_use_id] = slug
                    self.agent_start[tool_use_id] = time.time()
                self.emit_stage(f"→ {AGENT_NAMES[slug]} 시작")

    def handle_tool_result(self, tool_use_id):
        with self.lock:
            slug = self.active_agents.pop(tool_use_id, None)
            start = self.agent_start.pop(tool_use_id, None)
        if slug and start:
            dur = int(time.time() - start)
            self.completed_agents.append((slug, dur))
            self.emit_stage(f"✓ {AGENT_NAMES.get(slug, slug)} 완료 ({dur}s)")

    def handle_event(self, event):
        etype = event.get('type', '')

        if etype == 'system':
            if event.get('subtype') == 'init':
                with self.lock:
                    self.current_status = "Claude Code 세션 초기화"

        elif etype == 'assistant':
            msg = event.get('message', {})
            for block in msg.get('content', []):
                btype = block.get('type', '')
                if btype == 'tool_use':
                    self.handle_tool_use(
                        block.get('id', ''),
                        block.get('name', ''),
                        block.get('input', {})
                    )
                elif btype == 'text':
                    txt = block.get('text', '')
                    if txt:
                        with self.lock:
                            self.final_result_parts.append(txt)

        elif etype == 'user':
            msg = event.get('message', {})
            for block in msg.get('content', []):
                if block.get('type') == 'tool_result':
                    self.handle_tool_result(block.get('tool_use_id', ''))

        elif etype == 'result':
            # Final result — write to stdout
            result = event.get('result', '')
            subtype = event.get('subtype', '')
            if result and result != 'success':
                sys.stdout.write(result)
                sys.stdout.flush()
                self.result_written = True
            elif subtype and subtype != 'success':
                sys.stdout.write(subtype)
                sys.stdout.flush()
                self.result_written = True

    def run(self):
        spinner_thread = threading.Thread(target=self.spinner_loop, daemon=True)
        spinner_thread.start()

        self.emit_stage("🚀 이력서 검수 시작")

        try:
            for raw_line in sys.stdin:
                raw_line = raw_line.strip()
                if not raw_line:
                    continue

                # Update metrics
                with self.lock:
                    self.events_received += 1
                    self.bytes_received += len(raw_line)
                    self.last_event_time = time.time()

                try:
                    event = json.loads(raw_line)
                except json.JSONDecodeError:
                    # Not JSON — treat as plain text fallback
                    with self.lock:
                        self.final_result_parts.append(raw_line + "\n")
                    continue

                # Track hook events
                etype = event.get('type', '')
                if etype == 'system' and 'hook' in event.get('subtype', ''):
                    with self.lock:
                        self.hook_events += 1

                self.handle_event(event)
        finally:
            self.stop.set()
            spinner_thread.join(timeout=0.5)

            # Final summary on stderr
            total = int(time.time() - self.start_time)
            sys.stderr.write(
                f"\n🎉 완료 ({total // 60}분 {total % 60}초"
                f", {len(self.completed_agents)}개 agent 실행)\n"
            )
            for slug, dur in self.completed_agents:
                sys.stderr.write(f"   • {AGENT_NAMES.get(slug, slug)}: {dur}s\n")
            sys.stderr.flush()

            # Write fallback text if nothing was written via result event
            if not self.result_written and self.final_result_parts:
                sys.stdout.write(''.join(self.final_result_parts))
                sys.stdout.flush()


if __name__ == '__main__':
    Monitor().run()
