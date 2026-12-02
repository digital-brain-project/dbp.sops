# MRI sequence { #acquisition-mri }

## Functional sequences - general principles
The exact fMRI data acquisition sequence may differ slightly between different sites, scanners, and even between different behavioral paradigms. In general, the decision was to, whenever possible, respect the following guidelines in order of priority: 

* 2mm isotropic resolution
* Full brain coverage including the entire cerebellum (slice stack of 138mm -> 68-69 slices)
* TR between 1.2-1.5s 
* Multi-band acceleration factor between 2-4
* In-slice acceleration when necessary 

### Coverage / orientation
A slightly tilted slice upward titled slice acquisition is recommended. 

When planning the slice orientation, ensure that you look at the coverage on a para-sagittal navigator image (3-4cm out from the midline), not just on the mid-sagittal navigator image to ensure that the entire cerebellum and anterior temporal pole is adequately covered.   

### 3T sequences
For the 3T scanner (Geneva, Siemens MAGNETOM 3.0T XR) we are currently using the sequence `func-bold_task-task_run-02_acq-MB4p1`:

* 2.3 mm isotropic resolution
* 60 slices (138 mm slice stack)
* Multi-band factor of 4
* iPAT (GRAPPA): none (Phase Partial Fourier: 7/8)
* TR: 1350 ms
* TE: 31.8 ms
* Flip angle: 64 deg
* Phase encoding: A-P

All technical details can be found in the following PDF (see `func-bold_task-task_run-02_acq-MB4p1`, pages 5–7): [3T_BOLD_mb4p1_sequence.pdf](assets/pdfs/3T_BOLD_mb4p1_sequence.pdf)

The pilot comparison between `MB3p2` and `MB4p1` (phantom tSNR, slice covariance, EPI distortions, and task-vs-rest GLM reliability) that motivated selecting `MB4p1` for 3T is documented here: [DBP_MRI_3T_SequenceComparison.pptx](assets/slides/DBP_MRI_3T_SequenceComparison.pptx)

### 7T sequences 
For the 7T scanner (Glasgow, Western) we are currently using the sequence mbep2d_bold_mb3_p2_AP 2iso_full: 

* 2mm isotropic resolution
* 69 slices 
* Multi-band factor of 3 
* iPAT (Grappa): 2 
* TR: 1250ms 
* TE: 20ms 
* Phase encoding: A-P 

All technical details can be found in the following PDF: [7T_BOLD_mb3p2_sequence.pdf](assets/pdfs/7T_BOLD_mb3p2_sequence.pdf)

The pilot comparison between `MB3p2` and `MB4p1` (phantom tSNR, slice covariance, spatial distortions, and task-battery fSNR) that motivated selecting `MB3p2` for 7T is documented here: [DBP_MRI_7T_SequenceComparison.pptx](assets/slides/DBP_MRI_7T_SequenceComparison.pptx)


## Anatomical sequences 


### 3T sequences 

### 7T sequences 


## Diffusion sequences 


### 3T sequences 

### 7T sequences 

