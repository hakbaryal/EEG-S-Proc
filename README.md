# EEG-S-Proc

EEG-S-Proc is an open-source MATLAB App Designer application for comparing
**EEG phase synchronization between groups of subjects**. It was developed as
part of a master's thesis.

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

To try it with the bundled sample data, click **Browse**, select
`data/sample`, then click **Load**.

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

### Sample data

`data/sample` holds two anonymized example records, one per group:

| Folder | Group | Record |
|---|---|---|
| `AD/AD_01.mat` | Alzheimer's dementia | 17 channels, 500 Hz, about 10.5 minutes |
| `C/C_01.mat` | Healthy control | 17 channels, 500 Hz, about 11 minutes |

Both use a 16-channel longitudinal bipolar montage (Fp1-F7 … T6-O2) plus one
extra channel (`X1`). The records contain no names, IDs, birth dates or
recording dates. They are meant only for trying the app; one subject per group
is too few for meaningful statistics.

## Repository layout

```
├── run_EEG_S_Proc.m          launcher
├── app/
│   ├── App1_v0.mlapp         the App Designer app (source of truth)
│   └── *.png                 the 13 button icons the app loads
├── data/sample/              example records, one subfolder per group
├── docs/
│   ├── KNOWN_ISSUES.md       known limitations and planned fixes
│   └── source/App1_v0.m      read-only export of the app's code
└── tools/
    └── export_mlapp_source.py
```

`.mlapp` files are binary, so GitHub cannot show or diff them. After you
change the app in App Designer, refresh the readable copy:

```bash
python3 tools/export_mlapp_source.py app/App1_v0.mlapp docs/source/App1_v0.m
```

## Third-party code

EEG-S-Proc includes statistics functions written by other authors and
published on MATLAB Central File Exchange. See
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## License

[MIT](LICENSE), except for the third-party code listed above, which stays
under its authors' terms.
