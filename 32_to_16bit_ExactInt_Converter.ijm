macro "32-bit to 16-bit Exact Integer Converter" {
    // Ensure an image is open
    if (nImages == 0) {
        exit("Please open an image first.");
    }

    // Mathematically round to the nearest integer
    // To just drop the decimals, use `round(v)`
    run("Macro...", "code=v=round(v) stack");

    // Turn off Fiji's automatic scaling
    setOption("ScaleConversions", false);

    // Convert the stack to 16-bit
    run("16-bit");

    // Turn scaling back on
    setOption("ScaleConversions", true);
    
    // Reset display range
    resetMinAndMax();
}