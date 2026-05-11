macro "Batch LoG3D and Restore" {
    
    // Ask the user for the Sigma values using a Dialog box
    Dialog.create("LoG 3D Parameters");
    Dialog.addMessage("Enter your desired sigma values:");
    Dialog.addNumber("Sigma X:", 0.6);
    Dialog.addNumber("Sigma Y:", 0.6);
    Dialog.addNumber("Sigma Z:", 0.6);
    Dialog.show(); // This line actually displays the box and pauses the macro
    
    // Retrieve the numbers the user typed in
    sigX = Dialog.getNumber();
    sigY = Dialog.getNumber();
    sigZ = Dialog.getNumber();
    
    // Prompt user to select Input and Output folders
    inputDir = getDirectory("Choose the Input Directory containing your 32-bit images");
    outputDir = getDirectory("Choose the Output Directory for the 16-bit results");
    
    // Failsafe in case you cancel the folder selection
    if (inputDir == "" || outputDir == "") {
        exit("Directory selection canceled.");
    }

    // Fetch the list of files in the selected input directory
    // list = getFileList(inputDir);

    // Turn off automatic scaling for the 16-bit conversion
    setOption("ScaleConversions", false);

    // Turn on Batch Mode to hide images and speed up processing
    setBatchMode(true);
    
    // Start the recursive folder search
    processFolder(inputDir);
    
    // Turn Batch Mode off so Fiji behaves normally again
    setBatchMode(false);
    
    // Re-enable scaling conversions for your regular Fiji usage
    setOption("ScaleConversions", true);

    // Show a popup when the whole process is done
    showMessage("Batch Processing Complete!");
    
    // --- FUNCTIONS ---

    // Check for TIFs/TIFFs inside folders recursively
    function processFolder(dir) {
    	list = getFileList(dir);
    	for (i = 0; i < list.length; i++) {
    		if (File.isDirectory(dir + list[i])) {
    			// If it is a subfolder, dig into it
    			processFolder(dir + list[i]);
    		} else if (endsWith(toLowerCase(list[i]), ".tif") || endsWith(toLowerCase(list[i]), ".tiff")) {
				// If it is a TIF file, process it
				processImage(dir, list[i]);
    		}
    	}
    }
    
    // Process LoG and restore the image
    function processImage(dir, file) {
    	
        // Open the image
        open(dir + file);
        if (nImages == 0) {
        	exit("Couldn't open an image.");
        }
        
        // Grab the original file name
        origTitle = getTitle();
        
        // Run the LoG 3D plugin
        run("LoG 3D", "sigmax=" + sigX + " sigmay=" + sigY + " sigmaz=" + sigZ + " displaykernel=0 volume=1");
        
        expectedWindowName = "LoG of " + origTitle;
        timeWaited = 0;
        
        // While the new window does NOT exist, wait 1 second and check again
        while (!isOpen(expectedWindowName)) {
        	wait(1000); // Time in ms
        	timeWaited++;
        	
        	// Failsafe: If it waits more than 600 seconds, stop the macro
        	if (timeWaited > 600) {
        		exit("LoG 3D timed out on image: " + origTitle + ". Macro stopped.");
        	}
        }
        
        // Target the newly created LoG image
        selectWindow(expectedWindowName);
        close(origTitle);
        
        //Call existing LoG Restorer macro
        path = getDirectory("macros") + "LoG_Restorer.ijm";
        
        if (File.exists(path)) {
        	runMacro(path);
        } else { // If macro not found, run the logic here
        	
        	// Flip signal to positive values
        	run("Multiply...", "value=-1 stack");
        	
        	// Set all negative (background hopefully) pixels to 0
        	run("Min...", "value=0 stack");
        	
        	// Call your existing 32-to-16 bit converter macro
        	path = getDirectory("macros") + "32to16bitExactIntConverter.ijm";
        	
        	if (File.exists(path)) {
        		runMacro(path);
        	} else { // If macro not found, run the logic here
        		
        		// Mathematically round to the nearest integer
        		run("Macro...", "code=v=round(v) stack");
        		run("16-bit");
        		resetMinAndMax();
        	}
        }
        
        // Save the processed image with new name
        cleanName = replace(origTitle, ".tif", "");
        cleanName = replace(cleanName, ".tiff", "");
        cleanName = replace(cleanName, ".TIF", "");
        cleanName = replace(cleanName, ".TIFF", "");
        cleanName = replace(cleanName, "LoG of ", "");
        newName = cleanName + "_LoGRestored.tif";
        saveAs("Tiff", outputDir + newName);

        // Close all open images to keep Fiji's memory clean for the next image in the loop
        run("Close All");    
        
        // Force Java to dump RAM before opening a new image
        call("java.lang.System.gc");
    }
}