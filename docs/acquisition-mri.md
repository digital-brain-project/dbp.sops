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

---

For 3T scanning at USC (Siemens MAGNETOM Prisma 3.0T E11), we are currently using a sequence with the following parameters:

* 2.0 mm isotropic resolution
* 64 slices (128 mm slice stack)
* Multi-band factor of 4
* iPAT (GRAPPA): None (Phase Partial Fourier: 7/8)
* TR: 1250 ms
* TE: 30.0 ms
* Flip angle: 64 deg
* Phase encoding: A-P
* Bandwidth: 2004 Hz/Px
* MB RF phase scramble: On

The USC team is using spin-echo AP/PA field maps ("topup") based on the HCP Lifespan CMRR sequences [link](https://www.humanconnectome.org/study/hcp-lifespan-development/project-protocol/imaging-protocols-hcp-development) (using "Invert RO/PE polarity: On" for the PA sequence) at the beginning of each scanning session. An example program cared with the sequences named according to the ReproIn convention [link]() can be found here: [3T_USC_ReproIn.jpg](assets/images/3T_USC_ReproIn.jpg). All technical details can be found in the accompanying PDF (see, e.g., `func_task-game_run-1`): [3T_USC_sequence.pdf](assets/pdfs/3T_USC_sequences.pdf).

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

For 3T scanning at USC (Siemens MAGNETOM Prisma 3.0T E11), we are currently using the following T1w and T2w sequences specified by the HCP Lifespan CMRR protocol [link](https://www.humanconnectome.org/study/hcp-lifespan-development/project-protocol/imaging-protocols-hcp-development) with following parameters:

### T1 sequence
* 0.8 mm isotropic resolution
* iPAT (GRAPPA): 2
* TR: 2500 ms
* TE: 2.22 ms

### T2 sequence
* 0.8 mm isotropic resolution
* iPAT (GRAPPA): 2
* TR: 3200 ms
* TE: 563 ms

All technical details can be found in the accompanying PDF (see, `anat-T1w` and `anat-T2w`): [3T_USC_sequence.pdf](assets/pdfs/3T_USC_sequences.pdf).

### 3T sequences 

### 7T sequences 


## Diffusion sequences 


### 3T sequences 

### 7T sequences 

