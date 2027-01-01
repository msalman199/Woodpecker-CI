#!/usr/bin/env python3
"""Unit tests for the sample application."""
import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'src'))

from app import add_numbers, multiply_numbers

def test_add_numbers():
    assert add_numbers(2, 3) == 5
    assert add_numbers(-1, 1) == 0
    print("Addition tests passed!")

def test_multiply_numbers():
    assert multiply_numbers(2, 3) == 6
    assert multiply_numbers(-1, 1) == -1
    print("Multiplication tests passed!")

if __name__ == "__main__":
    test_add_numbers()
    test_multiply_numbers()
    print("All tests passed!")
