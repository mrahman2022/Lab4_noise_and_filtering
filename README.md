# Lab 4: Noise and Filtering — Image Processing (Mathematical Algorithms / DSP)

**Student Name:** Mahfuzur Rahaman  
**Program:** Bachelor of Engineering in IoT 
**University:** Savonia University of Applied Sciences  
**Course:** Mathematical Algorithms (DSP) — Image Processing Labs  
**Lab No.:** 4 — Noise and Filtering  

---

## 🎯 Objective
To model common image noise types (Gaussian and Salt-and-Pepper), measure image quality using **Mean-Square Error (MSE)** and **Signal-to-Noise Ratio (SNR)**, and compare **mean**, **median**, and **Gaussian** filters for effective noise reduction.

---

## 🧩 Steps & Key Results

### 1️⃣ Noise Modelling
- **Gaussian noise:** `imnoise(I,'gaussian',0,0.01)`
- **Salt & Pepper noise:** `imnoise(I,'salt & pepper',0.05)`
  
**Observation:**  
Gaussian noise appears as fine grain across the image, while Salt-and-Pepper noise shows as random black and white pixels.

---

### 2️⃣ Quality Metrics (Before Filtering)

| Noise Type | MSE (↓) | SNR (dB, ↑) |
|-------------|----------|-------------|
| Gaussian | 0.0097 | 10.13 |
| Salt & Pepper | 0.0236 | 6.28 |

> Higher MSE means more distortion; higher SNR means better image quality.

---

### 3️⃣ Filters Used

| Filter | Type | MATLAB Function |
|--------|------|------------------|
| Mean (3×3) | Linear | `imfilter(I,h_avg,'replicate')` |
| Gaussian (σ=0.7) | Linear | `imfilter(I,h_gauss,'replicate')` |
| Median (3×3) | Nonlinear | `medfilt2(I,[3 3])` |

---

### 4️⃣ Filter Performance Summary

| Noise Type | Best Filter | Reason |
|-------------|-------------|--------|
| **Salt & Pepper** | **Median Filter** | Removes impulsive pixels without blurring edges |
| **Gaussian Noise** | **Gaussian Filter** | Matches the statistical distribution of noise and preserves smoothness |

**Example metric:**  
For Salt & Pepper → `MSE (avg)=0.0109`, `MSE (median)=0.0042` → Median clearly performs best.

---

## 💬 Reflections

1. **Which noise is best removed by median filter? Why?**  
   Salt-and-Pepper noise, because the median filter effectively removes isolated bright/dark pixels while keeping edges intact.

2. **Why does linear filtering blur edges more?**  
   Linear filters (mean/Gaussian) average neighboring pixels, smoothing both noise and edges—resulting in loss of sharpness.

3. **How can adaptive filters preserve detail?**  
   Adaptive filters adjust kernel size or weights based on local variance.  
   Examples: **Adaptive Median**, **Bilateral**, and **Non-Local Means** filters maintain edges while removing noise.

---

## 📁 Submission Summary
**Files Submitted:**
- `Lab4_NoiseFiltering.m` — MATLAB script  
- `README.md` — Report with reflections  
- Image outputs (optional screenshots)

**GitHub Commands:**
```bash
git add .
git commit -m "Added Lab 4: Noise and Filtering with reflections"
git push origin main
