#!/usr/bin/env python3
"""Catalogue of the test cases of the command line TC tool.

Usage: python tests/cases.py
Writes tests/catalogue.csv (one row per case) and tests/cases/<ID>.csv (the parameter
file of each case). Run it again after changing this file.

Each case runs one step. Mode:
  parity    the case is run by the command line runner AND by the original Shiny server
            (tests/run_shiny_reference.R), then compared: same end (success, or the same
            error), and every output file identical or equal (tests/compare_outputs.R,
            tests/compare_html_widgets.py). This is the proof that removing the interface
            changed nothing.
  hl_error  command line only (checks that do not exist in Shiny): the run must stop
            before writing anything, with the expected message.
  hl_ok     command line only: the run must end without error.
  check     regular expression that must appear in the console or log of the command line
            run (the expected behaviour, e.g. a known bug kept as it is).

Tokens in the parameter values, replaced by tests/run_cases.py:
  {IN}      the test input folder (o_r_terrorism_shiny_deletion/inputs)
  {OUT}     the output folder of the run (one per case and per side)
  {RUN:ID}  the command line run folder of case ID (for chained cases)
  {TOOL}    this repository
"""
import csv
from pathlib import Path

HERE = Path(__file__).resolve().parent

# ------------------------------------------------------------ base runs ----
COMMON = {"output_folder": "{OUT}", "entity_name": "CHE", "currency": "CHF"}
TE = dict(COMMON, peril="Terrorism")
CF = dict(COMMON, peril="Conflagration")

IMP_TE = dict(TE, exposure_folder="{IN}/terrorism/ofiles")
IMP_GAS = dict(CF, exposure_folder="{IN}/conflagration_industrial/ofiles_subset_v2", conflagration_peril="Gaz leak")
IMP_IND = dict(CF, exposure_folder="{IN}/conflagration_industrial/ofiles_subset_v2", conflagration_peril="Industrial site failure")
IMP_TE_CUSTOM2 = dict(IMP_TE, mapping_mode="custom", site_file_split="500", import_output_folder="{RUN:IMP-12}")

ELT_TE = dict(TE, mapped_exposure_folder="{IN}/frozen/exposure_te", area_folder="{IN}/terrorism/areas")
ELT_GENEVA = dict(ELT_TE, area_folder="{IN}/cases/areas_te_geneva_only/areas")
ELT_GAS = dict(CF, mapped_exposure_folder="{IN}/frozen/exposure_cf_gas", area_folder="{IN}/conflagration_gas_leak/areas",
               conflagration_peril="Gaz leak")
ELT_IND = dict(CF, mapped_exposure_folder="{IN}/frozen/exposure_cf_industrial", area_folder="{IN}/frozen/industrial_sites_areas",
               conflagration_peril="Industrial site failure")

YELT_TE = dict(TE, elt_folder="{IN}/frozen/elt_te", area_folder="{IN}/terrorism/areas",
               hazard_folder="{IN}/terrorism/hazard_FAKE",
               mapping_clymene_file="{IN}/terrorism/mapping/Mapping_Clymene_STECLoB.csv",
               yelt_trials="50000", weighting="1", interpolation="linear")
YELT_GAS = dict(CF, elt_folder="{IN}/frozen/elt_cf_gas", area_folder="{IN}/conflagration_gas_leak/areas",
                hazard_folder="{IN}/conflagration_gas_leak/hazard_FAKE",
                mapping_clymene_file="{IN}/conflagration_mapping/Mapping_Clymene_STECLoB.csv",
                yelt_trials="50000", weighting="0", interpolation="linear")
YELT_IND = dict(YELT_GAS, elt_folder="{IN}/frozen/elt_cf_industrial", area_folder="{IN}/conflagration_industrial/areas",
                hazard_folder="{IN}/conflagration_industrial/hazard_FAKE")
SUPP_FIT = dict(YELT_TE, mapping_clymene_file="{IN}/terrorism/mapping_supp_fit/Mapping_Clymene_STECLoB.csv",
                run_supplementation="TRUE", supplementation_folder="{IN}/supplementation_FAKE_fit",
                supplementation_format="English", supplementation_correlation="0.75",
                supplementation_distributions="{IN}/supplementation_FAKE_fit_distributions.csv")
SUPP_CUSTOM = dict(YELT_TE, mapping_clymene_file="{IN}/terrorism/mapping_supp_custom/Mapping_Clymene_STECLoB.csv",
                   run_supplementation="TRUE", supplementation_folder="{IN}/supplementation_FAKE_custom",
                   supplementation_format="English", supplementation_correlation="0.75")

VIS_TE = dict(TE, visualise_exposure="TRUE", visualise_elt="TRUE", visualise_weighted_maps="TRUE",
              mapped_exposure_folder="{IN}/frozen/exposure_te", area_folder="{IN}/terrorism/areas",
              elt_folder="{IN}/frozen/elt_te")

C = "{IN}/cases"
TIMESTAMPED = r"Custom Distribution-|Severity_Supp_"   # supplementation file named after the run time

CASES = []


def case(id, step, peril, title, objective, source, expected, params, mode="parity", check="",
         allowed="", needs="", night=False, group=""):
    CASES.append(dict(id=id, group=group or id.split("-")[0], step=step, peril=peril, title=title,
                      objective=objective, source=source, expected=expected, mode=mode, check=check,
                      allowed=allowed, needs=needs, night="yes" if night else "no", params=params))


# ================================================================= IMPORT ===
case("IMP-01", "import", "TE", "Terrorism import, default mapping",
     "Default one-pass import of the TE exposure", "server.R icd_button + load_mapped_data_button",
     "same RData and reports as Shiny", IMP_TE)
case("IMP-02", "import", "CF gas", "Gas leak import, default mapping",
     "Default import for the gas leak peril", "server.R icd_button",
     "same RData and reports as Shiny", IMP_GAS)
