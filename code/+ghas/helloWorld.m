function str = helloWorld(name)
    arguments
        name (1,1) string = "world"
    end
    str = "hello " + name;
    disp(str)
end
