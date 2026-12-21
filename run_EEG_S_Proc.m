function run_EEG_S_Proc()
%RUN_EEG_S_PROC Start the EEG-S-Proc app.
%   Adds the app folder and its icons to the MATLAB path, then launches
%   the App Designer app. Run it from anywhere:
%
%       >> run_EEG_S_Proc
%
%   The app's buttons reference their icons by file name only, so the
%   app/icons folder must be on the path. This launcher takes care of that.

    root = fileparts(mfilename('fullpath'));
    addpath(fullfile(root, 'app'));
    addpath(fullfile(root, 'app', 'icons'));

    App1_v0;
end
