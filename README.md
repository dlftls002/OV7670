# 🖥️ FPGA SystemVerilog VGA Display Controller & Image Upscaler

> **Xilinx Artix-7 (Basys-3) FPGA** 환경에서 **SystemVerilog**로 직접 설계한 **VGA 타이밍 디코더**, **ColorBar 패턴 제네레이터**, **ROM 이미지 출력 및 2배 화면 업스케일링(2x Upscaling)** 컨트롤러 프로젝트입니다.

---

## 🛠️ 기술 스택 및 개발 환경 (Tech Stack)

| 구분 (Category) | 내용 (Details) |
| :--- | :--- |
| **언어 (Language)** | SystemVerilog |
| **개발 툴 (Development Tool)** | Xilinx Vivado ML Edition |
| **대상 보드 (FPGA Board)** | Digilent Basys-3 (Xilinx Artix-7 XC7A35T-1CPG236C) |
| **디스플레이 규격 (Display Spec)** | VGA 640x480 @ 60Hz (Pixel Clock: 25MHz) |
| **출력 해상도 (Output Resolution)** | 640x480 (RGB444, 12-bit Color) |
| **이미지 ROM 해상도 (ROM Spec)** | 320x240 (1:1 Output & Real-time 2x Upscaling) |

---

## 📌 프로젝트 개요 (Overview)

본 프로젝트는 FPGA를 이용하여 640x480 @ 60Hz 표준 VGA 영상 신호(`h_sync`, `v_sync`, `RGB444`)를 직접 생성하고, DIP 스위치 입력을 통해 **RGB 색상 조절, NTSC ColorBar 출력, ROM 이미지 1:1 디스플레이, 2배 Upscale 이미지 디스플레이** 등 4가지 동작 모드를 실시간으로 전환할 수 있도록 구현한 디지털 시스템입니다.

### 🌟 Key Highlights
- **VGA Timing Generator**: 100MHz 시스템 클럭을 분주하여 25MHz Pixel Clock을 생성하고, H-Sync/V-Sync 및 Visible Display Area(`de`) 타이밍 구현
- **Image ROM Integration**: 320x240 해상도의 RGB565/RGB444 이미지 메모리(`.mem`) 파일 읽기 및 디스플레이 제어
- **Real-time 2x Upscaling**: 비트 시프트 연산(`x_pixel[9:1]`, `y_pixel[9:1]`)을 활용하여 저해상도(320x240) 이미지를 640x480 전체 화면으로 연산 지연 없이 실시간 확대

---

## 🏗️ 시스템 아키텍처 (System Architecture)

```mermaid
graph TD
    CLK[100MHz System Clock] --> U_VGA_Dec[VGA_Decoder]
    RST[Reset Button] --> U_VGA_Dec
    
    subgraph VGA_Decoder Block
        U_PCLK[pclk_gen<br/>100MHz -> 25MHz]
        U_CNT[pixel_counter<br/>H: 0~799, V: 0~524]
        U_DEC[vga_decoder<br/>H_Sync, V_Sync, DE, X/Y Pixel]
    end

    U_VGA_Dec -->|x_pixel, y_pixel, de| U_ColorBar[ColorBar Generator]
    U_VGA_Dec -->|x_pixel, y_pixel, de| U_Reader[ImgROM_Reader]
    
    SW_RGB[sw_red/green/blue] --> U_SW_RGB[VGA_RGB_SW]
    
    U_Reader -->|addr| U_ROM[ImgROM<br/>320x240 .mem]
    U_ROM -->|imgPxlData| U_Reader
    
    U_SW_RGB -->|w_sw_color| MUX[mux_4x1 Mode Selector]
    U_ColorBar -->|w_color_bar| MUX
    U_Reader -->|w_rom| MUX
    
    SW_MODE[sw_mode[1:0]] -->|Select Mode| MUX
    SW_MODE -->|Upscale Bit Shift| U_Reader
    
    MUX -->|port_red/green/blue| VGA_OUT[VGA Port<br/>Red/Green/Blue 4-bit]
    U_VGA_Dec -->|h_sync, v_sync| VGA_OUT
```

---

## 🎛️ 동작 모드 (Operating Modes)

보드의 `sw_mode[1:0]` DIP 스위치 설정을 통해 출력 모드를 전환할 수 있습니다.

| `sw_mode[1:0]` | 모드명 | 설명 |
| :---: | :--- | :--- |
| `2'b00` | **RGB SW Control** | DIP 스위치(`sw_red`, `sw_green`, `sw_blue`) 입력값으로 화면 전체 색상 수동 조절 |
| `2'b01` | **ColorBar Generator** | 표준 8-컬러 멀티바(White, Yellow, Cyan, Green, Magenta, Red, Blue 등) 패치 출력 |
| `2'b10` | **ROM Image (1:1)** | 320x240 원본 해상도 이미지를 화면 좌상단에 1:1 매핑하여 출력 |
| `2'b11` | **ROM Image (2x Upscale)** | 비트 시프트를 통해 320x240 이미지를 640x480 전체 화면으로 2배 확대 출력 |