case("IMP-03", "import", "CF industrial", "Industrial import, default mapping",
     "Default import for industrial site failure: Seveso 2 sites extracted as areas", "server.R icd_button",
     "same RData, same Industrial_sites_areas (58 sites)", IMP_IND)
case("IMP-04", "import", "TE", "Notus cube",
     "Net exposure of the XL sites read from a Notus cube", "icd/1 - load_exposure_data_1.R; KNOWN_ISSUES MOD-01",
     "same RData as Shiny", dict(IMP_TE, notus_cube="{IN}/terrorism/notus_FAKE/Notus_cube_FAKE.csv"))
case("IMP-05", "import", "TE", "Notus cube with half of the sites",
     "Sites missing from the cube", "KNOWN_ISSUES IMP-15",
     "same RData as Shiny (missing sites dropped without warning)",
     dict(IMP_TE, notus_cube=f"{C}/notus_half_sites/Notus_cube.csv"))
case("IMP-06", "import", "TE", "Notus cube with zero net exposure",
     "Net exposure 0 for every site", "icd/1 - load_exposure_data_1.R",
     "same RData as Shiny", dict(IMP_TE, notus_cube=f"{C}/notus_net_zero/Notus_cube.csv"))
case("IMP-07", "import", "TE", "Clymene peril iso2 forced",
     "Terrorism exposure read with the conflagration Clymene peril code", "ui.R icd_iso2_clymene",
     "same behaviour as Shiny", dict(IMP_TE, clymene_peril_iso2="CF"))
case("IMP-08", "import", "TE", "Mapping files split in several files",
     "site_file_split smaller than the number of sites (3 files)", "icd/1 - load_exposure_data_1.R",
     "same RData as Shiny", dict(IMP_TE, site_file_split="500"))
case("IMP-09", "import", "TE", "Number of sites an exact multiple of site_file_split",
     "Known bug: last file with an empty row", "KNOWN_ISSUES IMP-01",
     "both stop with 'Mapping uncomplete'", dict(IMP_TE, site_file_split="1103"), check="Mapping uncomplete")
case("IMP-10", "import", "CF industrial", "No Seveso 2 site above the threshold",
     "Industrial import when no site is extracted", "KNOWN_ISSUES IMP-11",
     "both stop ('site_list_df' not found, KNOWN_ISSUES IMP-11)", dict(IMP_IND, industrial_extraction_threshold="1e12"))
case("IMP-11", "import", "CF industrial", "Low extraction threshold",
     "More industrial sites extracted (threshold 1e6)", "icd/1 - load_exposure_data_1.R",
     "same RData and areas as Shiny", dict(IMP_IND, industrial_extraction_threshold="1000000"))
case("IMP-12", "import", "TE", "Custom mapping, pass 1",
     "Pass 1 writes the mapping files and stops", "run_import.R (no Shiny equivalent: Shiny waits for a click)",
     "mapping files written, pass-1 state saved, next steps shown", dict(IMP_TE, mapping_mode="custom", site_file_split="500"),
     mode="hl_ok", check="pass 1 done")
case("IMP-13", "import", "TE", "Custom mapping, pass 2",
     "RData built from edited mapping files", "server.R load_mapped_data_button after editing",
     "same RData as Shiny with the same edited files",
     dict(IMP_TE_CUSTOM2, mapping_folder="{IN}/terrorism/mapping_custom_edited"), needs="IMP-12")
case("IMP-14", "import", "TE", "Custom mapping: new segment",
     "50 sites moved to the segment 'Commercial'", "icd/1 - load_mapped_data.R",
     "same RData as Shiny", dict(IMP_TE_CUSTOM2, mapping_folder=f"{C}/mapping_custom_new_segment/mapping"), needs="IMP-12")
case("IMP-15", "import", "TE", "Custom mapping: multisite",
     "30 sites flagged MULTISITE = TRUE", "icd/1 - load_mapped_data.R",
     "same RData as Shiny", dict(IMP_TE_CUSTOM2, mapping_folder=f"{C}/mapping_custom_multisite/mapping"), needs="IMP-12")
case("IMP-16", "import", "TE", "Custom mapping: spaces and underscores",
     "SEGMENT and STEC_LOB cleaned by the tool", "KNOWN_ISSUES IMP-05",
     "same RData as Shiny", dict(IMP_TE_CUSTOM2, mapping_folder=f"{C}/mapping_custom_spaces/mapping"), needs="IMP-12")
case("IMP-17", "import", "TE", "Custom mapping: empty STEC_LOB",
     "One empty STEC_LOB cell", "KNOWN_ISSUES IMP-02",
     "both stop with 'Mapping uncomplete'", dict(IMP_TE_CUSTOM2, mapping_folder=f"{C}/mapping_custom_blank_stec/mapping"),
     needs="IMP-12", check="Mapping uncomplete")
case("IMP-18", "import", "TE", "Custom mapping: site removed",
     "One site removed from the mapping files", "KNOWN_ISSUES IMP-03",
     "same RData as Shiny (site dropped without warning)",
     dict(IMP_TE_CUSTOM2, mapping_folder=f"{C}/mapping_custom_dropped_site/mapping"), needs="IMP-12")
case("IMP-19", "import", "TE", "Custom mapping: site duplicated",
     "One site written twice", "KNOWN_ISSUES IMP-04",
     "same RData as Shiny (site counted twice)",
     dict(IMP_TE_CUSTOM2, mapping_folder=f"{C}/mapping_custom_duplicated_site/mapping"), needs="IMP-12")
case("IMP-20", "import", "TE", "Custom mapping saved by Excel (French)",
     "Mapping files saved as 'CSV (point-virgule)': ';', Windows line endings, Windows-1252, VRAI/FAUX",
     "icd/1 - load_mapped_data.R (fread); entities edit the files in Excel on Windows",
     "same behaviour as Shiny",
     dict(IMP_TE_CUSTOM2, mapping_folder=f"{C}/mapping_custom_excel_fr/mapping"), needs="IMP-12")
