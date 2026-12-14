function reportStartupPath()
% reportStartupPath - Print where MATLAB read its search path from, and
% which folders that file names that do not exist on this runner.

    fprintf("matlabroot: %s\n", matlabroot)
    fprintf("userpath: ""%s""\n", userpath)

    pathdefFiles = string(which("pathdef", "-all"));
    fprintf("which pathdef -all:\n")
    fprintf("    %s\n", pathdefFiles)

    % pathdef() returns the path stored in the file. MATLAB drops entries
    % that do not exist when it applies the path at startup, so path()
    % does not show them; the stored path does.
    storedEntries = string(strsplit(pathdef(), pathsep));
    storedEntries(storedEntries == "") = [];
    isMissing = ~arrayfun(@isfolder, storedEntries);
    fprintf("stored path entries: %d, of which nonexistent: %d\n", ...
        numel(storedEntries), nnz(isMissing))
    fprintf("    missing: %s\n", storedEntries(isMissing))
end
