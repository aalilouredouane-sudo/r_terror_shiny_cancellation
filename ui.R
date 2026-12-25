required_packages <- c("bigstatsr","bit64","compiler","data.table","doParallel","doSNOW","dplyr","DT","evir","fastmap","flexdashboard","foreach","ggplot2","gridExtra","htmlwidgets","leaflet","maps","openxlsx","parallel",
                       #"plotly",,"tibble"
                       "raster","readxl","RColorBrewer","rmarkdown","rstudioapi","SearchTrees","shiny","shinycssloaders","shinyFiles","shinythemes","shinyWidgets","sp","sqldf","stringr")

lapply(required_packages,library,character.only=T)

jscode  <- "shinyjs.closeWindow = function() { window.close(); }"

app_dir <- getwd()#dirname(rstudioapi::getSourceEditorContext()$path) #Path

ui      <- fluidPage(theme = shinytheme("sandstone"), div(style = "position:absolute;right:0.5em;",
                                                          actionButton('rm_gc', '',icon = icon("refresh")),
                                                          actionButton('exit', '',icon = icon("close"))),
                  #title of the application
                  titlePanel(h1(id="title_app","RShiny Terrorism & Conflagration FY26")),tags$style(HTML("#title_app{color: rgb(62, 63, 58);font-size: 4em;text-align: center;text-decoration: underline solid rgb(50, 93, 136);text-shadow: 2px 4px 3px rgba(0,0,0,0.3);}")),
                  br(),

                  #creation of the navigation bar with different tabs in it
                  navbarPage(id = "nav_tab","Let's get started",
                             #1-------------------------------------------------------------TAB house----------------------------------------------------------------------------------------------------------------
                             
                             #Creation first tab "house" (The icon of the little house)
                             tabPanel(icon("home"),value = "house",
                                      fluidRow(
                                        column( br(),
                                                h3(strong("Terrorism & Conflagration FY26 model \n"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center"),
                                                fluidRow(
                                                  p(strong("This application allows three separate types of runs which are terrorism bombing attacks, conflagration following a gas leak in urban areas and deflagration following an industrial site failure.")),
                                                  p(strong("The Terrorism & Conflagration model is divided into 3 independent runs : ")),
                                                  
                                                  strong(tags$div(
                                                    tags$ol(
                                                      tags$li("Perform initial import from Clymene data, map STEC LoBs and Segments mapping and produce exposure report."),
                                                      tags$li("Compute ELTs."),
                                                      tags$li("Run YELT step, supplementation (if any), get final 50k catfiles and reporting.")
                                                    )
                                                  )),
                                                  
                                                  p(strong("None of these 3 steps need to be launched to run the one of your choice. ")),
                                                  
                                                  # For AOC : introduction text for Analyse of Change
                                                  p(strong("You can chose to run an analyse of change between FYN-1 and FYN. However, it is impossible to run the YELT step for AOC without the ELT step for AOC. So, you have to run the ELT before run the YELT Step if you choose to make an AOC")),
                                                  
                                                  radioGroupButtons(
                                                    inputId = "aoc_check",
                                                    label = "Do you want to run the Analyse of Change?",
                                                    choices = c("No","Yes"),
                                                    status = "primary",
                                                    checkIcon = list(yes = icon("ok",lib = "glyphicon"),no = icon("remove",lib = "glyphicon"))
                                                  ),
                                                  
                                                  br(),
                                                  
                                                  p(strong("For more information, a user guide is available by clicking", a("here",target="_blank",href="User Guide/P_GMS_S6_M_F_CAT_Man_Made_TC - FY26_RShiny_UserGuide.pdf",style="color:rgb(50, 93, 136)"))),

                                                  br(),br(),
                                                
                                                  fluidRow(
                                                    column(1,
                                                           br(),
                                                           shinyDirButton("house_browse", "  Browse...  ", "Upload",)
                                                    ),
                                                    column(10,
                                                           #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                           textInput("house_output_global","Select folder for outputs",width='1000px')
                                                    ),
                                                  ),
                                                  
                                                  fluidRow(
                                                    column(6,
                                                           fileInput('template_csv', '[Optionnal] Upload your inputs : ',width='1000px'),
                                                    ),
                                                    column(6, 
                                                           br(),
                                                           actionButton("house_button_autofill", "Autofill inputs from your CSV",style='width:250px; border-radius:15px;font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'),
                                                    ),
                                                  ),
                                                  
                                                  br(),br(),
                                                  
                                                  fluidRow(
                                                    column(1,),
                                                    column(2, 
                                                           actionButton("house_button", "Start",style='width:250px; border-radius:15px;font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'),
                                                    ),
                                                    column(1,),
                                                 
                                                  ),
                                                  
                                                  style="border-radius:15px;border: solid;border-width:4px;color:rgb(62, 63, 58);background-color: rgb(248, 245, 240);padding:15px;box-sizing: border-box;",
                                                ),
                                                width=8),
                                        
                                        column( br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                
                                                #this is a command to insert an image
                                                tags$img(src="AXA.png",width="200px",height="200px"),
                                                
                                                br(),
                                                br(),
                                                
                                                p(strong("For more information please contact by mail"),a(strong("waelredouane.aalilou@axa.com"),style="color:blue"),
                                                  br(),
                                                  style="text-align:left;color:black"),
                                                width=2)
                                      ),
                                      
                                      #versioning 
                                      fluidRow(
                                        column(12,
                                               h3("Versions",style="color:white;background-color:rgb(50, 93, 136);padding:5px;border-radius: 10px;text-align:center"),
                                               div(withSpinner(DT::DTOutput("versions"))),#Loading before displaying of versions from csv.
                                               br(),
                                               br(),
                                        ),
                                      ),
                                      
                                      hr(),
                                      
                                      p(em("Developed by"),br("AXA"),style="text-align:center; font-family: times")
                             ),
                             
                             #2------------------------------------------------------------TAB START-----------------------------------------------------------------------------------------------------
                             #Creation first tab "STEP1" 
                             tabPanel("Start", value = "tab_start",
                                      
                                      #TITLE
                                      fluidRow(column(width=2),
                                               column(
                                                 h4(p(strong("General modelling option",style="color:white;text-align:justify")),
                                                    width=8,style="border-radius: 10px"),
                                                 p("This tool is dedicated to launch the terroism & conflagration model. Please, follow the UserGuide before launching a run.",style="color:white"),
                                                 width=8,style="background-color:rgb(50, 93, 136);border-radius: 10px;")),
                                      
                                      br(),
                                      
                                      #EXPLANATION
                                      fluidRow(
                                        column(
                                          #Explanation
                                          width = 12,
                                          
                                          br(),
                                          
                                          #allpage
                                          sidebarLayout(
                                            
                                            #CHOICE BUTON + CHOICE STEP (GRAY RECTANGLE)
                                            sidebarPanel(
                                              width=3,
                                              fluidRow(
                                                
                                                column(12,
                                                       
                                                       radioGroupButtons(
                                                         inputId = "start_choice_type",
                                                         label = "Select risk mode",
                                                         choices = c("Terrorism","Conflagration"),
                                                         status = "primary",
                                                         checkIcon = list(yes = icon("ok",lib = "glyphicon"),no = icon("remove",lib = "glyphicon"))
                                                       ),
                                                       
                                                       br(),
                                                       
                                                       textInput("start_iso_name","Select entity ISO3 shortname","AXA",width='500px'), #input_rr_aoc
                                                       
                                                       br(),
                                                       
                                                       textInput("start_currency","Input currency IS3 code","EUR",width='500px'),
                                                       
                                                       br(),
                                                       
                                                       fileInput("start_local_mode_ref", "[Optionnal]: local mode referential (for sensitivity purposes)",
                                                                 multiple = FALSE,
                                                                 width = '700px',
                                                                 accept = c( "text/csv",".xlsx",".xls","text/comma-separated-values,text/plain",".csv")
                                                       ),
                                                       
                                                       br(),
                                                       
                                                       fileInput("file_Notus_Cube", "[Optionnal]: Notus exposure cube (AXA XL Only)",
                                                                 multiple = FALSE,
                                                                 width = '700px',
                                                                 accept = c( "text/csv",".xlsx",".xls","text/comma-separated-values,text/plain",".csv")
                                                       ),
                                                       
                                                       # For AOC : Conditional Panel in House Tab if AOC button is select (old inputs folder and Y/N button for ELT folders from AOC)
                                                       conditionalPanel(
                                                         condition = "input.aoc_check == 'Yes'",
                                                         fluidRow(
        
                                                           column(12,
                                                                  #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                                  textInput("FY_N_1_input","FY N-1 inputs folder",width='700px')
                                                           ),
                                                         ),
                                                       ),
                                                       
                                                       br(),
                                                       
                                                       conditionalPanel(
                                                         condition = "input.aoc_check == 'Yes'",
                                                         radioGroupButtons(
                                                           inputId = "aoc_1x_check",
                                                           label = "Do you already have the ELT 1.x (x from 1 to 4) outputs from AOC?",
                                                           choices = c("No","Yes"),
                                                           status = "primary",
                                                           checkIcon = list(yes = icon("ok",lib = "glyphicon"),no = icon("remove",lib = "glyphicon"))
                                                         ),
                                                       ),
                                                       
                                                       br(),
                                                       
                                                       br()
                                                ),
                                                #END COLUMN12
                                              ),
                                              #END FLUIDROW
                                              
                                              style="border-width:4px;border-radius:20px;border-color:rgb(62, 63, 58)",
                                              
                                            ),
                                            #END sidebarPanel
                                            
                                            #MIDDLE WITH PATH AND RR
                                            mainPanel(

                                              fluidRow(
                                                #CHOICE R
                                                p(strong("Please select here the steps to be run"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;"),
                                                
                                                br(),
                                                
                                                br(), br(), br(), br(),
                                                
                                                fluidRow(
                                                  column(2, 
                                                         div(style = "width:190px;padding:5px;border-radius:15px;color:white; font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'", 
                                                             checkboxInput("start_check_import", label = "Import Clymene data")),
                                                  ),
                                                  column(8,
                                                         tags$div(
                                                           tags$h4(": Perform initial import from Clymene, map STEC LoBs and Segments mapping and produce exposure report."), 
                                                         ),
                                                  ),
                                                ),
                                                
                                                br(),br(), br(), br(),
                                                
                                                fluidRow(
                                                  column(2, 
                                                         div(style = "width:190px;padding:5px;border-radius:15px;color:white; font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'", 
                                                             checkboxInput("start_check_elt", label = "ELT step")),
                                                  ),
                                                  column(8,
                                                         tags$div(
                                                           tags$h4(": Calibrate ELTs."), 
                                                         ),
                                                  ),
                                                ),
                                                
                                                br(),br(), br(), br(),
                                                
                                                fluidRow(
                                                  column(2, 
                                                         div(style = "width:190px;padding:5px;border-radius:15px;color:white; font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'", 
                                                             checkboxInput("start_check_yelt", label = "YELT step")),
                                                  ),
                                                  column(8,
                                                         tags$div(
                                                           tags$h4(": Run YELT step, supplementation, re/porting and get final 50k catfiles."), 
                                                         ),
                                                  ),
                                                ),
                                                
                                                br(),br(), br(), br(),
                                                
                                                fluidRow(
                                                  column(2, 
                                                         div(style = "width:190px;padding:5px;border-radius:15px;color:white; font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'", 
                                                             checkboxInput("start_check_data_visualisation", label = "Data visualisation")),
                                                  ),
                                                  column(8,
                                                         tags$div(
                                                           tags$h4(": Data visualisation based on outputs of the 3 runs"), 
                                                         ),
                                                  ),
                                                ),
                                                
                                                br(),br(), br(), br(),
                                                
                                                fluidRow(
                                                  column(4, 
                                                  ),
                                                  column(2,
                                                         actionButton("start_launch", "Launch",style='width:250px; border-radius:15px;font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'),
                                                         
                                                  ),
                                                ),

                                                style="border-radius:15px;border: solid;border-width:4px;color:rgb(62, 63, 58);background-color: rgb(248, 245, 240);padding:15px;box-sizing: border-box;",
                                                
                                              ),
                                            ), 
                                            #END MAINPANEL
                                          ) 
                                          #END SLIDEBARLAYOUT
                                        ), 
                                        #END COLUMN
                                        #FIG 1
                                      ),    
                                      hr(),
                                      br(),
                                      br(),

                             ),
                             #END STEP 1
                             
                             #3------------------------------------------------------------TAB Import Clymene Data-----------------------------------------------------------------------------------------------------
                             #Creation first tab "Import Clymene Data" 
                             tabPanel("Import Clymene Data", value = "tab_icd",
                                      #TITLE
                                      fluidRow(column(2,),
                                               column(
                                                 h4(p(strong("Import Clymene Data ",style="color:white;text-align:justify;text-align:center")),
                                                    width=8,style="border-radius: 10px;text-align:center"),
                                                 p("This tool is dedicated to perform initial import from Clymene, map STEC LoBs and Segments mapping and produce exposure report. Please, follow the UserGuide before launching a run.",style="color:white"),
                                                 width=8,style="background-color:rgb(50, 93, 136);border-radius: 10px;text-align:center")
                                      ),
                                      
                                      br(),br(),br(),
                                      
                                      fluidRow(
                                        column(2,),
                                        column(8,
                                               br(),
                                               br(),
                                               fluidRow(
                                                 fluidRow(
                                                   column(4,),
                                                   column(4,p(strong("Clymene raw data import"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;")),
                                                 ),
                                                 fluidRow(
                                                   column(1,
                                                          br(),
                                                          shinyDirButton("icd_browse_", "  Browse...  ", "Upload",)
                                                   ),
                                                   column(10,
                                                          #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                          textInput("icd_expo_folder","Select folder for Exposure data",width='1000px')
                                                   ),
                                                 ),
                                                 br(),
                                                 fluidRow(
                                                   column(5,
                                                          #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                          textInput("icd_iso2_clymene","Force Clymene peril iso2 code [Optionnal]",width='700px')
                                                   ),
                                                   column(1,),
                                                   column(5,
                                                          #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                          textInput("icd_site_file","Site file split ",1000000,width='700px')
                                                   ),
                                                 ),
                                                 br(),
                                                 br(),
                                                 fluidRow(
                                                   column(4,
                                                          conditionalPanel(
                                                            condition = "input.start_choice_type == 'Conflagration'",
                                                            textInput("icd_extraction_is","Extraction threshold for Industrial sites ",10000000,width='700px'),
                                                          )
                                                   ),
                                                   
                                                   column(4,conditionalPanel(
                                                     condition = "input.start_choice_type == 'Conflagration'",
                                                     radioGroupButtons(
                                                       inputId = "icd_conflag_peril",
                                                       label = "Select Conflagration mode",
                                                       choices = c("Gaz leak","Industrial site failure"),
                                                       status = "primary",
                                                       checkIcon = list(yes = icon("ok",lib = "glyphicon"),no = icon("remove",lib = "glyphicon")),width='350px'
                                                     ),
                                                   )),
                                                   
                                                   column(1,),
                                                   
                                                   
                                                   
                                                 ),
                                                 
                                                 fluidRow(
                                                   column(1, 
                                                          actionButton("icd_button", "Run import Clymene data",style='width:250px; border-radius:15px;font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'),
                                                   ),
                                                   
                                                   
                                                 ),
                                                 
                                                 style="border-radius:15px;border: solid;border-width:4px;color:rgb(62, 63, 58);background-color: rgb(248, 245, 240);padding:15px;box-sizing: border-box;",
                                               ),
                                        ),
                                      ),
                                      
                             ),
                             #END TAB IMPORT CLYMENE DATA
                             
                             #4------------------------------------------------------------TAB Fill segment and STEC LoB-----------------------------------------------------------------------------------------------------
                             #
                             tabPanel("Fill STEC LoB Mapping", value = "tab_fill_mapping",
                                      #TITLE
                                      fluidRow(column(2,),
                                               column(
                                                 h4(p(strong("Import Clymene Data ",style="color:white;text-align:justify;text-align:center")),
                                                    width=8,style="border-radius: 10px;text-align:center"),
                                                 p("This tool is dedicated to perform initial import from Clymene, map STEC LoBs and Segments mapping and produce exposure report. Please, follow the UserGuide before launch a run.",style="color:white"),
                                                 width=8,style="background-color:rgb(50, 93, 136);border-radius: 10px;text-align:center")
                                      ),
                                      
                                      br(),br(),br(),
                                      
                                      fluidRow(
                                        column(2,),
                                        column(8,
                                               br(),
                                               br(),
                                               fluidRow(
                                                 fluidRow(
                                                   column(4,),
                                                   column(4,p(strong("Please fill Segment And STEC LoB Mapping files"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;")),
                                                 ),
                                                 fluidRow(

                                                   column(5,),
                                                   column(width=10,textOutput("Path_fill_segment_and_STEC_LoB_mapping"),
                                                          tags$head(tags$style("#Path_fill_segment_and_STEC_LoB_mapping{color: blue;font-size: 15px;font-style: bold;}")),
                                                                    offset = 2),
                                                 ),
                                                 
                                                 br(),

                                                 fluidRow(
                                                   column(5,),
                                                   column(5, 
                                                        actionButton("load_mapped_data_button", "Generate RData",style='width:250px; border-radius:15px;font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)')),
                                                 ),

                                                 br(),
                                                 
                                                 br(),
                                                 
                                                 style="border-radius:15px;border: solid;border-width:4px;color:rgb(62, 63, 58);background-color: rgb(248, 245, 240);padding:15px;box-sizing: border-box;",
                                               ),
                                        ),
                                      ),
                             ),
                             #END TAB Fill segment and STEC LoB

                             #5------------------------------------------------------------TAB ELT-----------------------------------------------------------------------------------------------------
                             #Creation  tab "ELT Step" 
                             tabPanel("ELT Step", value = "tab_elt",
                                      #TITLE
                                      fluidRow(column(width=2),
                                               column(
                                                 h4(p(strong("ELT Step",style="color:white;text-align:justify;text-align:center;")),
                                                    width=8,style="border-radius: 10px;text-align:center"),
                                                 p("This tab is dedicated to calibrate ELTs. Please, follow the UserGuide before launching a run.",style="text-align:justify;text-align:center;color:white"),
                                                 width=8,style="background-color:rgb(50, 93, 136);border-radius: 10px;")),
                                      
                                      br(),
                                      
                                      #EXPLANATION
                                      fluidRow(
                                        column(
                                          
                                          #Explanation
                                          width = 12,
                                          
                                          br(),
                                          
                                          #allpage
                                          sidebarLayout(
                                            #CHOICE BUTON + CHOICE STEP (GRAY RECTANGLE)
                                            sidebarPanel(
                                              width=3,
                                              fluidRow(
                                                p(strong("ELT step : parameters"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;"),
                                                fluidRow(
                                                  column(12,
                                                         
                                                         br(),
                                                         
                                                         textInput("elt_dr_treshold","DR treshold for total destruction",0.700,width='350px'), #input_rr_aoc
                                                         
                                                         br(),
                                                         
                                                         textInput("elt_area_grid","Area grid resolution [in meter]",200,width='350px'),
                                                         
                                                         br(),
                                                         
                                                         textInput("elt_multithread","Multi-threading - Input available cores",0,width='350px'),
                                                         
                                                         br(),
                                                         
                                                         textInput("elt_eachthread","Job size for each thread",50,width='350px'),
                                                         
                                                         selectInput("elt_number_tonnage", "Resolution - Number of tonnage estimations for each location of the ELT", choices = sort(c("as FY20"= "as FY20" ,"8"=8,"12"=12,"25"=25,"50"=50,"100"=100,"Unknown"="Unknown")),selected = 12,width='350px'),
                                                         
                                                         # radioGroupButtons(
                                                         #   conditionalPanel(
                                                         #     condition = "peril_type == Conflagration",
                                                         #     inputId = "start_choice_type",
                                                         #     label = "Select risk mode",
                                                         #     choices = c("Terrorism","Conflagration"),
                                                         #     status = "primary",
                                                         #     checkIcon = list(yes = icon("ok",lib = "glyphicon"),no = icon("remove",lib = "glyphicon"))
                                                         #   )
                                                         # ),
                                                         
                                                         conditionalPanel(
                                                           condition = "input.start_choice_type == 'Conflagration'",
                                                           textInput("elt_indus_surface", "Industrial site surface", 200,width='350px'),
                                                         ),
                                                         conditionalPanel(
                                                           condition = "input.start_choice_type == 'Conflagration'",
                                                           textInput("elt_indus_grid", "Grid resolution for industrial site failure", 40,width='350px'),
                                                         ),
                                                         conditionalPanel(
                                                           condition = "input.start_choice_type == 'Conflagration'",
                                                           radioGroupButtons(
                                                             inputId = "elt_conflag_peril",
                                                             label = "Select Conflagration mode",
                                                             choices = c("Gaz leak","Industrial site failure"),
                                                             status = "primary",
                                                             checkIcon = list(yes = icon("ok",lib = "glyphicon"),no = icon("remove",lib = "glyphicon")),width='350px'
                                                           ),
                                                         )
                                                  ),
                                                  #END COLUMN12
                                                ),
                                                #END FLUIDROW
                                              ),
                                              
                                              style="border-width:4px;border-radius:20px;border-color:rgb(62, 63, 58)",
                                              
                                            ),
                                            #END sidebarPanel
                                            
                                            #MIDDLE WITH PATH AND RR
                                            mainPanel(
                                              
                                              #CHOICE R

                                              fluidRow(
                                                p(strong("Mapped exposure and Areas folders"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;"),
                                                br(),
                                                br(),
                                                fluidRow(
                                                  column(1,
                                                         br(),
                                                         shinyDirButton("elt_browse_mapped_expo", "  Browse...  ", "Upload",)
                                                  ),
                                                  column(6,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         textInput("elt_mapped_expo","Select folder to mapped exposure Rdata",width='700px')
                                                  ),
                                                ),  
                                                br(),
                                                br(),
                                                fluidRow(
                                                  column(1,
                                                         br(),
                                                         shinyDirButton("elt_browse_area", "  Browse...  ", "Upload",)
                                                  ),
                                                  column(6,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         textInput("elt_area","Select folder to targeted AREA input",width='700px')
                                                  ),
                                                ),
                                                br(),
                                                br(),
                                                fluidRow(
                                                  column(5,),
                                                  column(2, 
                                                         actionButton("elt_button", "Run Elt Step",style='width:180px; border-radius:15px;font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'),
                                                  ),
                                                ),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                style="border-radius:15px;border: solid;border-width:4px;color:rgb(62, 63, 58);background-color: rgb(248, 245, 240);padding:15px;box-sizing: border-box;",
                                              ),
                                            ), 
                                            #END MAINPANEL
                                          ) 
                                          #END SLIDEBARLAYOUT
                                        ), 
                                        #END COLUMN
                                        #FIG 1
                                      ),    
                                      
                                      hr(),
                                      br(),
                                      br(),
                                      
                             ),
                             #END TAB ELT
                             
                             #6------------------------------------------------------------TAB YELT-----------------------------------------------------------------------------------------------------
                             #Creation  tab "YELT Step" 
                             tabPanel("YELT Step", value = "tab_yelt",
                                      #TITLE
                                      fluidRow(column(width=2),
                                               column(
                                                 h4(p(strong("YELT Step",style="color:white;text-align:justify")),
                                                    width=8,style="border-radius: 10px;text-align:center"),
                                                 p("This tab is dedicated to run YELT step, supplementation, reporting and get final 50k catfiles. Please, follow the UserGuide before launching a run.",style="color:white;text-align:center"),
                                                 width=8,style="text-align:justify;text-align:center;background-color:rgb(50, 93, 136);border-radius: 10px;")),
                                      br(),
                                      
                                      #EXPLANATION
                                      fluidRow(
                                        column(
                                          #Explanation
                                          width = 12,
                                          
                                          br(),
                                          
                                          #allpage
                                          sidebarLayout(
                                            
                                            #CHOICE BUTON + CHOICE STEP (GRAY RECTANGLE)
                                            sidebarPanel(
                                              width=4,
                                              fluidRow(
                                                fluidRow(
                                                  column(1,),
                                                  column(10,p(strong("ELTs and Areas folders"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;")),
                                                ),
                                                
                                                fluidRow(
                                                  fluidRow(
                                                    column(1,),
                                                    column(2,
                                                           br(),
                                                           shinyDirButton("yelt_browse_elt", "  Browse...  ", "Upload",)
                                                    ),
                                                    column(8,
                                                           #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                           textInput("yelt_elt","Select ELT folder",width='700px')
                                                    ),
                                                  ),
                                                  
                                                  fluidRow(
                                                    column(1,),
                                                    column(2,
                                                           br(),
                                                           shinyDirButton("yelt_browse_area", "  Browse...  ", "Upload",)
                                                    ),
                                                    column(8,
                                                           #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                           textInput("yelt_area","Select folder to targeted AREA input",width='700px')
                                                    ),
                                                  ),
                                                  
                                                  # For AOC : Conditional Panel for YELT - ELT folder from Step 1.X (X=1...4) of the AOC 
                                                  conditionalPanel(
                                                    condition = "input.aoc_check == 'Yes'",
                                                    fluidRow(
                                                      column(1,),
                                                      column(2,
                                                             br(),
                                                             shinyDirButton("elt_1.1_aoc_browse", "  Browse...  ", "Upload",)
                                                             
                                                      ),
                                                      column(8,
                                                             #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                             textInput("elt_1.1_aoc","Select folder to ELT from Step 1.1 AOC",width='700px')
                                                      ),
                                                    ),
                                                  ),
                                                  
                                                  br(),
                                                  
                                                  conditionalPanel(
                                                    condition = "input.aoc_check == 'Yes'",
                                                    fluidRow(
                                                      column(1,),
                                                      column(2,
                                                             br(),
                                                             shinyDirButton("elt_1.2_aoc_browse", "  Browse...  ", "Upload",)
                                                      ),
                                                      column(8,
                                                             #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                             textInput("elt_1.2_aoc","Select folder to ELT from Step 1.2 AOC",width='700px')
                                                      ),
                                                    ),
                                                  ),
                                                  
                                                  br(),
                                                  
                                                  conditionalPanel(
                                                    condition = "input.aoc_check == 'Yes'",
                                                    fluidRow(
                                                      column(1,),
                                                      column(2,
                                                             br(),
                                                             shinyDirButton("elt_1.3_aoc_browse", "  Browse...  ", "Upload",)
                                                      ),
                                                      column(8,
                                                             #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                             textInput("elt_1.3_aoc","Select folder to ELT from Step 1.3 AOC",width='700px')
                                                      ),
                                                    ),
                                                  ),
                                                  
                                                  br(),
                                                  
                                                  conditionalPanel(
                                                    condition = "input.aoc_check == 'Yes'",
                                                    fluidRow(
                                                      column(1,),
                                                      column(2,
                                                             br(),
                                                             shinyDirButton("elt_1.4_aoc_browse", "  Browse...  ", "Upload",)
                                                      ),
                                                      column(8,
                                                             #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                             textInput("elt_1.4_aoc","Select folder to ELT from Step 1.4 AOC",width='700px')
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                #END fluidrow
                                                
                                                hr(),
                                                
                                                fluidRow(
                                                  column(1,),
                                                  column(10,p(strong("Scenario based supplementation"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;")),  
                                                ),
                                                
                                                fluidRow(
                                                  br(),
                                                  fluidRow(
                                                    column(1,),
                                                    column(4,p(strong("Enable Loss supplementation "))),
                                                    column(2,
                                                           awesomeCheckbox(
                                                             inputId = "yelt_loss_supp",
                                                             label = "", 
                                                             value = FALSE,
                                                             status = "danger"
                                                           )
                                                    ),
                                                  ),
                                                  fluidRow(
                                                    column(1,),
                                                    column(8, textInput("yelt_correl_miss_factors","If yes, correlation coefficiant for miss factors","0.00",width='700px')),
                                                  ),
                                                  
                                                ),
                                                #END fluidrow
                                                
                                                hr(),
                                                
                                                fluidRow(
                                                  column(1,),
                                                  column(10,p(strong("Reporting step"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;")),
                                                ),
                                                
                                                fluidRow(
                                                  br(),
                                                  fluidRow(
                                                    column(1,),
                                                    column(4,p(strong("Save YELT full sized"))),
                                                    column(2,
                                                           awesomeCheckbox(
                                                             inputId = "yelt_save_full",
                                                             label = "", 
                                                             value = FALSE,
                                                             status = "danger"
                                                           )
                                                    ),
                                                  ),
                                                ),
                                                #END fluidrow
                                              ),
                                              #END FLUIDROW
                                              style="border-radius:15px;border: solid;border-width:4px;color:rgb(62, 63, 58);background-color: rgb(248, 245, 240);padding:15px;box-sizing: border-box;",
                                            ),
                                            #END sidebarPanel

                                            #MIDDLE WITH PATH AND RR
                                            mainPanel(
                                              width = 8,
                                              #CHOICE R
                                              fluidRow(
                                                p(strong("YELT Step"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;"),
                                                fluidRow(
                                                  column(2,),
                                                  column(1,
                                                         br(),
                                                         shinyDirButton("yelt_browse_hazard", "  Browse...  ", "Upload",)
                                                  ),
                                                  column(9,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         textInput("yelt_hazard","Select the HAZARD generator folder",width='700px')
                                                  ),
                                                ),
                                                
                                                br(),
                                                
                                                fluidRow(
                                                  column(3,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         textInput("yelt_severity_floor","Severity floor [Optional, in TNT Kg]",0,width='500px')
                                                  ),
                                                  column(1,),
                                                  column(3,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         textInput("yelt_pgf","Portfolio Growth Factor (PGF)",0,width='700px')
                                                  ),
                                                  column(1,),
                                                  column(3,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         textInput("yelt_pea","Portofolio Exposure Adjustment (PEA)",0,width='500px')
                                                  ),
                                                ), 
                                                
                                                fluidRow(
                                                  column(3,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         textInput("yelt_drq","Data Quality Risk (DRQ)",0,width='700px')
                                                  ),
                                                  column(1,),
                                                  column(3,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         textInput("yelt_number_trial","YELT full size number of Trial",500000,width='500px')
                                                  ),
                                                  column(1,),
                                                  column(3,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         textInput("yelt_simulated_losses","Neglect simulated losses below",50000,width='500px')
                                                  ),
                                                ), 
                                                
                                                fluidRow(
                                                  column(3,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         selectInput("yelt_weighting", "Select weighting options", choices = sort(c("Force equiprobable weights" = 0,"Use predefined ELT weights" = 1,"Update ELT weights" = 2))),
                                                  ),
                                                  column(1,),
                                                  column(3,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         selectInput("yelt_interpolation_type", "YELT interpolation type", choices = sort(c("Linear (recommended)" = "linear","Cubic spline" = "spline","x log linear" = "x_log_linear"))),
                                                  ),
                                                  column(1,),
                                                  column(3,
                                                         textInput("event_id_start", "Select start eventID",1,width='500px'),
                                                  ),
                                                ),
                                                
                                                fluidRow(
                                                  column(5,
                                                         fileInput("yelt_mapping_clymene", "Select mapping clymene STECLob",
                                                                   multiple = FALSE,
                                                                   width = '700px',
                                                                   accept = c("text/csv", "text/comma-separated-values,text/plain",".csv")
                                                         ),
                                                  ),
                                                  column(5,
                                                         fileInput("yelt_weight_ref", "Select weight referential",
                                                                   multiple = FALSE,
                                                                   width = '700px',
                                                                   accept = c("text/csv",".xlsx",".xls", "text/comma-separated-values,text/plain",".csv")
                                                         ),
                                                  ),
                                                ), 
                                                
                                                br(),
                                                
                                                br(),
                                                
                                                fluidRow(
                                                  column(5,),
                                                  column(2, 
                                                         actionButton("yelt_button", "Run YElt Step",style='width:180px; border-radius:15px;font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'),
                                                  ),
                                                ),
                                                
                                                style="border-radius:15px;border: solid;border-width:4px;color:rgb(62, 63, 58);background-color: rgb(248, 245, 240);padding:15px;box-sizing: border-box;",
                                                
                                                br(),
                                              ),
                                            ), 
                                            #END MAINPANEL
                                          ) 
                                          #END SLIDEBARLAYOUT
                                        ), 
                                        #END COLUMN
                                        #FIG 1
                                      ),    
                                      
                                      hr(),
                                      
                                      br(),
                                      
                                      br(),
                             ),
                             #END TAB YELT
                             
                             #7------------------------------------------------------------TAB DATA VISU-----------------------------------------------------------------------------------------------------
                             #Creation  tab "DATA VISU" 
                             tabPanel("Data visu", value = "tab_data_visu",
                                      #TITLE
                                      fluidRow(column(width=2),
                                               column(
                                                 h4(p(strong("Data visualisation run",style="color:white;text-align:justify;text-align:center;")),
                                                    width=8,style="border-radius: 10px;text-align:center"),
                                                 p("This tab is dedicated to run data visualisation Please, follow the UserGuide before launching a run.",style="text-align:justify;text-align:center;color:white"),
                                                 width=8,style="background-color:rgb(50, 93, 136);border-radius: 10px;")),
                                      
                                      br(),
                                      
                                      #EXPLANATION
                                      fluidRow(
                                        column(
                                          
                                          #Explanation
                                          width = 12,
                                          
                                          br(),
                                          
                                          #allpage
                                          sidebarLayout(
                                            #CHOICE BUTON + CHOICE STEP (GRAY RECTANGLE)
                                            sidebarPanel(
                                              width=3,
                                              fluidRow(
                                                p(strong("Select one or several runs"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;"),
                                                fluidRow(
                                                  column(12,
                                                         
                                                        checkboxInput("start_visu_expo", label = "Run exposure visualisation"),
                                                        
                                                        br(),
                                                        checkboxInput("start_visu_ELT", label = "Run ELT cost visualisation"),
                                                        
                                                        br(),
                                                        checkboxInput("start_visu_weight", label = "Run Terrorism weighted maps visualisation"),
                                                        
                                                        br(),
                                                  
                                                         conditionalPanel(
                                                           condition = "input.start_choice_type == 'Conflagration'",
                                                           radioGroupButtons(
                                                             inputId = "elt_visu_conflag_peril",
                                                             label = "Select Conflagration ELTs type",
                                                             choices = c("Gaz leak","Industrial site failure"),
                                                             status = "primary",
                                                             checkIcon = list(yes = icon("ok",lib = "glyphicon"),no = icon("remove",lib = "glyphicon")),width='350px'
                                                           ),
                                                         )
                                                  ),
                                                  #END COLUMN12
                                                ),
                                                #END FLUIDROW
                                              ),
                                              
                                              style="border-width:4px;border-radius:20px;border-color:rgb(62, 63, 58)",
                                              
                                            ),
                                            #END sidebarPanel
                                            
                                            #MIDDLE WITH PATH AND RR
                                            mainPanel(
                                              
                                              #CHOICE R
                                              
                                              fluidRow(
                                                p(strong("Mapped exposure and Areas folders"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;"),
                                                br(),
                                                br(),
                                                
                                               
                                                fluidRow(
                                                  
                                                  column(1,
                                                         br(),
                                                         
                                                         
                                                         shinyDirButton("data_visu_browse_mapped_expo", "  Browse...  ", "Upload",)
                                                  ),
                                                  column(6,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         
                                                         textInput("data_visu_mapped_expo","Select folder to mapped exposure Rdata",width='700px')
                                                  ),
                                                ),  
                                                br(),
                                                br(),
                                                fluidRow(
                                                  column(1,
                                                         br(),
                                                         shinyDirButton("data_visu_browse_area", "  Browse...  ", "Upload",)
                                                  ),
                                                  column(6,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         textInput("data_visu_area","Select folder to areas input",width='700px')
                                                  ),
                                                ),
                                                br(),
                                                br(),
                                                fluidRow(
                                                  column(1,
                                                         br(),
                                                         shinyDirButton("elt_browse_area", "  Browse...  ", "Upload",)
                                                  ),
                                                  column(6,
                                                         #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                         textInput("data_visu_elt","Select folder to ELTs inputs",width='700px')
                                                  ),
                                                ),
                                                br(),
                                                br(),
                                                
                                                fluidRow(
                                                  column(5,
                                                         fileInput("visu_weight_ref", "Select weight referential [Optional]",
                                                                   multiple = FALSE,
                                                                   width = '700px',
                                                                   accept = c("text/csv",".xlsx",".xls", "text/comma-separated-values,text/plain",".csv")
                                                         ),
                                                  ),
                                                ),
                                                
                                                fluidRow(
                                                  column(5,),
                                                  column(2, 
                                                         actionButton("data_visu_button", "Run data visualisation",style='width:180px; border-radius:15px;font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'),
                                                  ),
                                                ),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                br(),
                                                style="border-radius:15px;border: solid;border-width:4px;color:rgb(62, 63, 58);background-color: rgb(248, 245, 240);padding:15px;box-sizing: border-box;",
                                              ),
                                            ), 
                                            #END MAINPANEL
                                          ) 
                                          #END SLIDEBARLAYOUT
                                        ), 
                                        #END COLUMN
                                        #FIG 1
                                      ),    
                                      
                                      hr(),
                                      br(),
                                      br(),
                                      
                             ),
                             #END TAB DATA VISU
                             
                             
                             #8------------------------------------------------------------TAB Supp format-----------------------------------------------------------------------------------------------------
                             #Creation first tab "Supp format" 
                             tabPanel("Define Format", value = "tab_suppf",
                                      #TITLE
                                      fluidRow(column(2,),
                                               column(
                                                 h4(p(strong("Define Format ",style="color:white;text-align:justify;text-align:center")),
                                                    width=8,style="border-radius: 10px;text-align:center"),
                                                 width=8,style="background-color:rgb(50, 93, 136);border-radius: 10px;text-align:center")
                                      ),
                                      
                                      br(),br(),br(),
                                      
                                      fluidRow(
                                        column(2,),
                                        column(8,
                                               br(),
                                               fluidRow(
                                                 fluidRow(
                                                   column(4,),
                                                   column(4,p(strong("Define Format for supplementation"), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;")),
                                                 ),
                                                 
                                                 fluidRow(
                                                   column(6,
                                                          selectInput("suppf_format", "Select the csv input format", choices = sort(c("English (comma separator and dot decimal)"="English","French (semicolon separator and comma decimal)"="French","German (semicolon separator and dot decimal)"="German")),width="500px"),
                                                   ),
                                                   column(6,
                                                          textInput("suppf_correlation","Input correlation factor between Property and Non-Property parts",0.75,width='500px')
                                                   ),
                                                 ),
                                                 
                                                 br(),
                                                 
                                                 fluidRow(
                                                   column(1,
                                                          br(),
                                                          shinyDirButton("suppf_browse", "  Browse...  ", "Upload",)
                                                   ),
                                                   column(5,
                                                          #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                          textInput("suppf_supp_folder","Select folder for supplementation",width='500px')
                                                   ),
                                                   column(1,
                                                   ),
                                                   column(5,
                                                          br(),
                                                          #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                                          actionButton("suppf_button", "Run for next step",style='width:250px; border-radius:15px;font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'),
                                                   ),
                                                 ),
                                                 
                                                 br(),
                                                 br(),
                                                 
                                                 style="border-radius:15px;border: solid;border-width:4px;color:rgb(62, 63, 58);background-color: rgb(248, 245, 240);padding:15px;box-sizing: border-box;",
                                               ),
                                        ),
                                      ),
                                  
                             ),
                             #END TAB Define format
                             
                             #9------------------------------------------------------------TAB Supp parameter-----------------------------------------------------------------------------------------------------
                             #Creation first tab "Supp format" 
                             tabPanel(uiOutput("tab_supp_name"), value = "tab_suppp",
                                      #TITLE
                                      fluidRow(column(2,),
                                               column(
                                                 h4(p(strong("Fitted model",style="color:white;text-align:justify;text-align:center")),
                                                    width=8,style="border-radius: 10px;text-align:center"),
                                                 width=8,style="background-color:rgb(50, 93, 136);border-radius: 10px;text-align:center")
                                      ),
                                      
                                      br(),br(),br(),
                                      
                                      fluidRow(
                                        column(2,),
                                        column(8,
                                               fluidRow(
                                                 column(4,),
                                                 column(4,p(strong(uiOutput("tilte_supp_tab",inline=T)), style="text-align:justify;color:white;background-color:rgb(50, 93, 136);padding:15px;border-radius:10px;text-align:center;")),
                                               ),
                                        ),
                                      ),
                                      
                                      fluidRow(
                                        br(),
                                        br(),
                                        fluidRow(
                                          column(5,
                                                 radioButtons("suppp_distribution",uiOutput("name_supp_distribution"),choices = c("1/ NB - Lognormale","2/ NB - Weibull","3/ NB - Generalized Pareto","4/ NB - Pareto Right Truncated"))
                                          ),
                                          column(1,),
                                          column(5,
                                                 tableOutput("distribution_table")
                                          ),
                                        ),
                                        
                                        fluidRow(
                                          column(5,
                                                 tableOutput("lob_table")
                                          ),
                                          column(1,),
                                          column(5,
                                                 br(),
                                                 uiOutput('supp_fitted_model')
                                                #to get a text input from the user. There is an id, a text to describe the entry and a style specification(optionnal)
                                          ),
                                          
                                        ),
                                        
                                        fluidRow(
                                          column(2,
                                                 actionButton("suppp_button", "Run for next step",style='width:250px; border-radius:15px;font-size:100%;background-color:rgb(62, 63, 58);box-shadow: 0px 0px 2px 2px rgb(0,0,0)'),
          
                                          ),
                                 
                                        ),
                                        
                                        fluidRow(
                                          br(),
                                          br(),
                                          br(),
                                          br(),
                                          br(),
                                          br(),
                                          br(),
                                          br(),
                                          br(),
                                          br(),
                                          br(),
                                          br(),
                                          br(),
                                          br(),
                                          br(),
                                          tags$hr(style="border-color: rgb(62, 63, 58);"),
                                        ),
                                        
                                        style="border-radius:15px;border: solid;border-width:4px;color:rgb(62, 63, 58);background-color: rgb(248, 245, 240);padding:15px;box-sizing: border-box;",
                                        
                                      ),
                                      
                             )
                             #END TAB Define format
                             
                             #10-------------------------------------------------------------REST OF THE PARANTHESES----------------------------------------------------------------------------------------------------------------
                             
                  )
                  #END NAVBARPAGE
)
#END TITLEPANEL

#)#END SHINYUI