case("IMP-21", "import", "TE", "Custom mapping saved by Excel (French, CSV UTF-8)",
     "Same as IMP-20 with UTF-8 and a byte order mark",
     "icd/1 - load_mapped_data.R (fread); entities edit the files in Excel on Windows",
     "same behaviour as Shiny",
     dict(IMP_TE_CUSTOM2, mapping_folder=f"{C}/mapping_custom_excel_fr_utf8/mapping"), needs="IMP-12")
case("IMP-22", "import", "TE", "Multisite flags saved by Excel (French)",
     "IMP-15 (30 multisite sites) saved by Excel: TRUE becomes VRAI",
     "elt/2 - vulnerability_property.R (MULTISITE==TRUE)",
     "same behaviour as Shiny; MULTISITE read as text, so no site is treated as multisite (KNOWN_ISSUES IMP-19)",
     dict(IMP_TE_CUSTOM2, mapping_folder=f"{C}/mapping_custom_excel_fr_multisite/mapping"), needs="IMP-12")

# ==================================================================== ELT ===
case("ELT-01", "elt", "TE", "Terrorism ELT, 3 areas",
     "Base ELT (Bern, Geneva, Zurich, 12 TNT)", "server.R elt_button", "same ELTs as Shiny", ELT_TE, night=True)
case("ELT-02", "elt", "CF gas", "Gas leak ELT, 3 areas", "Base gas leak ELT", "server.R elt_button",
     "same ELTs as Shiny", ELT_GAS, night=True)
case("ELT-03", "elt", "CF industrial", "Industrial ELT, 58 sites", "Base industrial ELT", "server.R elt_button",
     "same ELTs as Shiny", ELT_IND, night=True)
for i, t in enumerate(["as FY20", "8", "25", "50", "100", "Unknown"]):
    case(f"ELT-{4 + i:02d}", "elt", "TE", f"Tonnage resolution {t}", f"Number of TNT charges per point: {t}",
         "ui.R elt_number_tonnage",
         "both stop ('length.out', KNOWN_ISSUES ELT-04)" if t == "Unknown" else "same ELT as Shiny",
         dict(ELT_GENEVA, tonnage_resolution=t), night=True)
case("ELT-10", "elt", "TE", "DR threshold 0.5", "Total destruction from a damage ratio of 0.5", "ui.R elt_dr_treshold",
     "same ELT as Shiny", dict(ELT_GENEVA, dr_threshold="0.5"), night=True)
case("ELT-11", "elt", "TE", "DR threshold 1", "No forced total destruction", "ui.R elt_dr_treshold",
     "same ELT as Shiny", dict(ELT_GENEVA, dr_threshold="1"), night=True)
case("ELT-12", "elt", "TE", "Area grid 100 m", "Finer grid", "ui.R elt_area_grid",
     "same ELT as Shiny", dict(ELT_GENEVA, area_grid_resolution="100"), night=True)
case("ELT-13", "elt", "TE", "Area grid 400 m", "Coarser grid", "ui.R elt_area_grid",
     "same ELT as Shiny", dict(ELT_GENEVA, area_grid_resolution="400"), night=True)
case("ELT-14", "elt", "TE", "One thread, small jobs", "Parallel settings (1 core, 10 points per job)",
     "ui.R elt_multithread, elt_eachthread", "same ELT as Shiny (and as ELT-01 for Geneva)",
     dict(ELT_GENEVA, threads="1", job_size="10"), night=True)
case("ELT-15", "elt", "TE", "Area with a single point", "Area file with one point", "elt/2 - vulnerability_property.R",
     "same behaviour as Shiny", dict(ELT_TE, area_folder=f"{C}/areas_te_single_point/areas"), night=True)
case("ELT-16", "elt", "TE", "Area without exposure", "No site within the impact radius", "elt/2 - vulnerability_property.R",
     "same behaviour as Shiny (zero losses)", dict(ELT_TE, area_folder=f"{C}/areas_te_no_exposure/areas"), night=True)
case("ELT-17", "elt", "TE", "Area profiles in the area file", "Points with the profiles High and NoCloseSite",
     "elt/2 - retreatement_elt_first.R", "same ELT as Shiny (profiles copied in the ELT)",
     dict(ELT_TE, area_folder=f"{C}/areas_te_geneva_profiles/areas"), night=True)
case("ELT-18", "elt", "CF gas", "Gas leak ELT, Geneva", "Gas leak on one area", "server.R elt_button",
     "same ELT as Shiny", dict(ELT_GAS, area_folder=f"{C}/areas_cf_gas_geneva_only/areas"), night=True)
case("ELT-19", "elt", "CF industrial", "Industrial ELT, other site surface and grid",
     "Site surface 100, grid 20, on 5 sites", "ui.R elt_indus_surface, elt_indus_grid", "same ELT as Shiny",
     dict(ELT_IND, area_folder=f"{C}/areas_cf_industrial_subset/areas", industrial_site_surface="100",
          industrial_grid_resolution="20"), night=True)
case("ELT-20", "elt", "TE", "ELT from a custom mapping with a new segment",
     "Exposure of IMP-14 (segment Commercial)", "elt/2 - vulnerability_property.R",
     "same ELT as Shiny, with Commercial loss columns",
     dict(ELT_GENEVA, mapped_exposure_folder="{RUN:IMP-14}/Inputs/Exposures"), needs="IMP-14", night=True)

# =================================================================== YELT ===
Y = "YLT"
case("YLT-01", "yelt", "TE", "Terrorism YELT, predefined weights", "Base TE YELT (weighting 1, linear)",
     "server.R yelt_button", "same catfiles and reports as Shiny", YELT_TE)
case("YLT-02", "yelt", "TE", "Equiprobable weights", "weighting 0", "yelt/3 - yelt_generation.R",
     "same outputs as Shiny", dict(YELT_TE, weighting="0"))
case("YLT-03", "yelt", "TE", "Spline interpolation", "interpolation spline", "yelt/3 - yelt_functions.R",
     "same outputs as Shiny", dict(YELT_TE, interpolation="spline"))
