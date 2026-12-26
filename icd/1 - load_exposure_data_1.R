# app_dir <- "C:/Users/g-bard/Downloads/Terror Shiny/Terror Shiny"
# expo_data_path <- "C:/Users/g-bard/Downloads/Terror Shiny/Inputs/Step 1/"
# Clymene_referential <- "C:/Users/g-bard/Downloads/Terror Shiny/Terror Shiny/www/CLYMENE_REFERENCE_TABLES.xlsx"
# site_file_split <- "1e+06"
# peril <- ""
# peril_type<-"TE"
# global_output <- "C:/Users/g-bard/Downloads/Terror Shiny/Inputs/O"
# Notus_Cube <- NULL

source(paste0(app_dir,"/start/0 - functions_vulnerability.R"))

# this part loads pretreated exposure data and enable to add required analysis segments for RI and STEC lob information for the final CAT-file outputs.
# It is a necessary step unless pretreated exposure data are already available from a previous run 

# headless: was setwd(expo_data_path); the working directory is the run output folder so that nothing is ever written into the inputs
setwd(global_output)

if (peril==""){
  if (peril_type=="TE"){
    peril<-"TE"	
  }else{
    peril<-"CF"	
  }
}

# read exposure data
perilsParents <- perils_parents(peril)
perilsEnfants <- perils_enfants(peril)
perilAvecParents <- ajout_perils_parents(peril)
perilAvecEnfants <- ajout_perils_enfants(peril)
perilsParentsID <- nomenclature_peril(perilsParents)
perilsEnfantsID <- nomenclature_peril(perilsEnfants)
perilAvecParentsID <- nomenclature_peril(perilAvecParents)
perilAvecEnfantsID <- nomenclature_peril(perilAvecEnfants)

# Get clymene peril ID for the run
PERIL_ID<<-unique(c(perilAvecParentsID,perilAvecEnfantsID))

# load Clymene referential
print("Load Clymene referential...")
print(Clymene_referential)
print(read_all_sheets)
Clymene_referential<-read_all_sheets(Clymene_referential,sheet_names=c("ENTITY","NETWORK","BUSINESS_UNIT","LOB","OCCUPANCY","STRUCTURE","GEOCODE_RESOLUTION","COUNTRY","TERROR_FREQ_CORRELATION","YELT_AREA_PROFILE"))
Clymene_referential <<- Clymene_referential
# cleans freq correlation matrix
keep_tmp<-as.logical(Clymene_referential$TERROR_FREQ_CORRELATION[-1,TE_CF_Scope])
header_tmp<-as.character(Clymene_referential$TERROR_FREQ_CORRELATION[1,-c(1:4)])
Clymene_referential$TERROR_FREQ_CORRELATION<-Clymene_referential$TERROR_FREQ_CORRELATION[-1,-c(1:4)]
colnames(Clymene_referential$TERROR_FREQ_CORRELATION)<-header_tmp
Clymene_referential$TERROR_FREQ_CORRELATION<-Clymene_referential$TERROR_FREQ_CORRELATION[keep_tmp,..keep_tmp]
set_colclass(Clymene_referential$TERROR_FREQ_CORRELATION,rep("numeric",ncol(Clymene_referential$TERROR_FREQ_CORRELATION)))
rm(header_tmp,keep_tmp)

print("Load Clymene o-files...")

# Load Clymene files description to load relevant columns and imposed types
#Clymene_table_labels<-read_all_sheets("../../Clymene/CLYMENE_OFILE_REFERENCE.xlsx")

Clymene_table_labels<-read_all_sheets(paste0(app_dir,"/www/CLYMENE_OFILE_REFERENCE.xlsx"))
Clymene_table_labels<-lapply(Clymene_table_labels,function(l) {
  l<-as.data.frame(t(l),stringsAsFactors=FALSE);
  l<-cbind(Colname=rownames(l),l,stringsAsFactors=FALSE);
  colnames(l)<-as.character(l[1,]);
  l<-l[-1,,drop=FALSE];
  l_set<-as.logical(l[,3,drop=TRUE])
  l<-l[l_set,1:2,drop=FALSE];
  rownames(l)<-NULL;
  res<-l[,2];
  names(res)<-l[,1];
  res;
})

