#!/usr/bin/env python3
"""
Example: Python client for vLLM Metal API

This script demonstrates how to interact with a vLLM server
running on Mac Silicon with Metal support.

Requirements:
    pip install openai requests

Usage:
    python python_client.py
"""

import os

# Configuration
BASE_URL = os.getenv("VLLM_BASE_URL", "http://127.0.0.1:8000")
MODEL = os.getenv("MODEL", "mlx-community/Llama-3.2-1B-Instruct-4bit")


def example_with_requests():
    """Example using the requests library directly."""
    import requests

    print("=" * 50)
    print("Example: Using requests library")
    print("=" * 50)
    print()

    # Text completion
    response = requests.post(
        f"{BASE_URL}/v1/completions",
        json={
            "model": MODEL,
            "prompt": "The meaning of life is",
            "max_tokens": 50,
            "temperature": 0.7,
        },
    )
    result = response.json()
    print("Completion result:")
    print(result["choices"][0]["text"])
    print()


def example_with_openai():
    """Example using the OpenAI Python client."""
    try:
        from openai import OpenAI
    except ImportError:
        print("OpenAI library not installed. Run: pip install openai")
        return

    print("=" * 50)
    print("Example: Using OpenAI Python client")
    print("=" * 50)
    print()

    client = OpenAI(
        base_url=f"{BASE_URL}/v1",
        api_key="not-needed",  # vLLM doesn't require API key by default
    )

    # Chat completion
    print("Chat completion:")
    response = client.chat.completions.create(
        model=MODEL,
        messages=[
            {"role": "system", "content": "You are a helpful assistant."},
            {"role": "user", "content": "Explain quantum computing in one sentence."},
        ],
        max_tokens=100,
        temperature=0.7,
    )
    print(response.choices[0].message.content)
    print()

    # Streaming chat
    print("Streaming chat:")
    stream = client.chat.completions.create(
        model=MODEL,
        messages=[
            {"role": "user", "content": "Count from 1 to 5 slowly."},
        ],
        max_tokens=50,
        stream=True,
    )
    for chunk in stream:
        if chunk.choices[0].delta.content:
            print(chunk.choices[0].delta.content, end="", flush=True)
    print()
    print()


def example_batch_processing():
    """Example of batch processing multiple prompts."""
    import requests

    print("=" * 50)
    print("Example: Batch processing")
    print("=" * 50)
    print()

    prompts = [
        "Python is a",
        "JavaScript is a",
        "Rust is a",
    ]

    print("Processing multiple prompts...")
    for prompt in prompts:
        response = requests.post(
            f"{BASE_URL}/v1/completions",
            json={
                "model": MODEL,
                "prompt": prompt,
                "max_tokens": 30,
                "temperature": 0.5,
            },
        )
        result = response.json()
        completion = result["choices"][0]["text"].strip()
        print(f"  {prompt}{completion}")
    print()


def main():
    print()
    print("vLLM Metal Python Client Examples")
    print(f"Server: {BASE_URL}")
    print(f"Model: {MODEL}")
    print()

    # Check server health
    import requests

    try:
        requests.get(f"{BASE_URL}/health", timeout=5)
    except requests.exceptions.ConnectionError:
        print(f"Error: Cannot connect to server at {BASE_URL}")
        print("Make sure the vLLM server is running:")
        print("  ./examples/serve_model.sh")
        return

    example_with_requests()
    example_with_openai()
    example_batch_processing()

    print("=" * 50)
    print("All examples completed!")
    print("=" * 50)


if __name__ == "__main__":
    main()
