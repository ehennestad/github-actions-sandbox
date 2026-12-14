function addFolderAndSavePath(folderPath)
% addFolderAndSavePath - Put a job-local folder on the path and save the
% path, as installMatBox (matbox-actions) and setup.m (openMINDS) do.

    mkdir(fullfile(folderPath, "sub"))
    addpath(genpath(folderPath))

    status = savepath();
    fprintf("savepath status: %d\n", status)
    fprintf("which pathdef after savepath: %s\n", which("pathdef"))
end
