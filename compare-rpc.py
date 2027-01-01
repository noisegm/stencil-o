"""Compare local, non-generating RPC requests in two fresh sessions."""

import asyncio
import json
import os
from pathlib import Path
import shutil
import tempfile

WORD = {"text": "🩸 stenc", "cursor": 8}
REQUESTS = [
    ("get_messages", {}),
    ("dictation_stop", {}),
    ("abort_retry", {}),
    *(("predict_word", dict(WORD, cursor=n)) for n in (-1, 9, 2.5, "2", None)),
    ("predict_word_feedback", dict(WORD, suggestion="il", accepted="true")),
    ("predict_word_feedback", dict(WORD, suggestion="il", accepted=False)),
    ("get_context_breakdown", {}),
]


def executable(variable, name):
    binary = shutil.which(os.environ.get(variable, name))
    if not binary:
        raise SystemExit(f"Set {variable} to the path of {name}.")
    return str(Path(binary).absolute())


async def receive(process, kind, request_id=None):
    while line := await process.stdout.readline():
        frame = json.loads(line)
        if frame.get("type") == kind and (request_id is None or frame.get("id") == request_id):
            return frame
    raise RuntimeError(f"RPC exited before {kind} for {request_id}")


async def replies(command, *, port_config=None):
    with tempfile.TemporaryDirectory() as home:
        env = {
            "HOME": home, "TMPDIR": home, "PATH": os.environ["PATH"],
            "XDG_CONFIG_HOME": home + "/config", "XDG_DATA_HOME": home + "/data",
            "XDG_CACHE_HOME": home + "/cache", "TERM": "dumb", "NO_COLOR": "1", "CI": "true",
            # OMP requires a model to start. No prompts or inference requests are sent.
            "OPENAI_API_KEY": "local-fixture", "OPENAI_BASE_URL": "http://127.0.0.1:1/v1",
        }
        if port_config is not None:
            # The loopback endpoint has no model catalog. Supply the same
            # capacity as OMP's GPT-4o entry and let each compute its own usage.
            config = Path(home) / "agent-config"
            config.mkdir()
            (config / "config.json").write_text(json.dumps(port_config), encoding="utf-8")
            env["AGENT_CONFIG"] = str(config)
        process = await asyncio.create_subprocess_exec(
            *command, cwd=home, env=env, stdin=asyncio.subprocess.PIPE,
            stdout=asyncio.subprocess.PIPE, limit=4 * 1024 * 1024,
        )
        frames = []
        try:
            await asyncio.wait_for(receive(process, "ready"), 120)
            for index, (kind, fields) in enumerate(REQUESTS):
                request = dict(fields, type=kind, id=str(index))
                process.stdin.write((json.dumps(request) + "\n").encode())
                await process.stdin.drain()
                reply = receive(process, "response", str(index))
                frames.append(await asyncio.wait_for(reply, 30))
        finally:
            process.stdin.close()
            try:
                await asyncio.wait_for(process.wait(), 8)
            except asyncio.TimeoutError:
                process.kill()
                await process.wait()
        return frames


async def main():
    upstream = executable("OMP_BIN", "omp")
    port = executable("OMPULSE_BIN", "ompulse")
    expected = await replies([upstream, "--mode", "rpc", "--model", "openai/gpt-4o"])
    actual = await replies(
        [port, "chat", "--mode", "rpc", "--model", "gpt-4o", "--url", "http://127.0.0.1:1", "."],
        port_config={"models": {"gpt-4o": {"model": "gpt-4o", "context": 128000}}},
    )
    differences = 0
    for (kind, fields), left, right in zip(REQUESTS, expected, actual):
        if left == right:
            print("MATCH", kind, json.dumps(fields, ensure_ascii=False))
        else:
            differences += 1
            print("DIFFERENCE", kind, json.dumps(fields, ensure_ascii=False))
            for label, frame in (("omp", left), ("ompulse", right)):
                print(label, json.dumps(frame, sort_keys=True, ensure_ascii=False))
    print(f"{len(REQUESTS) - differences}/{len(REQUESTS)} identical replies")
    return int(bool(differences))


if __name__ == "__main__":
    raise SystemExit(asyncio.run(main()))
