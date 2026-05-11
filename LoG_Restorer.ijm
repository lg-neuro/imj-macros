// Macro to invert signal, clamp negatives, and convert to 16-bit
macro "LoG Restorer" {
    
    // Ensure an image is open
    if (nImages == 0) {
        exit("Please open an image first.");
    }

    // Multiply pixels by -1
    // This flips the sign of all pixels (positive becomes negative)
    run("Multiply...", "value=-1 stack");

    // Set all pixels that have negative values to 0
    // In ImageJ logic, "Min" sets the floor; any value below 0 becomes 0
    run("Min...", "value=0 stack");

    // Call your existing 32-to-16 bit converter macro
    path = getDirectory("macros") + "32to16bitExactIntConverter.ijm";
    
    if (File.exists(path)) {
        runMacro(path);
    } else {
        // If the file isn't found, we run the logic directly here:
        run("Macro...", "code=v=round(v) stack");
        setOption("ScaleConversions", false);
        run("16-bit");
        setOption("ScaleConversions", true);
        resetMinAndMax();
    }
}