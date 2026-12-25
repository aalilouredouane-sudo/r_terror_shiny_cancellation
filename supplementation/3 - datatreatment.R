#__________________________________Data Treatment Filters__________________________________


canrun <- list(scenario = TRUE);

#Copy the Inputs in a sub-folder (called Inputs) of the ouput folder

# For AoC : Change in folder
try(file.copy(paste(I.Main$Folder,dir(I.Main$Folder,pattern = ".csv"),sep="/"),global_output,paste0("/Inputs/Supp/Supp_", id_run), overwrite = TRUE), TRUE);


# Get the list of the files in I.Main$Folder
list.files_data <- list.files(I.Main$Folder)

#create the list that wil contain multiline parameters for each runID
param_supplement=list()

#First case, if there is no file with I.Main$Folder of if this one does not exist, we cannot continue
if(length(list.files_data) == 0L)
{
  print(paste("Fatal Error: the indicated file path (for the data) does not exist or is empty: ", I.Main$Folder, sep = ""))
  canrun$scenario =FALSE;
}

#We save the 3 formats of data we are looking for in order to apply methodologies
list.files_scenario <- c("Multiline_severity_correlation_matrix.csv","Multiline_miss_factors.csv","Multiline_loss_scenarios.csv","Multiline_loss_custom.csv")

#Start Import and Checks for Scenario Method:
{
  if( all(list.files_scenario[1:2] %in% list.files_data) & sum(list.files_scenario[3:4] %in% list.files_data)>0   ) #Should contain the two first inputs and at least one of the Multiline_loss[xx] files
  {
    
    # Importing the 2 first inputs csv files
    I.Main$MLScenarios$Miss_factors <- try(read.table(paste(I.Main$Folder, "/", "Multiline_miss_factors.csv", sep=""), header = TRUE, sep = GP$input$sep, dec = GP$input$dec , colClasses=c("character", "double")), TRUE)
    n_lobs<-nrow(I.Main$MLScenarios$Miss_factors)
    
    I.Main$MLScenarios$Severity_correlation <- try(read.table(paste(I.Main$Folder, "/", "Multiline_severity_correlation_matrix.csv", sep=""), header = TRUE,row.names=1, sep = GP$input$sep, dec = GP$input$dec , colClasses=c("character",rep("double",n_lobs))), TRUE)
    lob_names2 <- colnames(I.Main$MLScenarios$Severity_correlation)
    
    # Inputs need to be re-ordered. The chosen order is based on the correlation matrix
    tmp <- match(colnames(I.Main$MLScenarios$Severity_correlation),I.Main$MLScenarios$Miss_factors[,1])
    tmp <- tmp[!is.na(tmp)]
    I.Main$MLScenarios$Miss_factors <- I.Main$MLScenarios$Miss_factors[tmp , ]
    
    lob_names1 <- I.Main$MLScenarios$Miss_factors[,1]
    
    # Importing the loss severity inputs - either 1 or 2 csv files
    lob_names_fit <- character(0)
    lob_names_custom <- character(0)
    lob_names3 <- character(0)
    n_lobs_scenarios <- 0
    
    
    if ("Multiline_loss_scenarios.csv" %in% list.files_data) {
      I.Main$MLScenarios$Scenarios <- try(read.table(paste(I.Main$Folder, "/", "Multiline_loss_scenarios.csv", sep=""), header = TRUE, sep = GP$input$sep, dec = GP$input$dec , colClasses=c("character", "double", "double", "double", "double", "double", "double")), TRUE)
      n_lobs_scenarios <-nrow(I.Main$MLScenarios$Scenarios)
      
      # Inputs need to be re-ordered. The chosen order is based on the correlation matrix
      tmp<-match(colnames(I.Main$MLScenarios$Severity_correlation),I.Main$MLScenarios$Scenarios[,1])
      tmp <- tmp[!is.na(tmp)]
      I.Main$MLScenarios$Scenarios <- I.Main$MLScenarios$Scenarios[tmp , ]
      lob_names_fit <- I.Main$MLScenarios$Scenarios[,1]
      lob_names3 <- lob_names_fit
      I.Main$MLScenarios$PML <- I.Main$MLScenarios$Scenarios[,c("LoBName","Limit")]
    }
    
    if ("Multiline_loss_custom.csv" %in% list.files_data) {
      I.Main$MLScenarios$Scenarios_custom <- try(read.table(paste(I.Main$Folder, "/", "Multiline_loss_custom.csv", sep=""), header = TRUE, sep = GP$input$sep, dec = GP$input$dec), TRUE)
      n_lobs_scenarios <-n_lobs_scenarios+ncol(I.Main$MLScenarios$Scenarios_custom)-1
      tmp<-match(colnames(I.Main$MLScenarios$Severity_correlation),colnames(I.Main$MLScenarios$Scenarios_custom[2:ncol(I.Main$MLScenarios$Scenarios_custom)]))
      tmp <- tmp[!is.na(tmp)]
      I.Main$MLScenarios$Scenarios_custom <- I.Main$MLScenarios$Scenarios_custom[ , c(1,tmp+1) ]
      lob_names_custom <- colnames(I.Main$MLScenarios$Scenarios_custom[2:ncol(I.Main$MLScenarios$Scenarios_custom)])
      lob_names3 <- append(lob_names3 , lob_names_custom , after = length(lob_names3))
      tmp <- t(rbind(colnames(I.Main$MLScenarios$Scenarios_custom[-1]),I.Main$MLScenarios$Scenarios_custom[nrow(I.Main$MLScenarios$Scenarios_custom),-1]))
      colnames(tmp) <- c("LoBName","Limit")
      tmp <- rbind( I.Main$MLScenarios$PML , tmp)
      rownames(tmp) <- NULL
      tmp <- as.data.frame(tmp,stringsAsFactors=FALSE)
      tmp[,2] <- as.numeric(tmp[,2])
      I.Main$MLScenarios$PML <- tmp[match(colnames(I.Main$MLScenarios$Severity_correlation),tmp$LoBName),]
    }
    
    # Coherence checks
    
    #check of the number of Lobs
    if ( (length(lob_names1) != length(lob_names2)) | (length(lob_names1) != length(lob_names3)) ) {
      print(paste("Fatal Error: the inputs are not coherent, the number of lobs in the miss_factor input ; severity_correlation input ; and the union of the inputs loss_scenarios and loss_custom must have the same number of Lobs.", I.Main$Folder, sep = ""))
      canrun$scenario =FALSE
    }
    
    #check of the names of the Lobs
    if ( !( all(lob_names1 %in% lob_names2) & all(lob_names2 %in% lob_names1)  & all(lob_names1 %in% lob_names3) )   )  {
      print(paste("Fatal Error: the inputs are not coherent, the names of the lobs in the miss_factor input ; severity_correlation input ; and the union of the inputs loss_scenarios and loss_custom must be coherent.", I.Main$Folder, sep = ""))
      canrun$scenario =FALSE
    }
    
  } else {
    print(paste("Inputs are not coherent: Multiline_severity_correlation_matrix.csv and Multiline_miss_factors.csv must be provided, as well as at least one of the following files: Multiline_loss_scenarios.csv and Multiline_loss_custom.csv", I.Main$Folder, sep = ""))
    canrun$scenario =FALSE
  }
  
}

param_supplement$I.Main=I.Main
param_supplement <<- param_supplement
I.Main <<- I.Main

print("Multiline loss scenario data succesfully imported")

