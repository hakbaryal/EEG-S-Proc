function run_EEG_S_Proc()
%RUN_EEG_S_PROC Start the EEG-S-Proc app.
%   Adds the app folder to the MATLAB path, then launches the App Designer
%   app. Run it from anywhere:
%
%       >> run_EEG_S_Proc
%
%   The app's buttons load their icons by file name only, so the icons sit
%   next to App1_v0.mlapp in the app folder. Keep them there: the app stops
%   with an error if an icon file cannot be found.

    root = fileparts(mfilename('fullpath'));
    addpath(fullfile(root, 'app'));

    App1_v0;
end