---

## 📂 모듈 구조 및 설명 (Module Details)

| 모듈명 | 주요 기능 및 서브 모듈 |
| :--- | :--- |
| [`top_VGA`] | 최상위 Top 모듈. 모드 선택 MUX 및 업스케일링 좌표 연산 지원 |
| [`VGA_Decoder`] | 25MHz PCLK 생성 (`pclk_gen`), 카운터 (`pixel_counter`), Sync 타이밍 분기 (`vga_decoder`) |
| [`ColorBar`] | X/Y Pixel 좌표에 따른 컬러 패치 영역 구분 및 RGB ColorBar 생성 |
| [`VGA_RGB_SW`] | 사용자 DIP 스위치 12-bit 입력을 VGA RGB 출력 신호로 버퍼링 |
| [`ImgROM`] | `$readmemh`를 이용해 `.mem` 픽셀 데이터를 메모리에 정적 로딩 |
| [`ImgROM_Reader`] | 현재 픽셀 좌표(`x_pixel`, `y_pixel`) 기반 ROM 메모리 주소 계산 (`addr = 320 * y + x`) 및 RGB444 변환 |

---

## 🔍 핵심 설계 및 연산 원리

### 1. VGA 640x480 @ 60Hz Timing Specifications
- **Pixel Clock**: $100\text{ MHz} \div 4 = 25\text{ MHz}$
- **Horizontal**: Visible(640) + Front Porch(16) + Sync Pulse(96) + Back Porch(48) = Total **800 Pixels**
- **Vertical**: Visible(480) + Front Porch(10) + Sync Pulse(2) + Back Porch(33) = Total **525 Lines**

### 2. 2x Real-Time Image Upscaling Logic
ROM에 저장된 이미지 해상도는 **320x240**이며, VGA 디스플레이 영역은 **640x480**입니다. 하드웨어 리소스 연산을 최적화하기 위해 비트 오른쪽 시프트(`>> 1`) 연산을 활용했습니다.

```systemverilog
// top_VGA.sv 내 좌표 변환 파이프라인
assign f_x_pixel = (sw_mode == 2'b11) ? x_pixel[9:1] : x_pixel;
assign f_y_pixel = (sw_mode == 2'b11) ? y_pixel[9:1] : y_pixel;
```
- VGA 픽셀 카운터 좌표 `x_pixel(0~639)`을 2로 나누어(`x_pixel[9:1]`) ROM 좌표 `(0~319)`에 1:2 비율 매핑
- 복잡한 하드웨어 나눗셈기 대신 **Sub-bus Selection(비트 시프트)**으로 구현하여 지연 시간 없이 **2배 확대** 효과 달성

---

## 🔌 Hardware Pin Assignment (Basys-3 XDC)

| Signal Name | FPGA Pin | Direct Description |
| :--- | :--- | :--- |
| `clk` | **W5** | 100 MHz System Clock |
| `rst` | **U18** | Center Push Button (Reset) |
| `h_sync` | **P19** | VGA Horizontal Sync Output |
| `v_sync` | **R19** | VGA Vertical Sync Output |
| `port_red[3:0]` | **G19, H19, J19, N19** | VGA Red Color Output (4-bit) |
| `port_green[3:0]` | **J17, H17, G17, D17** | VGA Green Color Output (4-bit) |
| `port_blue[3:0]` | **N18, L18, K18, J18** | VGA Blue Color Output (4-bit) |
| `sw_mode[1:0]` | **T1, R2** | SW14, SW15 Mode Selection |

---

## 🚀 시작하기 (Getting Started)

1. **Xilinx Vivado 프로젝트 생성**
   - Target Device: `xc7a35tcpg236-1` (Basys-3 Board)
2. **소스 파일 추가**
   - `sources_1/imports/VGA/` 및 `sources_1/new/` 내의 SystemVerilog (`.sv`) 파일들 추가
   - `sources_1/new/` 디렉터리의 `.mem` 이미지 데이터 파일 추가
3. **제약 파일(XDC) 추가**
   - `constrs_1/imports/Ondevice_dongwoo/Basys-3-Master.xdc` 설정
4. **Synthesis -> Implementation -> Generate Bitstream**
5. **Hardware Manager**를 열고 Basys-3 보드에 비트스트림(`.bit`) 다운로드 후 동작 확인