# Retrieve path to Clymene files -------------------------------------------------------------------
O_FILE_LAYER_COVERED_PERIL   			= list.files(expo_data_path,pattern="FILE_LAYER_COVERED_PERIL.txt",full.names=TRUE)
O_FILE_LAYER           								= list.files(expo_data_path,pattern="FILE_LAYER.txt",full.names=TRUE)
O_FILE_CONTRACT        						= list.files(expo_data_path,pattern="FILE_CONTRACT.txt",full.names=TRUE)
O_FILE_CONTRACT_SITE_CONSTRAINT	= list.files(expo_data_path,pattern="FILE_CONTRACT_SITE_CONSTRAINT.txt",full.names=TRUE)
O_FILE_SITE            								= list.files(expo_data_path,pattern="FILE_SITE.txt",full.names=TRUE)
O_FILE_SITE_CONSTRAINT 					= list.files(expo_data_path,pattern="FILE_SITE_CONSTRAINT.txt",full.names=TRUE)
O_FILE_SITE_FAC        							= list.files(expo_data_path,pattern="FILE_SITE_FACULTATIVE.txt",full.names=TRUE)
O_FILE_LAYER_SITE_CONSTRAINT 			= list.files(expo_data_path,pattern="FILE_LAYER_SITE_CONSTRAINT.txt",full.names=TRUE)
O_FILE_LAYER_CONSTRAINT					= list.files(expo_data_path,pattern="FILE_LAYER_CONSTRAINT.txt",full.names=TRUE)
O_FILE_LAYER_FAC       							= list.files(expo_data_path,pattern="FILE_LAYER_FACULTATIVE.txt",full.names=TRUE)
O_FILE_LAYER_SITE_EXCLUSION            =list.files(expo_data_path,pattern="LAYER_SITE_EXCLUSION.txt",full.names=TRUE)

# LOAD O_FILEs ------------------------------------------------------------
print("Load Clymene exposure files...")

PTF<-list()
# initialize peril ID
PTF$LAYER_COVERED_PERIL <- fread(O_FILE_LAYER_COVERED_PERIL,na.strings="NULL",select=Clymene_table_labels[["LAYER_COVERED_PERIL"]]) %>%
  filter(PerilTypeId %in% PERIL_ID) %>%
  as.data.table()
cat(sprintf("%d covered perils\n\n",nrow(PTF$LAYER_COVERED_PERIL)))
gc()
set_colclass(PTF$LAYER_COVERED_PERIL,Clymene_table_labels[["LAYER_COVERED_PERIL"]])
#setkey(PTF$LAYER_COVERED_PERIL,PerilTypeId,LayerId)

# get layers covering for this peril ID
PTF$LAYER <- fread(O_FILE_LAYER,na.strings = "NULL",select=Clymene_table_labels[["LAYER"]]) %>%
  filter(Id %in% unique(PTF$LAYER_COVERED_PERIL$LayerId)) %>%
  as.data.table()
cat(sprintf("%d layers\n\n",nrow(PTF$LAYER)))
gc()
#setkey(PTF$LAYER,Id,ContractId)

# get layer facultatives corresponding to impacted layers for the peril
PTF$LAYER_FAC <- fread(O_FILE_LAYER_FAC,na.strings = "NULL",select=Clymene_table_labels[["LAYER_FAC"]])  %>%
  filter(PolicyId %in% unique(PTF$LAYER$Id)) %>%
  as.data.table()
cat(sprintf("%d layer facultatives\n\n",nrow(PTF$LAYER_FAC)))
gc()
#setkey(PTF$LAYER_FAC,LayerId,Id)

# get layer constraint for impacted layers ID and for selected peril ID
PTF$LAYER_CONSTRAINT <- fread(O_FILE_LAYER_CONSTRAINT,na.strings = "NULL",select=Clymene_table_labels[["LAYER_CONSTRAINT"]]) %>%
  filter( LayerId %in% unique(PTF$LAYER$Id) & PerilTypeId %in% PERIL_ID) %>%
  as.data.table()
cat(sprintf("%d layer constraints\n\n",nrow(PTF$LAYER_CONSTRAINT)))
gc()
#setkey(PTF$LAYER_CONSTRAINT,PerilTypeId,LayerId)

# get additional site constraint at layer level for the selected peril
PTF$LAYER_SITE_CONSTRAINT <- fread(O_FILE_LAYER_SITE_CONSTRAINT,na.strings = "NULL",select=Clymene_table_labels[["LAYER_SITE_CONSTRAINT"]]) %>%
  filter(LayerId %in% unique(PTF$LAYER$Id) & PerilTypeId %in% PERIL_ID) %>%
  as.data.table()
cat(sprintf("%d layer site constraint\n\n",nrow(PTF$LAYER_SITE_CONSTRAINT)))
gc()
PTF$LAYER_SITE_CONSTRAINT$SiteId <- as.numeric(PTF$LAYER_SITE_CONSTRAINT$SiteId)
#setkey(PTF$LAYER_SITE_CONSTRAINT,PerilTypeId,SiteId,LayerId)

