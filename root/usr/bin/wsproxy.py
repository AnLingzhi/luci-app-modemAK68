import asyncio
import argparse
import websockets

async def run(host, port, cmd):
    uri = f"ws://{host}:{port}"
    async with websockets.connect(uri) as ws:
        await ws.send(cmd)
        msg = await ws.recv()
        print(msg, end="")

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--host", required=True)
    p.add_argument("--port", type=int, required=True)
    p.add_argument("--cmd", required=True)
    a = p.parse_args()
    asyncio.run(run(a.host, a.port, a.cmd))

if __name__ == "__main__":
    main()

