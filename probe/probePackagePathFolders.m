function probePackagePathFolders(caseName)
% probePackagePathFolders - Probe which package folders PackageTask puts on the path
%
%   probePackagePathFolders(caseName) creates a matlab.toml project with one
%   namespace function and one example script, builds its package with
%   matlab.buildtool.tasks.PackageTask and prints the "folders" entry of
%   resources/mpackage.json. It then installs the package and prints the path
%   folders it added and whether the function and the script are found.
%
%   Cases:
%     no-folders-key           matlab.toml has no [package.folders] table
%     folders-path-root        path = ["build/package"], the package root
%     folders-path-empty       path = []
%     no-getting-started-file  no [package.folders], no getting-started-file
%     examples-in-docs         no [package.folders], script in docs/examples
    arguments
        caseName (1,1) string
    end

    exampleFolder = "examples";
    foldersTable = string.empty;
    hasGettingStartedFile = true;
    switch caseName
        case "no-folders-key"
            % The defaults above describe this case.
        case "folders-path-root"
            foldersTable = ["[package.folders]"; "path = [""build/package""]"];
        case "folders-path-empty"
            foldersTable = ["[package.folders]"; "path = []"];
        case "no-getting-started-file"
            hasGettingStartedFile = false;
        case "examples-in-docs"
            exampleFolder = "docs/examples";
        otherwise
            error("Probe:UnknownCase", "Unknown case: %s", caseName)
    end

    fprintf("MATLAB %s, case %s\n", version, caseName)
    projectFolder = createProject(exampleFolder, foldersTable, hasGettingStartedFile);
    originalFolder = cd(projectFolder);
    restoreFolder = onCleanup(@() cd(originalFolder));

    fprintf("\n== matlab.toml\n%s\n", fileread("matlab.toml"))
    buildtool("package")

    packageFile = fullfile(projectFolder, "release", "probe.mltbx");
    contentFolder = fullfile(tempdir, "probe-package-contents");
    packageContents = sort(erase(string(unzip(packageFile, contentFolder)), contentFolder + filesep));
    fprintf("\n== files in the package\n%s\n", strjoin(packageContents, newline))
    definition = jsondecode(fileread(fullfile(contentFolder, "fsroot", "resources", "mpackage.json")));
    fprintf("\n== mpackage.json folders\n%s\n", jsonencode(definition.folders))
    fprintf("\n== configuration.xml\n%s\n", fileread(fullfile(contentFolder, "metadata", "configuration.xml")))

    % Leave the project folder, so that only the installed copy can be found.
    closeCurrentProject()
    cd(originalFolder)
    pathBefore = split(string(path), pathsep);
    matlab.addons.install(packageFile);
    addedFolders = setdiff(split(string(path), pathsep), pathBefore);
    fprintf("\n== after installation\n")
    fprintf("added to the path: %s\n", addedFolders)
    fprintf("which probefolders.hello: %s\n", which("probefolders.hello"))
    fprintf("which getting_started:    %s\n", which("getting_started"))
end

function projectFolder = createProject(exampleFolder, foldersTable, hasGettingStartedFile)
% createProject - Write a project whose package root is build/package

    projectFolder = fullfile(tempdir, "probe-package-project");
    packageRoot = fullfile(projectFolder, "build", "package");
    mkdir(fullfile(packageRoot, "+probefolders"))
    mkdir(fullfile(packageRoot, exampleFolder))
    writelines(["function out = hello()"; "    out = ""hello"";"; "end"], ...
        fullfile(packageRoot, "+probefolders", "hello.m"))
    writelines(["%[text] # Getting started"; "probefolders.hello()"; ""; ...
        "%[appendix]{""version"":""1.0""}"; "%---"], ...
        fullfile(packageRoot, exampleFolder, "getting_started.m"))
    writelines("# Probe", fullfile(packageRoot, "README.md"))

    definition = [ ...
        "name = ""probe"""
        ""
        "[[package]]"
        "name = ""probefolders"""
        "display-name = ""Probe folders"""
        "summary = ""Probe of the package path folders"""
        "provider = {name = ""Probe"", organization = ""Probe""}"
        "version = ""0.1.0"""
        "id = ""5d0f3a52-93f4-4c39-8a52-6f0c7f1b2d10"""
        "package-root = ""build/package"""
        "output-file-name = ""probe.mltbx"""
        "output-folder = ""release"""
        ];
    if hasGettingStartedFile
        definition(end+1) = "getting-started-file = ""build/package/" + exampleFolder + "/getting_started.m""";
    end
    writelines([definition; ""; foldersTable(:)], fullfile(projectFolder, "matlab.toml"))

    writelines(["function plan = buildfile"; "    plan = buildplan();"; ...
        "    plan(""package"") = matlab.buildtool.tasks.PackageTask();"; "end"], ...
        fullfile(projectFolder, "buildfile.m"))
end

function closeCurrentProject()
% closeCurrentProject - Close the project that buildtool opened, if any

    openProjects = matlab.project.rootProject;
    if ~isempty(openProjects)
        close(openProjects)
    end
end
