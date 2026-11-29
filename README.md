# Power System Load Flow
This balanced three-bus example calculates how two loads affect voltage on a small transmission network. The model uses one slack bus, two PQ buses, series line impedances and a common 100 MVA base.

| Branch | Series impedance (pu) |
|---|---:|
| 1–2 | 0.02 + j0.06 |
| 1–3 | 0.08 + j0.24 |
| 2–3 | 0.06 + j0.18 |

Bus 1 holds 1.04 pu at 0°. Buses 2 and 3 consume 50 MW / 20 MVAr and 60 MW / 25 MVAr. Loads have negative net injections. The example omits shunts and tap changers.

## Solve
The script stamps each branch admittance into Y-bus and initializes both PQ voltages at 1∠0°. Each Gauss–Seidel sweep updates bus 2, then uses its new voltage to update bus 3. After each sweep the script calculates complex injection from the new voltages. It stops when the largest absolute active or reactive mismatch at either PQ bus falls below 1e-8 pu.

| Bus | Type | Voltage (pu) | Angle (°) |
|---:|---|---:|---:|
| 1 | Slack | 1.04000 | 0.000 |
| 2 | PQ | 1.00567 | −2.097 |
| 3 | PQ | 0.97108 | −4.256 |

Bus 3 has the lowest voltage in this case. The solution converges in 13 sweeps with a final maximum mismatch of 4.97e-9 pu.

![Convergence history](results/convergence.png)

## Reproduce
In base MATLAB, open this folder and run `run_demo`. It prints Y-bus, bus voltages, angles and injections. Adjust the load vector S to study the effect of demand.

[MATLAB script](run_demo.m) · [Full bus results](results/buses.csv)

This portfolio example uses illustrative system data. The reference results were checked against an independent nonlinear power-balance solution in Python.

## Four-bus extension and branch flows
The same script adds a 25 MW / 10 MVAr load at bus 4 and connects it to buses 2 and 3 through 0.04 + j0.12 pu and 0.03 + j0.09 pu branches. With this topology the solver takes 38 sweeps. Bus 4 settles at 0.96843 pu and -4.453°. Each sending-end flow uses Sᵢⱼ = Vᵢ conj[(Vᵢ−Vⱼ)/Zᵢⱼ].

[Four-bus voltages](results/four_bus.csv) · [Branch powers and losses for both cases](results/branch_flows.csv)