case("YLT-04", "yelt", "TE", "x_log_linear interpolation", "interpolation x_log_linear", "KNOWN_ISSUES YELT-15",
     "same outputs as Shiny", dict(YELT_TE, interpolation="x_log_linear"))
case("YLT-05", "yelt", "TE", "Poisson frequency", "mean = var (Poisson instead of negative binomial)",
     "yelt/3 -load_hazard_generators.R", "same outputs as Shiny",
     dict(YELT_TE, hazard_folder=f"{C}/hazard_te_poisson/hazard"))
case("YLT-06", "yelt", "TE", "High frequency", "Mean 2 events a year", "yelt/3 - yelt_functions.R",
     "same outputs as Shiny", dict(YELT_TE, hazard_folder=f"{C}/hazard_te_high_frequency/hazard"))
case("YLT-07", "yelt", "TE", "Zero frequency", "No event simulated", "yelt/3 - yelt_functions.R",
     "both stop ('Freq' not found, KNOWN_ISSUES YELT-16)", dict(YELT_TE, hazard_folder=f"{C}/hazard_te_zero_frequency/hazard"))
case("YLT-08", "yelt", "TE", "Uniform severity only", "Weight 1 on the uniform part", "start/0 - inialization_variable.R r_sev",
     "same outputs as Shiny", dict(YELT_TE, hazard_folder=f"{C}/hazard_te_uniform_only/hazard"))
case("YLT-09", "yelt", "TE", "GPD severity only", "Weight 1 on the GPD part", "start/0 - inialization_variable.R r_sev",
     "same outputs as Shiny", dict(YELT_TE, hazard_folder=f"{C}/hazard_te_gpd_only/hazard"))
case("YLT-10", "yelt", "TE", "Severity cap above the ELT", "TNT up to 100 000 kg, ELT up to 20 001 kg",
     "yelt/3 - yelt_functions.R (interpolation outside the ELT)", "both stop ('column(s) not found: NA', KNOWN_ISSUES YELT-17)",
     dict(YELT_TE, hazard_folder=f"{C}/hazard_te_cap_above_elt/hazard"))
case("YLT-11", "yelt", "TE", "Severity floor 100 kg", "TNT drawn above 100 kg", "ui.R yelt_severity_floor",
     "same outputs as Shiny", dict(YELT_TE, severity_floor="100"))
case("YLT-12", "yelt", "TE", "Severity floor above the cap", "Floor 50 000 kg, cap 20 001 kg", "yelt/3 - yelt_functions.R",
     "both stop ('column(s) not found: NA', KNOWN_ISSUES YELT-17)", dict(YELT_TE, severity_floor="50000"))
case("YLT-13", "yelt", "TE", "Two RunIDs", "Two allocation rows: two YELT programs", "yelt/3 - yelt_generation.R",
     "same outputs as Shiny (two catfile sets)", dict(YELT_TE, area_folder=f"{C}/areas_te_two_runids/areas"))
case("YLT-14", "yelt", "TE", "Two macro zones", "Geneva in a second frequency zone (FRA)", "yelt/3 - yelt_functions.R",
     "same outputs as Shiny", dict(YELT_TE, area_folder=f"{C}/areas_te_two_zones/areas",
                                   hazard_folder=f"{C}/hazard_te_two_zones/hazard"))
case("YLT-15", "yelt", "TE", "Two severity types", "Geneva with its own severity", "yelt/3 - yelt_functions.R",
     "same outputs as Shiny", dict(YELT_TE, area_folder=f"{C}/areas_te_two_sevtypes/areas",
                                   hazard_folder=f"{C}/hazard_te_two_sevtypes/hazard"))
case("YLT-16", "yelt", "TE", "Area with a zero weight", "Bern never hit", "yelt/3 - yelt_generation.R",
     "same outputs as Shiny", dict(YELT_TE, area_folder=f"{C}/areas_te_zero_weight/areas"))
case("YLT-17", "yelt", "TE", "Allocation weights below 1", "Weights summing to 0.6", "yelt/3 - yelt_generation.R",
     "same behaviour as Shiny", dict(YELT_TE, area_folder=f"{C}/areas_te_weights_below_one/areas"))
case("YLT-18", "yelt", "TE", "Macro zone without frequency file", "Zone XXX in the allocation", "yelt/3 - yelt_functions.R",
     "both stop ('argument is of length zero', KNOWN_ISSUES YELT-18)", dict(YELT_TE, area_folder=f"{C}/areas_te_unknown_zone/areas"))
case("YLT-19", "yelt", "TE", "Area without ELT", "Lausanne in the allocation, no ELT", "yelt/3 - yelt_functions.R",
     "both stop ('argument is of length zero', KNOWN_ISSUES YELT-18)", dict(YELT_TE, area_folder=f"{C}/areas_te_unknown_area/areas"))
case("YLT-20", "yelt", "TE", "Area name not in the OSM referential", "Geneva renamed AreaOne, weighting 1",
     "yelt/3 - yelt_generation.R (cities_referential)", "both stop ('get1index', KNOWN_ISSUES YELT-19)",
     dict(YELT_TE, area_folder=f"{C}/areas_te_not_osm/areas", elt_folder=f"{C}/elt_te_not_osm/elt"))
case("YLT-21", "yelt", "TE", "High profile in the ELT", "10 Geneva points High: TNT floor 100 kg with weighting 1",
     "KNOWN_ISSUES YELT-14, DEC-02", "same outputs as Shiny", dict(YELT_TE, elt_folder=f"{C}/elt_te_profile_high/elt"))
case("YLT-22", "yelt", "TE", "Custom weight referential", "Airports weight 0.5 in Western Europe", "ui.R yelt_weight_ref",
     "same outputs as Shiny", dict(YELT_TE, weight_referential_file=f"{C}/weights_te_custom/WEIGHTS_DISTRIBUTION_FAKE.xlsx"))
