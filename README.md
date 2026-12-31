# OFDM-Wireless-Communication-System

OFDM Wireless Communication System

Project Overview:

This project implements and analyses an Orthogonal Frequency Division Multiplexing (OFDM) wireless communication system using MATLAB.

The system uses 16-QAM modulation and evaluates its performance over two channel conditions:

- Additive White Gaussian Noise (AWGN)
- Multipath Channel with AWGN

MMSE equalization is implemented to compensate for multipath channel effects.

System Parameters:

| Parameter | Value |
|---|---|
| Modulation | 16-QAM |
| Number of Subcarriers | 64 |
| Cyclic Prefix Length | 16 |
| Number of OFDM Symbols | 2000 |
| SNR Range | 0–20 dB |
| Channel Equalization | MMSE |

System Workflow:

1. Random Input Bit Generation
2. 16-QAM Modulation
3. Serial-to-Parallel Conversion
4. 64-Point IFFT
5. Cyclic Prefix Addition
6. Wireless Channel Transmission
7. Cyclic Prefix Removal
8. FFT Demodulation
9. MMSE Equalization (Multipath Channel)
10. 16-QAM Demodulation
11. Bit Error Rate (BER) Calculation

Performance Analysis:

The system performance is evaluated by calculating the Bit Error Rate (BER) at different Signal-to-Noise Ratio (SNR) values.

The BER performance of the AWGN and Multipath channels is compared using a MATLAB-generated graph.

Tools and Technologies:

- MATLAB
- Digital Communication
- OFDM
- 16-QAM Modulation
- MMSE Equalization

Project Objective:

To simulate an OFDM wireless communication system and analyse its BER performance under AWGN and multipath channel conditions.