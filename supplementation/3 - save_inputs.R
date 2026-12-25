run=names(Zones_simu_results)[run_indice]
param_supplement[[run]]$I.Frequency<-I.Frequency
param_supplement[[run]]$O.Frequency<-O.Frequency

param_supplement[[run]]$I.Severity<-I.Severity
param_supplement[[run]]$O.Severity <- O.Severity
param_supplement[[run]]$YELT_no_attacks<-YELT_no_attacks
param_supplement[[run]]$YELT_pos<-YELT_pos
param_supplement[[run]]$YELT_no_loss<-YELT_no_loss

# For AoC : new folders for outputs
dir_target<-paste(global_output,paste0("/Supp/Supp_",id_run,"/"),paste(run," - Supp procedure",sep=""),sep="")
dir.create(dir_target, recursive =T)

if(id_run == "Central"){
  file.copy(from=paste0(global_output,"/Outputs"),dir_target,recursive=TRUE)
}


print("YELT supplementation step complete ...")