case("YLT-23", "yelt", "TE", "Two segments", "Engineering LoBs in their own segment", "yelt/3 - report_downsizing.R",
     "same outputs as Shiny (one catfile per segment)",
     dict(YELT_TE, elt_folder=f"{C}/elt_te_two_segments/elt", mapping_clymene_file=f"{C}/elt_te_two_segments/Mapping_Clymene_STECLoB.csv"))
case("YLT-24", "yelt", "TE", "LoB missing from one ELT", "One loss column missing in Bern", "yelt/3 - retreatement_yelt_first.R",
     "both stop ('inconsistent' columns, KNOWN_ISSUES YELT-20)", dict(YELT_TE, elt_folder=f"{C}/elt_te_lob_missing_in_one_area/elt"))
case("YLT-25", "yelt", "TE", "Mapping LoB not in the ELT", "Extra row in the Clymene mapping", "KNOWN_ISSUES YELT-01",
     "both stop ('.SDcols are not column names')",
     dict(YELT_TE, mapping_clymene_file=f"{C}/mapping_te_lob_not_in_elt/Mapping_Clymene_STECLoB.csv"), check="SDcols")
case("YLT-26", "yelt", "TE", "ELT LoB not mapped", "A LoB of the ELT missing from the mapping", "yelt/3 - report_downsizing.R",
     "same outputs as Shiny: message 'LoB mapping is not valid' but the run goes on, LoB left out (KNOWN_ISSUES YELT-25)",
     dict(YELT_TE, mapping_clymene_file=f"{C}/mapping_te_elt_lob_not_mapped/Mapping_Clymene_STECLoB.csv"))
case("YLT-27", "yelt", "TE", "Two keys mapped to one catfile LoB", "GS mapped to US", "yelt/3 - report_downsizing.R",
     "same outputs as Shiny", dict(YELT_TE, mapping_clymene_file=f"{C}/mapping_te_two_keys_one_lob/Mapping_Clymene_STECLoB.csv"))
case("YLT-28", "yelt", "TE", "Adjustment factors", "PGF 0.1, PEA 0.05, DQR 0.02", "ui.R yelt_pgf, yelt_pea, yelt_drq",
     "same outputs as Shiny", dict(YELT_TE, pgf="0.1", pea="0.05", dqr="0.02"))
case("YLT-29", "yelt", "TE", "Materiality threshold 0", "Every loss kept", "ui.R yelt_simulated_losses",
     "same outputs as Shiny", dict(YELT_TE, loss_materiality_threshold="0"))
case("YLT-30", "yelt", "TE", "Very high materiality threshold", "Every loss neglected (1e12)", "ui.R yelt_simulated_losses",
     "same behaviour as Shiny", dict(YELT_TE, loss_materiality_threshold="1e12"))
case("YLT-31", "yelt", "TE", "Miss factor correlation without supplementation", "mf_correlation 0.5",
     "ui.R yelt_correl_miss_factors", "same outputs as Shiny", dict(YELT_TE, mf_correlation="0.5"))
case("YLT-32", "yelt", "TE", "First event ID", "start_event_id 1000", "ui.R event_id_start",
     "same outputs as Shiny", dict(YELT_TE, start_event_id="1000"))
case("YLT-33", "yelt", "TE", "Full-size YELT saved", "save_full_yelt TRUE", "ui.R yelt_save_full",
     "same outputs as Shiny", dict(YELT_TE, save_full_yelt="TRUE"))
case("YLT-34", "yelt", "TE", "Number of years not round", "12 345 years", "yelt/3 - report_downsizing.R",
     "both stop ('invalid times value', KNOWN_ISSUES YELT-21)", dict(YELT_TE, yelt_trials="12345"))
case("YLT-35", "yelt", "TE", "Small number of years", "1 000 years", "yelt/3 - report_downsizing.R",
     "both stop ('invalid times value', KNOWN_ISSUES YELT-21)", dict(YELT_TE, yelt_trials="1000"))
case("YLT-36", "yelt", "TE", "Production number of years", "500 000 years (default)", "ui.R yelt_number_trial",
     "same outputs as Shiny", dict(YELT_TE, yelt_trials="500000"))
for i, (folder, label) in enumerate([("areas_profiles_FAKE", "GRM column order"),
                                     ("areas_profiles_highrisk_FAKE", "GRM order, profile Highrisk"),
                                     ("areas_profiles_reordered_FAKE", "column order expected by the code"),
                                     ("areas_profiles_reordered_highrisk_FAKE", "expected order, profile Highrisk")]):
    case(f"YLT-{37 + i}", "yelt", "TE", f"Weighting 2, {label}", "Update ELT weights from the area profiles",
         "KNOWN_ISSUES YELT-11, YELT-12", "both stop (weighting 2 unusable)",
         dict(YELT_TE, weighting="2", area_folder="{IN}/terrorism/" + folder), check="Error")
case("YLT-41", "yelt", "CF gas", "Gas leak YELT", "Base gas leak YELT (weighting 0)", "server.R yelt_button",
     "same outputs as Shiny", YELT_GAS)
case("YLT-42", "yelt", "CF gas", "Gas leak with weighting 1", "Predefined weights outside Terrorism", "yelt/3 - yelt_generation.R",
     "same outputs as Shiny", dict(YELT_GAS, weighting="1"))
case("YLT-43", "yelt", "CF gas", "Gas leak with spline interpolation", "interpolation spline", "yelt/3 - yelt_functions.R",
     "same outputs as Shiny", dict(YELT_GAS, interpolation="spline"))
case("YLT-44", "yelt", "CF gas", "Gas leak with two macro zones", "Identity frequency correlation of conflagration",
     "yelt/3 - yelt_functions.R", "same outputs as Shiny",
     dict(YELT_GAS, area_folder=f"{C}/areas_cf_gas_two_zones/areas", hazard_folder=f"{C}/hazard_cf_gas_two_zones/hazard"))
case("YLT-45", "yelt", "CF industrial", "Industrial YELT", "Base industrial YELT (SevXX renamed)", "server.R yelt_button",
     "same outputs as Shiny", YELT_IND)
