import asyncio
import argparse
import websockets
import sys

async def run(host, port, cmd):
    uri = f"ws://{host}:{port}"
    try:
        async with websockets.connect(uri) as ws:
            # Send the command with CRLF (standard for AT commands)
            await ws.send(cmd + "\r\n")
            
            full_response = ""
            while True:
                try:
                    # Set a timeout to wait for chunks
                    msg = await asyncio.wait_for(ws.recv(), timeout=2.0)
                    full_response += msg
                    # Check for standard AT command terminators
                    if "OK" in msg or "ERROR" in msg:
                        break
                except asyncio.TimeoutError:
                    # Timeout reached, assume no more data for this command
                    break
            
            print(full_response, end="")
            
    except Exception as e:
        # Print error to stdout so it can be captured by the caller (Lua)
        # Lua uses io.popen which captures stdout.
        print(f"Error: {e}")

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--host", required=True)
    p.add_argument("--port", type=int, required=True)
    p.add_argument("--cmd", required=True)
    a = p.parse_args()
    asyncio.run(run(a.host, a.port, a.cmd))

if __name__ == "__main__":
    main()
