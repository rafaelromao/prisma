"""Nominal PCB v2 power feature placement in the shared design coordinate frame.

The same board coordinates are used on both faces. These locations are subject
to routing, mechanical and physical qualification (PCB_V2.md).
"""
GROUND_JUMPERS = {"F": ("JG_L", "X_L13", "left"), "B": ("JG_R", "X_L2", "right")}
GROUND_SPOT = (33.0, 29.2)
POWER_TEST_POINTS = {"TP1": ("BAT+", (33.0, 23.2)),
                     "TP2": ("VBAT", (33.0, 26.2)),
                     "TP3": ("GND", (33.0, 32.0))}
GROUND_BRIDGE_SIZE = (2.2, 1.4)
GROUND_BRIDGE_HEIGHT = 0.5
TEST_POINT_DIAMETER = 1.5
