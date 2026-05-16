#!/usr/bin/env python3
"""Fetch the welcome page from the provisioned server and save it to welcome.html.

Usage: python verify_welcome.py <PUBLIC_IP>
"""
import sys
import requests


def main():
    if len(sys.argv) != 2:
        print("Usage: python verify_welcome.py <PUBLIC_IP>")
        sys.exit(2)
    ip = sys.argv[1]
    url = f'http://{ip}/'
    try:
        r = requests.get(url, timeout=10)
    except Exception as e:
        print(f"Error fetching {url}: {e}")
        sys.exit(1)
    with open('welcome.html', 'wb') as f:
        f.write(r.content)
    print(f"Saved welcome page to welcome.html (HTTP {r.status_code})")


if __name__ == '__main__':
    main()
