if (peril_type=="TE"){
  
  if ( TNT_sim_resolution == "as FY20") {
    TNT_sim<<-rev(c(0,50,100,500,1000,5000,10000,20001))
  } else {
    TNT_sim<<-rev(round(c(0,exp(seq(log(50),to=log(20001),length.out=  as.integer(TNT_sim_resolution) -1 ))),1))
  }
  Conflagration_peril<<-""
  Epicenter_impact<<-7000
  nonZeroLoss_TNT_threshold<<-0
  AXA_NIV_distance<<-sqrt(2*(sto_location_trials/2)^2)				
}else{
  if (Conflagration_peril==1){
    
    if ( TNT_sim_resolution == "as FY20") {
      TNT_sim<<-rev(c(0,50,100,500,1000,5001))
    }else{
      TNT_sim<<-rev(round(c(0,exp(seq(log(50),to=log(5001),length.out=   as.integer(TNT_sim_resolution) -1 ))),1))
    }
    Epicenter_impact<-5000
    nonZeroLoss_TNT_threshold<<-50
    AXA_NIV_distance<<-sqrt(2*(sto_location_trials/2)^2)	
    
  }else{
    if ( TNT_sim_resolution == "as FY20") {
      TNT_sim<<-rev(c(0,50,250,1000,5000,10000,5e4,1e5,2.5e5,5e5,1e6,1.500001e6))
    }else{
      TNT_sim<<-rev(round(c(0,exp(seq(log(50),to=log(1.500001e6),length.out=   as.integer(TNT_sim_resolution) -1 ))),1))
    }
    
    Epicenter_impact<<-15000
    nonZeroLoss_TNT_threshold<<-50
    AXA_NIV_distance<<-sqrt(2*(industrial_site_range/2)^2)
  }
}