# recovers contracts impacted for the selected layers
PTF$CONTRACT <- fread(O_FILE_CONTRACT,na.strings = "NULL",select=Clymene_table_labels[["CONTRACT"]]) %>%
  filter(Id %in% unique(PTF$LAYER$ContractId)) %>%
  as.data.table()
cat(sprintf("%d contracts\n\n",nrow(PTF$CONTRACT)))
gc()
#setkey(PTF$CONTRACT,Id)

#get exclusions at LAYER x SITE level (include site constraints etc). This comes from a fix in Clymene o-file, before the fix, in files: site constraints, layer constraint
#and layer site constraint lines "limit=0" were not reported, the aim of this file is to report these exclusions. 
PTF$LAYER_SITE_EXCLUSION <- fread(O_FILE_LAYER_SITE_EXCLUSION,na.strings = "NULL",select=Clymene_table_labels[["LAYER_SITE_EXCLUSION"]]) %>%
  filter(ContractId %in% unique(PTF$CONTRACT$Id) & PerilTypeId %in% PERIL_ID) %>%
  as.data.table()
cat(sprintf("%d Layer sites exclusion\n\n",nrow(PTF$LAYER_SITE_EXCLUSION)))
gc()
PTF$LAYER_SITE_EXCLUSION$SiteId <- as.numeric(PTF$LAYER_SITE_EXCLUSION$SiteId)
# get sites attached to all listed contract ID
PTF$SITE <- fread(O_FILE_SITE,na.strings = "NULL",select=Clymene_table_labels[["SITE"]]) %>%
  filter(ContractId %in% unique(PTF$CONTRACT$Id) & !(Id %in% unique(PTF$LAYER_SITE_EXCLUSION$SiteId))) %>%
  as.data.table()
gc()
cat(sprintf("%d sites\n\n",nrow(PTF$SITE)))
PTF$SITE$Id <- as.numeric(PTF$SITE$Id)
#setkey(PTF$SITE,ContractId,Id)

# recover site constraint for the considered peril
PTF$SITE_CONSTRAINT <- fread(O_FILE_SITE_CONSTRAINT,na.strings = "NULL",select=Clymene_table_labels[["SITE_CONSTRAINT"]]) %>%
  filter(SiteId %in% unique(PTF$SITE$Id) & PerilTypeId %in% PERIL_ID) %>%
  as.data.table()
cat(sprintf("%d site constraint\n\n",nrow(PTF$SITE_CONSTRAINT)))
gc()
PTF$SITE_CONSTRAINT$SiteId <- as.numeric(PTF$SITE_CONSTRAINT$SiteId)
#setkey(PTF$SITE_CONSTRAINT,PerilTypeId,SiteId)

# get site facultative covers for the selected site
PTF$SITE_FAC <- fread(O_FILE_SITE_FAC,na.strings = "NULL",select=Clymene_table_labels[["SITE_FAC"]]) %>%
  filter(SiteId %in% unique(PTF$SITE$Id)) %>%
  as.data.table()
cat(sprintf("%d site facultatives\n\n",nrow(PTF$SITE_FAC)))
gc()
PTF$SITE_FAC$SiteId <- as.numeric(PTF$SITE_FAC$SiteId)
#setkey(PTF$SITE_FAC,SiteId,Id)

# get additional site constraint by group of contract ID and for the selected peril ID
PTF$CONTRACT_SITE_CONSTRAINT <- fread(O_FILE_CONTRACT_SITE_CONSTRAINT,na.strings = "NULL",select=Clymene_table_labels[["CONTRACT_SITE_CONSTRAINT"]])  %>%
  filter( PerilTypeId %in% PERIL_ID & SiteId %in% PTF$SITE$Id & ContractId %in% PTF$CONTRACT$Id) %>% 
  as.data.table()
cat(sprintf("%d Contract site constraints\n\n",nrow(PTF$CONTRACT_SITE_CONSTRAINT)))
gc()		
PTF$CONTRACT_SITE_CONSTRAINT$SiteId <- as.numeric(PTF$CONTRACT_SITE_CONSTRAINT$SiteId)
# Manual correction awaiting for o_files to be fixed - policyid is renamed into layerid
setnames(PTF$LAYER_FAC, "PolicyId", "LayerId")
# save.image(file=paste("%OutputFolder%","pre_merging_data.RData",sep="/"))
PTF$LAYER_SITE_EXCLUSION <- NULL	
# saves the summary of ofiles non-empty fields by column for control purppose
data_import<-lapply(PTF,function(l) data.frame(colSums(l[,lapply(.SD,function(s) as.integer(!is.na(s) & s!=""))])))
write.xlsx(data_import,file=paste(global_output,"/Ren_YY_",entity_name,"_",peril_type,"_Clymene_ofiles_import_Non_empty_fields_report.xlsx",sep=""),rowNames=TRUE,colNames=FALSE)
rm(data_import)