case("YLT-46", "yelt", "CF industrial", "Industrial YELT, SevXX not renamed", "Allocation as written by the import",
     "USER_GUIDE section 4", "both stop ('Non-numeric argument', KNOWN_ISSUES YELT-22)", dict(YELT_IND, area_folder="{IN}/frozen/industrial_sites_areas"))

# ======================================================== SUPPLEMENTATION ===
case("SUP-01", "yelt", "TE", "Fitted LoBs", "2 fitted LoBs, Weibull and Pareto RT", "server.R suppf_button, suppp_button",
     "same outputs as Shiny", SUPP_FIT, allowed=TIMESTAMPED)
for i, (name, label) in enumerate([("lognormale", "Lognormale"), ("generalized_pareto", "Generalized Pareto"),
                                   ("weibull", "Weibull"), ("pareto_right_truncated", "Pareto Right Truncated")]):
    case(f"SUP-{2 + i:02d}", "yelt", "TE", f"Fitted LoBs, {label}", f"Both LoBs with the distribution {label}",
         "ui.R suppp_distribution", "same outputs as Shiny",
         dict(SUPP_FIT, supplementation_distributions=f"{C}/supp_dist_{name}/distributions.csv"), allowed=TIMESTAMPED)
case("SUP-06", "yelt", "TE", "French CSV format", "Inputs with ';' and decimal ','", "ui.R suppf_format",
     "same outputs as Shiny", dict(SUPP_FIT, supplementation_folder=f"{C}/supp_fit_french/supp", supplementation_format="French"),
     allowed=TIMESTAMPED)
case("SUP-07", "yelt", "TE", "German CSV format", "Inputs with ';' and decimal '.'", "ui.R suppf_format",
     "same outputs as Shiny", dict(SUPP_FIT, supplementation_folder=f"{C}/supp_fit_german/supp", supplementation_format="German"),
     allowed=TIMESTAMPED)
case("SUP-08", "yelt", "TE", "Property / non-property correlation 0", "supplementation_correlation 0",
     "ui.R suppf_correlation", "same outputs as Shiny", dict(SUPP_FIT, supplementation_correlation="0"), allowed=TIMESTAMPED)
case("SUP-09", "yelt", "TE", "Property / non-property correlation 1", "supplementation_correlation 1",
     "ui.R suppf_correlation", "both stop ('not positive semi definite', KNOWN_ISSUES YELT-23)", dict(SUPP_FIT, supplementation_correlation="1"), allowed=TIMESTAMPED)
case("SUP-10", "yelt", "TE", "No miss factor", "Miss factors 0", "supplementation/3 - random_loss_generator.R",
     "same outputs as Shiny", dict(SUPP_FIT, supplementation_folder=f"{C}/supp_fit_no_miss_factor/supp"), allowed=TIMESTAMPED)
case("SUP-11", "yelt", "TE", "Miss factor correlation", "mf_correlation 0.5 with supplementation",
     "supplementation/3 - random_loss_generator.R", "same outputs as Shiny", dict(SUPP_FIT, mf_correlation="0.5"),
     allowed=TIMESTAMPED)
case("SUP-12", "yelt", "TE", "Scenario return periods below 1/lambda", "RP 5 to 25 years", "KNOWN_ISSUES YELT-09",
     "same behaviour as Shiny (degenerate fit)",
     dict(SUPP_FIT, supplementation_folder=f"{C}/supp_fit_rp_below_frequency/supp"), allowed=TIMESTAMPED)
case("SUP-13", "yelt", "TE", "Supplementation with two RunIDs", "Only the first RunID is fitted", "KNOWN_ISSUES YELT-07",
     "same behaviour as Shiny; the command line warns that no catfile is written",
     dict(SUPP_FIT, area_folder=f"{C}/areas_te_two_runids/areas"), check="did not reach the simulation", allowed=TIMESTAMPED)
case("SUP-14", "yelt", "TE", "Custom LoB", "1 custom LoB (Supp_Life)", "supplementation/3 - fit_custom.R",
     "same outputs as Shiny (except the file named after the run time)", SUPP_CUSTOM, allowed=TIMESTAMPED)
case("SUP-15", "yelt", "TE", "Two custom LoBs", "Supp_Life and Supp_Accident, correlated", "supplementation/3 - fit_custom.R",
     "both stop ('dimnames', KNOWN_ISSUES YELT-24)", dict(SUPP_CUSTOM, supplementation_folder=f"{C}/supp_custom_two_lobs/supp",
                                   mapping_clymene_file=f"{C}/supp_custom_two_lobs/Mapping_Clymene_STECLoB.csv"),
     allowed=TIMESTAMPED)
case("SUP-16", "yelt", "TE", "Fitted and custom LoBs mixed", "Not handled by the tool", "KNOWN_ISSUES YELT-06",
     "both stop ('subscript out of bounds')",
     dict(SUPP_FIT, supplementation_folder="{IN}/supplementation_FAKE_mixed",
          mapping_clymene_file="{IN}/terrorism/mapping_supp_mixed/Mapping_Clymene_STECLoB.csv"),
     check="subscript out of bounds", allowed=TIMESTAMPED)
case("SUP-17", "yelt", "TE", "Distribution file with the Shiny labels", "Dist given as '2/ NB - Weibull'",
     "run_yelt.R hl_read_dist_choices", "same outputs as Shiny",
     dict(SUPP_FIT, supplementation_distributions=f"{C}/supp_dist_errors/shiny_labels.csv"), allowed=TIMESTAMPED)
case("SUP-18", "yelt", "TE", "Distribution file with an extra LoB", "A LoB that is not fitted",
     "run_yelt.R", "same outputs as Shiny; the command line warns that the LoB is ignored",
     dict(SUPP_FIT, supplementation_distributions=f"{C}/supp_dist_errors/extra_lob.csv"), check="ignored", allowed=TIMESTAMPED)
