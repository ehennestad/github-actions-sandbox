function probeUserpathWarning()
% probeUserpathWarning - Report the personal-folder warning from userpath and savepath
%
%   Prints a marker first, so that any warning above it in the log was
%   raised during MATLAB startup. Then calls userpath and savepath, the two
%   calls that raise the warning in openMINDS_MATLAB CI, and reports the
%   last warning identifier after each.

    fprintf("=== probe start (anything above came from MATLAB startup) ===\n")

    [startupMessage, startupId] = lastwarn();
    fprintf("lastwarn at probe start: id=""%s"" message=""%s""\n", startupId, startupMessage)

    homeFolder = string(getenv("HOME"));
    fprintf("HOME=%s\n", homeFolder)
    fprintf("isfolder(HOME/Documents)=%d\n", isfolder(fullfile(homeFolder, "Documents")))
    fprintf("isfolder(HOME/Documents/MATLAB)=%d\n", isfolder(fullfile(homeFolder, "Documents", "MATLAB")))

    fprintf("--- userpath() ---\n")
    lastwarn("")
    currentUserpath = userpath();
    [~, userpathWarningId] = lastwarn();
    fprintf("userpath=""%s"" isfolder=%d lastwarn id=""%s""\n", ...
        currentUserpath, isfolder(currentUserpath), userpathWarningId)

    fprintf("--- savepath() ---\n")
    lastwarn("")
    savepathStatus = savepath();
    [~, savepathWarningId] = lastwarn();
    fprintf("savepath status=%d lastwarn id=""%s""\n", savepathStatus, savepathWarningId)

    fprintf("=== probe end ===\n")
end
