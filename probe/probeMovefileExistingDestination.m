function probeMovefileExistingDestination()
%probeMovefileExistingDestination Report how movefile treats an existing destination

    fprintf("computer=%s version=%s\n", computer, version);

    root = tempname();
    mkdir(root);
    folderCleanup = onCleanup(@() rmdir(root, "s")); %#ok<NASGU>
    source = fullfile(root, "a.tempsave.mat");
    destination = fullfile(root, "a.backup.mat");

    writeValue(destination, 1);
    writeValue(source, 2);
    moveAndReport("existing writable, no f", source, destination)

    writeValue(source, 3);
    moveAndReport("existing writable, f", source, destination, "f")

    writeValue(source, 4);
    fileattrib(destination, "-w");
    moveAndReport("existing read-only, no f", source, destination)

    writeValue(source, 5);
    fileattrib(destination, "-w");
    moveAndReport("existing read-only, f", source, destination, "f")
    fileattrib(destination, "+w");

    if isfile(source)
        delete(source)
    end
    moveAndReport("missing source, f", source, destination, "f")
    try
        movefile(source, destination, "f")
        disp("missing source, no outputs: no error")
    catch ME
        fprintf("missing source, no outputs: threw %s\n", ME.identifier);
    end

    writeValue(source, 6);
    fileId = fopen(destination, "r");
    moveAndReport("destination open for reading, f", source, destination, "f")
    fclose(fileId);

    readOnlyTarget = fullfile(root, "target.mat");
    writeValue(readOnlyTarget, 7);
    fileattrib(readOnlyTarget, "-w");
    writeValue(source, 8);
    [status, message, messageId] = copyfile(source, readOnlyTarget);
    fprintf("copyfile over read-only, no f: status=%d message=""%s"" id=""%s""\n", status, message, messageId);
    fileattrib(readOnlyTarget, "+w");
end

function writeValue(filePath, value)
    save(filePath, "value")
end

function moveAndReport(label, source, destination, varargin)
    [status, message, messageId] = movefile(source, destination, varargin{:});
    S = load(destination, "value");
    [~, attributes] = fileattrib(destination);
    fprintf("%-34s status=%d destinationValue=%d sourceExists=%d userWrite=%d message=""%s"" id=""%s""\n", ...
        label, status, S.value, isfile(source), attributes.UserWrite, message, messageId);
end