print("Prepare manual STEC_LoB & Sites mapping files...")
PTF$SITE$Country <- Clymene_referential$COUNTRY[match(PTF$SITE$CountryId, ID)]$NAME
PTF$SITE$Occupancy <- Clymene_referential$OCCUPANCY[match(PTF$SITE$OccupancyTypeId, ID)]$LOB_OCC	

# collect Client, Entity, Network and BusinessUnit fields from Contract table
PTF$SITE$Client_name<-PTF$CONTRACT[match(PTF$SITE$ContractId, PTF$CONTRACT$Id)]$ClientName
PTF$SITE$EntityId<-PTF$CONTRACT[match(PTF$SITE$ContractId, PTF$CONTRACT$Id)]$EntityTypeId
PTF$SITE$NetworkId<-PTF$CONTRACT[match(PTF$SITE$ContractId, PTF$CONTRACT$Id)]$NetworkTypeId
PTF$SITE$BusinessUnitTypeId<-PTF$CONTRACT[match(PTF$SITE$ContractId, PTF$CONTRACT$Id)]$BusinessUnitTypeId
PTF$SITE$LobTypeId<-PTF$CONTRACT[match(PTF$SITE$ContractId, PTF$CONTRACT$Id)]$LobTypeId

#	PTF$SITE[,Entity:=Clymene_referential$ENTITY[match(PTF$SITE$EntityId,ID)]$SHORTNAME]
#	PTF$SITE[,Network:=Clymene_referential$NETWORK[match(PTF$SITE$NetworkId,ID)]$SHORTNAME]
PTF$SITE[,Entity:=Clymene_referential$ENTITY[match(PTF$SITE$EntityId,ID)]$NAME]
PTF$SITE[,Network:=Clymene_referential$NETWORK[match(PTF$SITE$NetworkId,ID)]$NAME]
PTF$SITE[,BusinessUnit:=Clymene_referential$BUSINESS_UNIT[match(PTF$SITE$BusinessUnitTypeId,ID)]$NAME]
PTF$SITE[,LoBName:=Clymene_referential$LOB[match(PTF$SITE$LobTypeId,ID)]$NAME]
PTF$SITE[,STRUCTURE_NAME:=as.integer(1)]

# switch Value and BcValue into B/C/I values
PTF$SITE[ ,c("Alpha","Beta"):=list(as.numeric(-1),as.numeric(-1)) ]

# case 2: only Value is provided into Clymene / Theoretical split is applied
PTF$SITE[ !is.na(Value) & (LobTypeId %in% c(10,13,14)), 	Alpha:=0.8 ]
PTF$SITE[ !is.na(Value) & (LobTypeId %in% c(9,11,12)), 		Alpha:=1 ]
PTF$SITE[ !is.na(Value) & (LobTypeId %in% c(8)), 		      Alpha:=0.9 ]

PTF$SITE[ !is.na(Value), 													c("BcValue","IValue"):=list(Alpha*Value,(1-Alpha)*Value) ]

# case 3: only BcValue and IValue are provided into Clymene / Theoretical split is applied
PTF$SITE[ !is.na(BcValue) & (LobTypeId %in% c(10,14)), 	Beta:=0.66 ]
PTF$SITE[ !is.na(BcValue) & (LobTypeId %in% c(13)), 	  Beta:=0.5 ]
PTF$SITE[ !is.na(BcValue) & (LobTypeId %in% c(9,11)), 	Beta:=1 ]
PTF$SITE[ !is.na(BcValue) & (LobTypeId %in% c(8)), 		  Beta:=0.75 ]
PTF$SITE[ !is.na(BcValue) & (LobTypeId %in% c(12)), 		Beta:=0.2 ]

PTF$SITE[ !is.na(BcValue), 												c("BValue","CValue"):=list(Beta*BcValue,(1-Beta)*BcValue) ]

# case 1 - B,C,I are already split 
PTF$SITE[is.na(BValue),BValue:=0][is.na(CValue),CValue:=0][is.na(IValue),IValue:=0 ]

# delete Alpha,Beta fields, removes values from Value and BcValue fields
PTF$SITE[
  ,	Alpha:=NULL][
    ,	Beta:=NULL][
      ,	Value:=NA][
        ,	BcValue:=NA]	

