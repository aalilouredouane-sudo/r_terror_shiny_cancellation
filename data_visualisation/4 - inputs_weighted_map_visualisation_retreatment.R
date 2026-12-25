tmp_csv <- list.files(area_data_path,pattern=".csv",full.names=TRUE)
tmp_csv <- grep("YELT_areas_allocation.csv",tmp_csv,value=TRUE,invert=TRUE)

AREA <- list()

for (tmp in tmp_csv){
  tmp           <- read.csv(tmp,header=TRUE,row.names=1,stringsAsFactors=FALSE)
  colnames(tmp) <- toupper(colnames(tmp))
  tmp           <- data.table(tmp)
  
  AREA <- c(AREA,list(tmp))
}

names(AREA) <- gsub(".csv","",basename(tmp_csv))

AREA <<- AREA



rm(tmp,tmp_csv)

# save inputs to the right place

link_area <- "/Inputs/Areas"
path_area <- paste0(global_output,link_area)
dir.create(path_area,showWarnings=FALSE,recursive=TRUE)

# area
file.copy(from = area_data_path, to = path_area, recursive=TRUE)  