for i, (f, msg, label) in enumerate([("duplicated.csv", "more than once", "LoB given twice"),
                                     ("unknown_law.csv", "Unknown distribution", "unknown distribution"),
                                     ("missing_lob.csv", "No distribution given", "fitted LoB missing"),
                                     ("wrong_columns.csv", "columns LoBName and Dist", "wrong columns")]):
    case(f"SUP-{19 + i}", "yelt", "TE", f"Distribution file: {label}", "Check of the distribution file",
         "run_yelt.R", "stops before the simulation, nothing written",
         dict(SUPP_FIT, supplementation_distributions=f"{C}/supp_dist_errors/{f}"), mode="hl_error", check=msg)
case("SUP-23", "yelt", "TE", "No distribution file", "Fitted LoBs without supplementation_distributions", "run_yelt.R",
     "stops before the simulation, nothing written",
     {k: v for k, v in SUPP_FIT.items() if k != "supplementation_distributions"}, mode="hl_error",
     check="Give their severity distribution")
case("SUP-24", "yelt", "CF gas", "Fitted LoBs on a gas leak YELT", "Supplementation of a conflagration YELT",
     "supplementation/ (peril independent)", "same outputs as Shiny",
     dict(YELT_GAS, mapping_clymene_file=f"{C}/mapping_cf_supp_fit/Mapping_Clymene_STECLoB.csv",
          **{k: SUPP_FIT[k] for k in ("run_supplementation", "supplementation_folder", "supplementation_format",
                                      "supplementation_correlation", "supplementation_distributions")}),
     allowed=TIMESTAMPED)
case("SUP-25", "yelt", "CF industrial", "Fitted LoBs on an industrial YELT", "Supplementation of a conflagration YELT",
     "supplementation/ (peril independent)", "same outputs as Shiny",
     dict(YELT_IND, mapping_clymene_file=f"{C}/mapping_cf_supp_fit/Mapping_Clymene_STECLoB.csv",
          **{k: SUPP_FIT[k] for k in ("run_supplementation", "supplementation_folder", "supplementation_format",
                                      "supplementation_correlation", "supplementation_distributions")}),
     allowed=TIMESTAMPED)
case("SUP-26", "yelt", "CF gas", "Custom LoB on a gas leak YELT", "Supplementation of a conflagration YELT",
     "supplementation/ (peril independent)", "same outputs as Shiny",
     dict(YELT_GAS, mapping_clymene_file=f"{C}/mapping_cf_supp_custom/Mapping_Clymene_STECLoB.csv",
          **{k: SUPP_CUSTOM[k] for k in ("run_supplementation", "supplementation_folder", "supplementation_format",
                                         "supplementation_correlation")}),
     allowed=TIMESTAMPED)

# ========================================================== VISUALISATION ===
case("VIS-01", "visualisation", "TE", "All Terrorism maps", "Exposure, ELT and weighted maps", "server.R data_visu_button",
     "same maps as Shiny", VIS_TE)
case("VIS-02", "visualisation", "TE", "Exposure maps only", "visualise_exposure only", "server.R data_visu_button",
     "same maps as Shiny", dict(VIS_TE, visualise_elt="FALSE", visualise_weighted_maps="FALSE"))
case("VIS-03", "visualisation", "TE", "ELT maps only", "visualise_elt only", "server.R data_visu_button",
     "same maps as Shiny", dict(VIS_TE, visualise_exposure="FALSE", visualise_weighted_maps="FALSE"))
case("VIS-04", "visualisation", "TE", "Weighted maps only", "visualise_weighted_maps only", "server.R data_visu_button",
     "same maps as Shiny", dict(VIS_TE, visualise_exposure="FALSE", visualise_elt="FALSE"))
case("VIS-05", "visualisation", "TE", "Weighted maps, custom referential", "Weight referential given", "ui.R visu_weight_ref",
     "same maps as Shiny", dict(VIS_TE, visualise_exposure="FALSE", visualise_elt="FALSE",
                                weight_referential_file=f"{C}/weights_te_custom/WEIGHTS_DISTRIBUTION_FAKE.xlsx"))
case("VIS-06", "visualisation", "CF gas", "Gas leak maps", "Exposure and ELT maps", "server.R data_visu_button",
     "same maps as Shiny", dict(CF, visualise_exposure="TRUE", visualise_elt="TRUE", visualise_weighted_maps="FALSE",
                                mapped_exposure_folder="{IN}/frozen/exposure_cf_gas", area_folder="{IN}/conflagration_gas_leak/areas",
                                elt_folder="{IN}/frozen/elt_cf_gas", elt_conflagration_type="Gaz leak"))
case("VIS-07", "visualisation", "CF industrial", "Industrial ELT maps", "ELT maps of the industrial sites",
     "server.R data_visu_button", "same maps as Shiny",
     dict(CF, visualise_exposure="FALSE", visualise_elt="TRUE", visualise_weighted_maps="FALSE",
          elt_folder="{IN}/frozen/elt_cf_industrial", elt_conflagration_type="Industrial site failure"))
case("VIS-08", "visualisation", "CF industrial", "Industrial exposure maps", "Area of one point", "KNOWN_ISSUES VIS-01",
     "both stop ('missing value where TRUE/FALSE needed')",
     dict(CF, visualise_exposure="TRUE", visualise_elt="TRUE", visualise_weighted_maps="FALSE",
          mapped_exposure_folder="{IN}/frozen/exposure_cf_industrial", area_folder="{IN}/conflagration_industrial/areas",
          elt_folder="{IN}/frozen/elt_cf_industrial", elt_conflagration_type="Industrial site failure"),
     check="missing value where TRUE/FALSE needed")
case("VIS-09", "visualisation", "CF gas", "Weighted maps asked for conflagration", "Terrorism-only option",
     "server.R data_visu_button", "same behaviour as Shiny (option ignored)",
     dict(CF, visualise_exposure="FALSE", visualise_elt="FALSE", visualise_weighted_maps="TRUE",
          area_folder="{IN}/conflagration_gas_leak/areas", elt_folder="{IN}/frozen/elt_cf_gas"))