# remove numeric id fileds.
PTF$SITE[,c("EntityId","NetworkId","BusinessUnitTypeId","LobTypeId"):=list(NULL,NULL,NULL,NULL)]

# initialise catfile analysis segments and STEC lobs

#PTF$SITE[,SEGMENT:=Entity]
#PTF$SITE[,STEC_LOB:="AggregatedSTECLoBs"]	
PTF$SITE[,STEC_LOB:=paste(Entity, LoBName, BusinessUnit, Network, sep = "#")]
#PTF$SITE[,STEC_LOB:=paste(BusinessUnit, Entity, Network, sep = "#")]
PTF$SITE[,SEGMENT:="Property"]	
#PTF$SITE[,STEC_LOB:=BusinessUnit]
PTF$SITE[,MULTISITE:=FALSE]

# collects LayerOriginalId from Layer table
tmp_layer_originalId<-PTF$LAYER[,OriginalId,by=ContractId]
tmp_layer_originalId<-tmp_layer_originalId[!duplicated(tmp_layer_originalId[,ContractId])]
PTF$SITE$LayerOriginalId<-tmp_layer_originalId[match(PTF$SITE$ContractId, ContractId)]$OriginalId

rm(tmp_layer_originalId)


# Prepare TIV & NIV by sites
print("Assess TIV and NIV exposures and prepare manual mapping step...")

# saves data 
# save.image("pre_exposure_calculation_data.RData")	

print("Assessing portfolio TIV and NIV...")
SITE_tmp<-PTF$SITE

if(is.null(Notus_Cube)){
  
  
  PTF$SITE<-get_NIV_loss(PTF)  #If no Notus cube filled, classical procedure with NIV computation
  
  
}else{ #If Notus cube filled, get the NIV and TIV from the cube to complete PTF$SITE.
  print("Notus cube recognized")
  
  cube_NIV_notus <- fread(Notus_Cube)
  cube_NIV_notus_bis <- cube_NIV_notus %>%
    group_by(SiteId) %>%
    summarise(BValue=GulExposure[Coverage=="B"],CValue=GulExposure[Coverage=="C"],IValue=GulExposure[Coverage=="I"],TIV=sum(GulExposure),NIV=sum(NetExposure))%>%
    data.table()
  
  # Manual add
  cube_NIV_notus_bis$SiteId <- as.double(cube_NIV_notus_bis$SiteId)
  
  PTF$SITE <- merge(PTF$SITE,cube_NIV_notus_bis,by.x="Id",by.y="SiteId")[,-c("BValue.x","CValue.x","IValue.x")]
  setnames(PTF$SITE,old=c("BValue.y", "CValue.y","IValue.y"),new=c("BValue", "CValue","IValue"))    
  
}

# write exposure report
print("Writting exposure report")
PTF$SITE[,RESOLUTION:=1]

assess_exposure(PTF,name="_premapping_exposure_summary.xlsx")	
# at this stage, PTF$SITE is ready to be written for mapping step

#list_obj_sizes()	
# headless: was paste(expo_data_path,"./Segment_and_STEC_LoBs_mapping_r/",sep=""), i.e. inside the input folder
processed_exposure_path<-mapping_data_path
unlink(list.files(processed_exposure_path,full.names=TRUE,recursive=TRUE))
unlink(processed_exposure_path,recursive=TRUE)
dir.create(processed_exposure_path,showWarnings=FALSE,recursive=TRUE)
tmp_SITE<-PTF$SITE[,.(ContractId,LayerOriginalId,Id,OriginalId,Country,Client_name,Entity,Network,BusinessUnit,LoBName,NIV,Occupancy,SEGMENT,STEC_LOB,MULTISITE)]
# saves tmp exposures csv files for manual mapping
n_tmp<-nrow(PTF$SITE)
l_tmp<-c(c(0:(n_tmp%/%site_file_split)*site_file_split),n_tmp)
batch<-NULL
for (l in 2:length(l_tmp)){	
  batch<-rbind(batch,c(max(l_tmp[l-1]+1,0),l_tmp[l]))
}

for (l in 1:nrow(batch)){
  sh<-paste(mapping_data_path,"Full_exposed_sites_list_for_segment_and_STEC_lob_mapping_",l,".csv",sep="")  # headless: was paste(expo_data_path,"Segment_and_STEC_LoBs_mapping_r/",...)
  fwrite(tmp_SITE[batch[l,1]:batch[l,2],],file=sh)		
}


exposure_mapping_complete<<-FALSE
exposure_mapping_read<<-FALSE
PTF <<- PTF
rm(processed_exposure_path,tmp_SITE)
gc()

load_exposure_data_complete <<- TRUE

print("E_load_exposure_data_1 executed")
