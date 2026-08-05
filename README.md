# PS/2 Keyboard Interface on DE1-SOC

As part of the IC Design Training program, I implemented a PS/2 Keyboard Interface. This project involved direct communication with a PS/2 Keyboard and converting the pressed key into its relevant hex scan code on the seven-segment display of the DE1-SOC FPGA.

## PS/2 Keyboards
PS/2 Keyboards are an older version of computer keyboards that use a round, 6-pin, mini-DIN connector. It uses hardware interrupts to communicate with the computer rather than today's USB protocols. Only 4 out of the 6 pins are used: Data, Clock, Ground and 5V Power. 


Since, the keyboard generates it's own clock, my interface consisted of:

- Synchronizing the asynchronous clock input of the keyboard using two flip-flops

- Shift register that stores the incoming scan code of each key from the keyboard

- Decoder that translates the scan code into the appropriate hex values

- Driver that displays the hex value on the seven-segment displays 

<div align="center">
  <img src="keyboard.jpeg" alt="PS/2 Keyboard">
  <i>PS/2 Keyboard</i>
</div>

## Reference Table For Scan Codes
### Standard Keys
| Key | Make Code | Break Code |
| :--- | :--- | :--- |
| **A** | `1C` | `F0 1C` |
| **B** | `32` | `F0 32` |
| **C** | `21` | `F0 21` |
| **D** | `23` | `F0 23` |
| **E** | `24` | `F0 24` |
| **F** | `2B` | `F0 2B` |
| **G** | `34` | `F0 34` |
| **H** | `33` | `F0 33` |
| **I** | `43` | `F0 43` |
| **J** | `3B` | `F0 3B` |
| **K** | `42` | `F0 42` |
| **L** | `4B` | `F0 4B` |
| **M** | `3A` | `F0 3A` |
| **N** | `31` | `F0 31` |
| **O** | `44` | `F0 44` |
| **P** | `4D` | `F0 4D` |
| **Q** | `15` | `F0 15` |
| **R** | `2D` | `F0 2D` |
| **S** | `1B` | `F0 1B` |
| **T** | `2C` | `F0 2C` |
| **U** | `3C` | `F0 3C` |
| **V** | `2A` | `F0 2A` |
| **W** | `1D` | `F0 1D` |
| **X** | `22` | `F0 22` |
| **Y** | `35` | `F0 35` |
| **Z** | `1A` | `F0 1A` |
| **0** | `45` | `F0 45` |
| **1** | `16` | `F0 16` |
| **2** | `1E` | `F0 1E` |
| **3** | `26` | `F0 26` |
| **4** | `25` | `F0 25` |
| **5** | `2E` | `F0 2E` |
| **6** | `36` | `F0 36` |
| **7** | `3D` | `F0 3D` |
| **8** | `3E` | `F0 3E` |
| **9** | `46` | `F0 46` |
| **Space** | `29` | `F0 29` |
| **Enter** | `5A` | `F0 5A` |
| **Escape** | `76` | `F0 76` |
| **Backspace** | `66` | `F0 66` |
| **Tab** | `0D` | `F0 0D` |
| **Caps Lock** | `58` | `F0 58` |
| **Left Shift** | `12` | `F0 12` |
| **Right Shift** | `59` | `F0 59` |
| **Left Ctrl** | `14` | `F0 14` |
| **Left Alt** | `11` | `F0 11` |

### Function Keys

| Key | Make Code | Break Code |
| :--- | :--- | :--- |
| **F1** | `05` | `F0 05` |
| **F2** | `06` | `F0 06` |
| **F3** | `04` | `F0 04` |
| **F4** | `0C` | `F0 0C` |
| **F5** | `03` | `F0 03` |
| **F6** | `0B` | `F0 0B` |
| **F7** | `83` | `F0 83` |
| **F8** | `0A` | `F0 0A` |
| **F9** | `01` | `F0 01` |
| **F10** | `09` | `F0 09` |
| **F11** | `78` | `F0 78` |
| **F12** | `07` | `F0 07` |

### Extended Keys (Prefix `E0`)

| Key | Make Code | Break Code |
| :--- | :--- | :--- |
| **Up Arrow** | `E0 75` | `E0 F0 75` |
| **Down Arrow** | `E0 72` | `E0 F0 72` |
| **Left Arrow** | `E0 6B` | `E0 F0 6B` |
| **Right Arrow** | `E0 74` | `E0 F0 74` |
| **Insert** | `E0 70` | `E0 F0 70` |
| **Delete** | `E0 71` | `E0 F0 71` |
| **Home** | `E0 6C` | `E0 F0 6C` |
| **End** | `E0 69` | `E0 F0 69` |
| **Page Up** | `E0 7D` | `E0 F0 7D` |
| **Page Down** | `E0 7A` | `E0 F0 7A` |
| **Right Ctrl** | `E0 14` | `E0 F0 14` |
| **Right Alt** | `E0 11` | `E0 F0 11` |
| **Left GUI (Win)** | `E0 1F` | `E0 F0 1F` |
| **Right GUI (Win)**| `E0 27` | `E0 F0 27` |
| **Apps / Menu** | `E0 2F` | `E0 F0 2F` |

## Output on DE1-SOC

<div align="center">
  <img src="A.jpeg" alt="Letter A Output">
  <i>Output of Letter A</i>
</div>

<div align="center">
  <img src="B.jpeg" alt="Letter B Output">
  <i>Output of Letter B</i>
</div>

## Waveform
The following is the waveform of the implemented circuit: 
<div align="center">
  <img src="waveform1.png" alt="Simulation Output">
</div>
<div align="center">
  <img src="waveform2.png" alt="Simulation Output">
</div>

