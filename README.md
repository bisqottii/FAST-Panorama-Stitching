## Introduction

This project implements the **FAST (Features from Accelerated Segment Test)** interest point detector and uses it to create **panoramic images**.  

The main objectives include:

- Detecting interest points using the FAST detector.  
- Refining FAST points with the **Harris cornerness measure** to create FASTR points.  
- Generating feature descriptors and matching points between image pairs.  
- Computing homographies using **RANSAC** to stitch images together.  
- Creating panoramas from pairs and sets of four images.  

Visualizations highlight the detected points, matching results, and the final panoramas.


## 1: Image Sets

Four sets of images are used to generate panoramas. Each image has been resized to have the longer dimension equal to 750 pixels.

**Set 1:**
<img src="assets/S1-im1.png" alt="S1 image 1" width="300">
<img src="assets/S1-im2.png" alt="S1 image 2" width="300">

**Set 2:**
<img src="assets/S2-im1.png" alt="S2 image 1" width="300">
<img src="assets/S2-im2.png" alt="S2 image 2" width="300">

**Set 3:**
<img src="assets/S3-im1.png" alt="S3 image 1" width="300">
<img src="assets/S3-im2.png" alt="S3 image 2" width="300">

**Set 4:**
<img src="assets/S4-im1.png" alt="S4 image 1" width="300">
<img src="assets/S4-im2.png" alt="S4 image 2" width="300">


## 2: FAST Feature Detector

The FAST detector identifies interest points based on brightness differences with surrounding pixels.

**Detected FAST points for sets 1 and 2:**
<img src="assets/S1-fast.png" alt="S1 FAST" width="300">
<img src="assets/S2-fast.png" alt="S2 FAST" width="300">


## 2.1: FASTR Feature Detector

FASTR points are a refined set of FAST points, filtered using the **Harris cornerness measure** to remove weaker points.

**Detected FASTR points for sets 1 and 2:**
<img src="assets/S1-fastR.png" alt="S1 FASTR" width="300">
<img src="assets/S2-fastR.png" alt="S2 FASTR" width="300">

Average detection times show that FASTR is faster and produces cleaner points:

- **Average FAST Detection Time:** 0.0409 seconds  
- **Average FASTR Measurement Time:** 0.0271 seconds  

FASTR reduces noise and focuses on stronger features.


## 3: Feature Description and Matching

Feature descriptors were generated using SURF for both FAST and FASTR points. Points were matched between image pairs.

**Set 1 Matches:**
<img src="assets/S1-fastMatch.png" alt="S1 FAST Match" width="600">
<br><br>
<img src="assets/S1-fastRMatch.png" alt="S1 FASTR Match" width="600">

**Set 2 Matches:**
<img src="assets/S2-fastMatch.png" alt="S2 FAST Match" width="600">
<br><br>
<img src="assets/S2-fastRMatch.png" alt="S2 FASTR Match" width="600">

Observations:

- FASTR significantly reduces noisy matches.  
- Some areas in FAST matches show less defined edges, especially around complex textures, whereas FASTR matches are cleaner.  


## 4: RANSAC and Panoramas

RANSAC was used to compute homographies for stitching the images.

**Panoramas for Sets 1–4 using FASTR points:**
<img src="assets/S1-panorama.png" alt="S1 Panorama" width="600">
<br><br>
<img src="assets/S2-panorama.png" alt="S2 Panorama" width="600">
<br><br>
<img src="assets/S3-panorama.png" alt="S3 Panorama" width="600">
<br><br>
<img src="assets/S4-panorama.png" alt="S4 Panorama" width="600">

Observations:

- FAST detects more points, including noisy areas, requiring higher RANSAC tolerance.  
- FASTR produces fewer points with lower outliers, allowing RANSAC to use lower tolerance and fewer trials.  
- FASTR results in cleaner and faster panorama stitching.


## 5: Stitching Four Images

Two sets of four images were stitched into larger panoramas using FASTR points:

**Large Panorama 1 (Set 3–4):**
<img src="assets/S3-S4-panorama.png" alt="S3-S4 Large Panorama" width="600">

Observations:

- Stitching four images highlights alignment accuracy and robustness of FASTR with RANSAC.  
- Using FASTR points ensures cleaner results even with multiple overlapping images.


## Summary

This project demonstrates the complete pipeline of feature detection, refinement, description, matching, and panoramic stitching:

- **FAST** detects interest points efficiently.  
- **FASTR** refines points for better quality and speed.  
- Feature matching and RANSAC homography estimation produce accurate panoramas.  
- Stitching multiple images validates the robustness of the method.  

All images, visualizations, and panoramas shown were generated using the included MATLAB code, fully reproducible with the original image sets.
