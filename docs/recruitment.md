# Recruitment and Screening { #recruitment }

## Overview

This page documents the shared eligibility criteria, demographic intake, video game familiarity assessment, and modality-specific safety and compatibility checks.

!!! note "Site-specific adaptations"

    Individual acquisition sites adapt site-dependent items (e.g. the required study language, ethics-approved recruitment materials, and local MRI/MEG safety forms) according to institutional guidelines.

## Eligibility criteria

### Inclusion criteria

All of the following criteria must be answered **Yes**:

- Adult aged 18 to 60 years
- Information and informed consent form presented and signed
- Normal or corrected-to-normal vision
- Fluent in the study/site language (native or non-native; e.g., French-speaking at French sites)
- No history of neurological or psychiatric disorders
- No hearing, language, or learning disorders
- No history of medication or drug abuse
- Prior experience with video games (familiar but non-expert, see below)

### Exclusion criteria

All of the following criteria must be answered **No**:

- Severe motor impairment likely to interfere with behavioral responses (such as pressing a button)
- Severe sensory or cognitive impairment preventing understanding of the experimental instructions
- MRI contraindication such as claustrophobia, cardiac pacemaker, or unknown metallic objects in the body (see separate local MRI safety screening form)
- Tattoo or permanent metallic implant (such as dental braces or retainers) above the chest
- Current pregnancy, confirmed or suspected

## Demographic information

The following demographic details are collected:

- **Age**
- **Biological sex** (assigned at birth)
- **Gender** (self-reported)
- **Dominant hand** (handedness)
- **Highest level of education**
- **Languages spoken**, self-rated proficiency (1–10 scale), and age of acquisition for each language

## Video game familiarity assessment

### Peak weekly hours by genre

For each genre below, record the number of hours per week the participant played during the period when they played that genre the most:

- Adventure / action-RPG
- Sports / driving
- Real-time strategy (RTS) / MOBA
- Turn-based strategy / simulation / puzzle
- Music / rhythm
- Other game genres

### Experience with specific games

Ask: *"Have you ever played this game (or similar games) before? If yes, how many hours per week did you play it during the period when you played it the most?"*

- Doom
- LiquidSort
- BubblePop
- Sliding block puzzle *(e.g., Rush Hour)*
- Minecraft
- Baba Is You *(cf. Baba Is Auto)*
- Procedurally generated roguelikes
- Racing kart games
- Tank shooter

### Lifetime controller experience

- Estimated total hours using a **physical game controller / gamepad** over the participant's lifetime
- Estimated total hours using a **virtual controller on a smartphone** over the participant's lifetime

### Online screening questionnaire (Qualtrics)
Video game familiarity assessment is available as a ready-to-use Qualtrics survey.

- **Preview the questionnaire (PDF)**: [dbp-screening-survey.pdf](assets/pdfs/dbp-screening-survey.pdf)
- **Live survey (reference version)**: https://fpse.qualtrics.com/jfe/form/SV_b8aPATNcVDmwQgS
- **Copy for your own Qualtrics account**: [dbp-screening-survey.qsf](assets/qualtrics/dbp-screening-survey.qsf)
  
      In Qualtrics, choose Create project → Survey → From a file and upload the .qsf.
      Responses are then stored in your own institution's account.
    
#### Identifying participants with tokens
To avoid asking for names or emails inside the survey, each participant receives a personalised link containing a pseudonymous token. <br>Tokens have the form SITE-XXXXXXXX (e.g.: https://<your-survey-link>?token=GVA-7KQ2M9TX). <br>The site prefix guarantees that two sites can never generate the same token, even when they run the script independently.

    1. Set up the survey (once). In Qualtrics, open Survey flow, add an Embedded data element at the very top, 
    and create a field named token (exactly that, lowercase). Qualtrics will then record the token from the link with every response.
    
    2. List your participants. Create a file emails.csv with one column named email.
    
    3. Generate the links. Download make_survey_links.R, set site_code and base_url at the top of the script, 
    and run it from the folder containing emails.csv. It writes id_table.csv (email, token, link). 
    
    4. Send each participant their own link.
    
    5. Adding participants later: add them to emails.csv and run the script again. 
    Existing participants keep their token; only new people get a new one.

## Modality-specific screening

### MRI check

- **Claustrophobia:** *"Are you claustrophobic?"*
- Complete the local facility's full MRI safety screening questionnaire prior to scanning.

### MEG compatibility

Ask the participant to specify whether they have any of the following devices—and if **yes**, record the **location**, **type**, and **whether it can be removed**:

- Aneurysm clip
- Cardiac pacemaker
- Implantable cardioverter-defibrillator (ICD)
- Electronic implant or device
- Magnetically activated implant or device
- Neurostimulation system
- Spinal cord stimulator
- Cochlear implant or implanted hearing aid
- Removable hearing aid
- Insulin pump
- Implanted medication-delivery device
- Transdermal medication patch
- Artificial limb or prosthesis of any kind
- Intrauterine device (IUD)
- Metallic fragment or foreign body
- Tattoos, piercings, or permanent makeup
- Other implants

### Eye-tracking check

- **Corrective lenses:** *"Do you wear glasses? If yes, are you able to wear contact lenses?"*

## Recruitment and scheduling procedures

*TBD — add site recruitment channels, participant contact/consent workflow, and session scheduling notes as needed.*