# ============================================== parameter checks (CLI only) ===
def pcase(n, step, title, params, msg):
    case(f"PAR-{n:02d}", step, "TE", title, "Check of the parameter file before anything is written",
         "headless/common.R, run_*.R", "stops with a message naming the parameter, nothing written",
         params, mode="hl_error", check=msg)


pcase(1, "yelt", "Required parameter missing", {k: v for k, v in YELT_TE.items() if k != "hazard_folder"},
      "Missing parameter 'hazard_folder'")
pcase(2, "yelt", "Unknown peril", dict(YELT_TE, peril="Flood"), "Parameter 'peril' must be one of")
pcase(3, "yelt", "Unknown weighting", dict(YELT_TE, weighting="3"), "Parameter 'weighting' must be one of")
pcase(4, "yelt", "Unknown interpolation", dict(YELT_TE, interpolation="cubic"), "Parameter 'interpolation' must be one of")
pcase(5, "yelt", "Folder not found", dict(YELT_TE, elt_folder="{IN}/does_not_exist"), "Folder of parameter 'elt_folder' not found")
pcase(6, "yelt", "File not found", dict(YELT_TE, mapping_clymene_file="{IN}/does_not_exist.csv"),
      "File of parameter 'mapping_clymene_file' not found")
pcase(7, "yelt", "Output folder inside an input folder", dict(YELT_TE, output_folder="{IN}/frozen/elt_te"), "overlaps with input")
pcase(8, "yelt", "Not a boolean", dict(YELT_TE, save_full_yelt="yes"), "must be TRUE or FALSE")
pcase(9, "import", "mapping_folder with the default mapping",
      dict(IMP_TE, mapping_folder="{IN}/terrorism/mapping_custom_edited"), "only used with mapping_mode = custom")
pcase(10, "import", "Pass 2 on a folder that is not a pass-1 output",
      dict(IMP_TE, mapping_mode="custom", mapping_folder="{IN}/terrorism/mapping_custom_edited",
           import_output_folder="{IN}/frozen/exposure_te"), "must be the output folder of the custom pass 1")
pcase(11, "import", "Conflagration without conflagration_peril", dict(IMP_TE, peril="Conflagration"),
      "Missing parameter 'conflagration_peril'")
pcase(12, "elt", "Exposure folder without RData", dict(ELT_TE, mapped_exposure_folder="{IN}/terrorism/areas"),
      "exactly one \\*Model_inputs_ready.RData")
pcase(13, "visualisation", "Nothing to visualise", dict(VIS_TE, visualise_exposure="FALSE", visualise_elt="FALSE",
                                                         visualise_weighted_maps="FALSE"), "Nothing to do")
pcase(14, "elt", "Unknown tonnage resolution", dict(ELT_TE, tonnage_resolution="13"), "Parameter 'tonnage_resolution' must be one of")
pcase(17, "yelt", "Not a number", dict(YELT_TE, yelt_trials="50k"), "Parameter 'yelt_trials' must be a number")
pcase(18, "elt", "Not a number (ELT)", dict(ELT_TE, dr_threshold="0,7"), "Parameter 'dr_threshold' must be a number")
pcase(15, "yelt", "Duplicated parameter", None, "Duplicated parameters")      # file written below
pcase(16, "yelt", "Wrong columns in the parameter file", None, "must have the columns PARAMETER and VALUE")


# ============================================================== templates ===
def template_case(n, step, template, values, title, expected):
    rows = list(csv.reader(open(HERE.parent / "templates" / template, newline="")))
    params = {}
    for r in rows[1:]:
        if r and not r[0].startswith("#"):
            params[r[0]] = values.get(r[0], r[1] if len(r) > 1 else "")
    case(f"TPL-{n:02d}", step, "TE", title, "A template filled with the test values (all defaults written out)",
         f"templates/{template}", expected, params)


template_case(1, "import", "parameters_import.csv", dict(IMP_TE), "Import template", "same outputs as Shiny and as IMP-01")
template_case(2, "elt", "parameters_elt.csv", dict(ELT_GENEVA), "ELT template", "same ELT as Shiny")
CASES[-1]["night"] = "yes"
template_case(3, "yelt", "parameters_yelt.csv", dict(YELT_TE), "YELT template", "same outputs as Shiny and as YLT-01")
template_case(4, "visualisation", "parameters_visualisation.csv",
              dict(VIS_TE, visualise_weighted_maps="FALSE"), "Visualisation template", "same maps as Shiny")


# ================================================================== write ===
def main():
    out = HERE / "cases"
    out.mkdir(exist_ok=True)
    for f in out.glob("*.csv"):
        f.unlink()
    ids = [c["id"] for c in CASES]
    assert len(ids) == len(set(ids)), "duplicated case id"
    for c in CASES:
        path = out / f"{c['id']}.csv"
        if c["id"] == "PAR-15":
            rows = [["PARAMETER", "VALUE"]] + [[k, v] for k, v in YELT_TE.items()] + [["weighting", "0"]]
        elif c["id"] == "PAR-16":
            rows = [["NAME", "VALUE"]] + [[k, v] for k, v in YELT_TE.items()]
        else:
            rows = [["PARAMETER", "VALUE"]] + [[k, v] for k, v in c["params"].items()]
        with open(path, "w", newline="") as fh:
            csv.writer(fh, lineterminator="\n").writerows(rows)
    cols = ["id", "group", "step", "peril", "title", "objective", "source", "expected", "mode", "check", "allowed", "needs", "night"]
    with open(HERE / "catalogue.csv", "w", newline="") as fh:
        w = csv.writer(fh, lineterminator="\n")
        w.writerow(cols)
        for c in CASES:
            w.writerow([c[k] for k in cols])
    n_night = sum(c["night"] == "yes" for c in CASES)
    print(f"{len(CASES)} cases ({n_night} ELT cases to run at night) -> tests/catalogue.csv, tests/cases/")


if __name__ == "__main__":
    main()
