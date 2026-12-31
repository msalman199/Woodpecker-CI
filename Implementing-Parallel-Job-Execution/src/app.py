#!/usr/bin/env python3
"""Simple demo application."""

def add_numbers(a, b):
    return a + b

def multiply_numbers(a, b):
    return a * b

def main():
    print("Sample Application Running")
    print(f"Addition result: {add_numbers(5, 3)}")
    print(f"Multiplication result: {multiply_numbers(4, 6)}")

if __name__ == "__main__":
    main()
