# Manchester Data Encoder and Decoder

The encoder maps 0 to 01 and 1 to 10. The receiver groups two enabled half samples after reset. Equal halves flag an error. The demo assembles a byte MSB first; clock recovery is outside the circuit.

[Open the interactive demo](https://thinh-2149.github.io/manchester-codec/) · [GitHub Actions](https://github.com/Thinh-2149/manchester-codec/actions/workflows/verify.yml)

## Circuit

```mermaid
flowchart LR
    A["Input bit"] --> B["Manchester encoder"] --> C["Aligned half-bit receiver"] --> D["Transition check"] --> E["Decoded bit and flags"]
```

## Signal interface

| Signal | Direction | Width (bits) | Meaning |
| --- | --- | --- | --- |
| `clk` | in | 1 | Rising-edge clock. |
| `reset` | in | 1 | Active-high synchronous reset. |
| `bit_in` | in | 1 | Input bit for the combinational encoder. |
| `encoded` | out | 2 | First transmitted half is bit 1. |
| `half_valid`, `half_in` | in | 1 | Enable and sampled level at the receiver. |
| `decoded` | out | 1 | Most recent valid decoded bit. |
| `valid`, `error` | out | 1 | One-cycle indication on the second accepted half. |

Clock and reset are synchronous to the rising edge. Apply reset for at least one rising edge before driving a transaction.

## Experiments and checks

- **Uniform frames.** Decode all zeros, then all ones. Both uniform frames decode correctly.
- **Bit order.** Encode A5 and decode left to right. Decoded 10100101 = A5.
- **Break a transition.** Turn bit 7 from 10 into 00. Only bit 7 reports an invalid pair.

The interactive controls run a JavaScript model. Open **Recorded RTL samples** to inspect captured simulator output for the deployed commit. Drive all four half-bit pairs at the aligned receiver input.

## Reproduce

Install Icarus Verilog, Yosys, Node.js and Bash. From the repository root run

```sh
bash verify.sh
python3 -m http.server 8000 --directory dist
```

Open `http://localhost:8000/` to explore the locally built page. The self-checking SystemVerilog testbench stops on an incorrect result. Yosys synthesizes the top module and runs `check -assert` on its netlist. The `rtl-verification` artifact includes the VCD waveform, CSV and JSON samples, simulation and synthesis logs, and the synthesized JSON netlist. The final Actions job opens the deployed revision at 390 px, runs all three browser scenarios and validates the source link and recorded samples.
