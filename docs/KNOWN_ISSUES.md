# Known issues and planned improvements

Found by reading the exported code (`docs/source/App1_v0.m`). None of these
are fixed in the `.mlapp` yet: each fix needs to be made in App Designer and
tested in MATLAB. Function names are given so you can find the code.

## Bugs

1. **Only works on Windows.** `browse` builds file paths with a hard-coded
   backslash (`[selpath,'\',name]`). On macOS and Linux the paths are wrong and
   loading fails. Fix: use `fullfile(selpath, name)` in both places in `browse`.

2. **Hidden files break group detection.** `browse` assumes that the first two
   entries returned by `dir` are `.` and `..` and treats everything else as a
   group or subject. A `.DS_Store`, `Thumbs.db` or `desktop.ini` file makes the
   app report "Groups not consistent". Fix: keep only folders for groups and
   only `*.mat` files for subjects, for example:

   ```matlab
   d = dir(selpath);
   groups = d([d.isdir] & ~startsWith({d.name}, '.'));
   subjects = dir(fullfile(selpath, groups(k).name, '*.mat'));
   ```

3. **`clear(app)` does not clear anything.** The method calls
   `clear app.matpath app.mats_p ...`. The `clear` command only removes
   workspace variables, so the app's properties keep their old values. Fix:
   reset each property explicitly (for example `app.mats_p = [];`).

## Limitations

4. **All groups must have the same number of subjects.** Subjects are stored
   in a 2-D struct array (`grppath_j`, `app.matpath`), so groups of different
   sizes are rejected. Storing one cell array per group would remove this
   limit; the Games-Howell and Kruskal-Wallis tests already support unequal
   group sizes.

5. **Excel export depends on Windows and Excel.** `xlswrite` is no longer
   recommended by MathWorks and writes only CSV files without Excel. Fix:
   use `writecell` / `writematrix` (R2019a or later), or `writetable`.

## Code quality

6. **Methods that shadow MATLAB built-ins.** The callbacks `load` and `clear`
   share their names with built-in functions, which makes the code hard to
   follow (inside `load`, `load(app.matpath(...).name)` calls the built-in).
   Renaming them to `loadButtonPushed` and `clearButtonPushed` would help.

7. **Generic component names.** Names such as `Button14_2`, `DropDown9_2` and
   `NumericEditField12` make the code hard to read. Renaming them in App
   Designer's Component Browser (for example `BrowseButton`,
   `CutOnFreqField`) updates the code automatically.

8. **Third-party functions inside the app class.** `swtest`, `levenetest`,
   `games_howell` and `cdfTukey` are copied into the class as methods. Moving
   them to separate files (for example `app/stats/`) with their original
   headers would make them testable and keep licenses clear.

9. **Spelling in the user interface**: "Statics" (Statistics), "Resutls"
   (Results), "Treshold" (Threshold), "Comparasions" (Comparisons).

## Repository

10. **Version in the file name.** `App1_v0.mlapp` carries a version number.
    Use Git tags and GitHub Releases for versions instead. Renaming the app
    file also renames its class, so do it in App Designer (Save As) and update
    `run_EEG_S_Proc.m`.
