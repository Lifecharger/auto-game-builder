"""
Meshy AI — Check credit balance (Meshy API v2, free call)

Usage:
  python meshy_balance.py
"""

from meshy_client import balance

result = balance()
print(f"Meshy credits: {result.get('balance', 'unknown')}")
if result.get("monthly_credits") is not None or result.get("permanent_credits") is not None:
    print(f"  monthly: {result.get('monthly_credits')}  permanent: {result.get('permanent_credits')}  "
          f"monthly reset: {result.get('monthly_resets_at')}")
