function str = shout(text)
% shout - Return text in upper case with an exclamation mark
    arguments
        text (1,1) string
    end
    str = upper(text) + "!";
end
