# EEG-S-Proc

EEG-S-Proc is an open-source MATLAB App Designer application for comparing
**EEG phase synchronization between groups of subjects**. It was developed for
the master's thesis *Alzheimer ve Vasküler Demans Hastalarının EEG Kayıtlarının Senkronizasyon Analiziyle İncelenmesi*
(*Investigation of Alzheimer and Vascular Dementia Patient's EEG Records Using by Synchronization Analysis*), Mersin University, 2020. See [Citation](#citation).

With EEG-S-Proc you can:

- **Load** EEG records for several groups and trim them to a time window
- **Filter** them with a Butterworth band-pass filter and stationary wavelet
  transform (SWT) denoising (soft or hard thresholding, removable detail levels)
- **Analyze synchronization**: phase synchronization between channels and
  between scalp regions, shown on a scalp map, plus global synchronization graphs
- **Compare groups statistically**: normality tests (Lilliefors,
  Shapiro-Wilk / Shapiro-Francia), Levene's test, one-way ANOVA with Tukey or
  Games-Howell post-hoc tests, Kruskal-Wallis with Dunn-Bonferroni, and the
  Wilcoxon rank-sum test
- **Export** filtered records and results

## Requirements

- MATLAB R2016b or later (the app was built with R2016b)
- Signal Processing Toolbox (`butter`, `freqz`, `hilbert`)
- Wavelet Toolbox (`swt`, `iswt`, `wthresh`)
- Statistics and Machine Learning Toolbox (`anova1`, `multcompare`,
  `kruskalwallis`, `ranksum`, …)
- Excel export uses `xlswrite`, which writes real `.xls` files only on Windows
  with Microsoft Excel installed

## Getting started

```matlab
% from the repository folder
run_EEG_S_Proc
```

The launcher adds `app/` to the MATLAB path and starts the app. You can also
open `app/App1_v0.mlapp` in App Designer and run it from there.

The button icons must stay in the same folder as `App1_v0.mlapp`: the app
loads them by file name and stops with an error if one is missing.

To try it, create the sample data first (see [Sample data](#sample-data)),
then click **Browse**, select `data/sample` and click **Load**.

## Input data format

Choose one root folder that holds **one subfolder per group**. Each group
folder holds **one `.mat` file per subject**:

```
my_study/
├── GroupA/
│   ├── subject_01.mat
│   └── subject_02.mat
└── GroupB/
    ├── subject_01.mat
    └── subject_02.mat
```

Rules the app checks when loading:

- every group has the **same number of subjects**
- every record has the **same channels** and the **same sampling rate**
- the root and group folders contain only these folders and files (see
  [Known issues](docs/KNOWN_ISSUES.md) about hidden files)

Each `.mat` file contains a struct named `nkdata`:

| Field | Description |
|---|---|
| `eeg` | channels × samples matrix |
| `sampHz` | sampling rate in Hz |
| `nchannels` | number of channels |
| `ch_names` | channel names, one row per channel (char matrix) |
| `multiplier`, `binsuV`, `num_dpoints`, `ms_per_sample`, `bsweep`, `start_time` | recording metadata |

## Sample data

The repository contains no EEG recordings. To try the app, use the open
dataset **OpenNeuro ds004504**: resting-state, eyes-closed EEG of 36
Alzheimer's disease patients, 23 frontotemporal dementia patients and 29
healthy controls (19 electrodes, 500 Hz), released under the
[CC0](https://creativecommons.org/publicdomain/zero/1.0/) license.

1. Download the dataset from <https://openneuro.org/datasets/ds004504>
   (the web page's download button, or the OpenNeuro command-line tool).
2. In MATLAB, from the repository folder, run:

   ```matlab
   addpath tools
   make_sample_from_ds004504('path/to/ds004504')   % 3 subjects per group, first 300 s
   ```

   This writes `data/sample/AD/AD_01.mat …` (Alzheimer's disease) and
   `data/sample/C/C_01.mat …` (healthy controls) in the app's `nkdata` format.
   It converts the recordings to the 16-channel longitudinal bipolar montage
   (Fp1-F7 … T6-O2) the app's region analysis expects, plus Cz-Pz as
   channel 17. Optional arguments set the output folder, the number of
   subjects per group and the length kept.

If you publish results based on these data, cite the dataset:

> Miltiadous, A. et al. (2023). A Dataset of Scalp EEG Recordings of
> Alzheimer's Disease, Frontotemporal Dementia and Healthy Subjects from
> Routine EEG. *Data*, 8(6), 95. https://doi.org/10.3390/data8060095
> Dataset: https://doi.org/10.18112/openneuro.ds004504.v1.0.2

The generated files are ignored by Git (see `.gitignore`), so recordings are
never committed by accident.

## Repository layout

```
├── run_EEG_S_Proc.m          launcher
├── app/
│   ├── App1_v0.mlapp         the App Designer app (source of truth)
│   └── *.png                 the 13 button icons the app loads
├── data/                     sample data you generate (not committed)
├── docs/
│   ├── KNOWN_ISSUES.md       known limitations and planned fixes
│   └── source/App1_v0.m      read-only export of the app's code
└── tools/
    ├── make_sample_from_ds004504.m   builds sample data from OpenNeuro ds004504
    └── export_mlapp_source.py
```

`.mlapp` files are binary, so GitHub cannot show or diff them. After you
change the app in App Designer, refresh the readable copy:

```bash
python3 tools/export_mlapp_source.py app/App1_v0.mlapp docs/source/App1_v0.m
```

## Citation

If you use EEG-S-Proc in your research, please cite the thesis it was
developed for:

> Yalçınöz, H. B. (2020). *Alzheimer ve Vasküler Demans Hastalarının EEG Kayıtlarının Senkronizasyon Analiziyle İncelenmesi*
> [Investigation of Alzheimer and Vascular Dementia Patient's EEG Records Using by Synchronization Analysis] (YÖK Thesis No. 648672) [Master's thesis, Mersin Üniversitesi,
> Fen Bilimleri Enstitüsü, Elektrik-Elektronik Mühendisliği Ana Bilim Dalı].
> Supervisor: Dr. Öğr. Üyesi Evren Değirmenci.
> [Full text (YÖK Ulusal Tez Merkezi)](https://tez.yok.gov.tr/UlusalTezMerkezi/TezGoster?key=fl0Kw4p1rmMDotyKRdYv1HLMtwGBiHOfyoCv99ep4vOyI42G-qCh_ppSlzKk4Hfw)

BibTeX:

```bibtex
@mastersthesis{yalcinoz2020eegsproc,
  author  = {Yal{\c{c}}{\i}n{\"o}z, Hakan Bar{\i}{\c{s}}},
  title   = {Alzheimer ve Vask{\"u}ler Demans Hastalar{\i}n{\i}n {EEG} Kay{\i}tlar{\i}n{\i}n
             Senkronizasyon Analiziyle {\.I}ncelenmesi},
  school  = {Mersin {\"U}niversitesi, Fen Bilimleri Enstit{\"u}s{\"u},
             Elektrik-Elektronik M{\"u}hendisli{\u{g}}i Ana Bilim Dal{\i}},
  address = {Mersin, Turkey},
  year    = {2020},
  type    = {Master's thesis},
  number  = {648672},
  url     = {https://tez.yok.gov.tr/UlusalTezMerkezi/TezGoster?key=fl0Kw4p1rmMDotyKRdYv1HLMtwGBiHOfyoCv99ep4vOyI42G-qCh_ppSlzKk4Hfw},
  note    = {Y{\"O}K Ulusal Tez Merkezi thesis no. 648672. Supervisor: Evren De{\u{g}}irmenci.
             Software: https://github.com/hakbaryal/EEG-S-Proc}
}
```

The same information is in [`CITATION.cff`](CITATION.cff), so GitHub shows a
**Cite this repository** button on the repository page.

## Third-party code

EEG-S-Proc includes statistics functions written by other authors and
published on MATLAB Central File Exchange. See
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## License

[MIT](LICENSE), except for the third-party code listed above, which stays
under its authors' terms.
