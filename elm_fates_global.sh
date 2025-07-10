#!/bin/bash -fe
#SBATCH  --time=12:00:00
#SBATCH  --nodes=1
#SBATCH  --qos=debug
#SBATCH  --account=m2467
#SBATCH  --constraint=cpu

# Set environment variables
export PROJECT="m4949"
export src_dir="/global/homes/d/danyang/Models/E3SMv3/code/latest/"
export case_dir="/pscratch/sd/d/danyang/BGC/case"
export scratch_dir="/pscratch/sd/d/danyang/BGC/output"
export mach="pm-cpu"
export compset="I1850ELMFATES"
export compiler="intel"
export res="f19_g16"
export case_stem="glob-fates"
export date="0330"

# ================================================================================
# Setup case:
cur_dir=`pwd`
case_name=`echo ${case_dir}/${case_stem}.${res}.${compset}.${mach}.test.${date}` 
echo "Creating case:" ${case_name}

rm -rf ${case_name}
cd ${src_dir}/cime/scripts

# create case
./create_newcase -case ${case_name} -compset ${compset} -mach ${mach} -compiler ${compiler} -project ${PROJECT} -res ${res}

echo "*** Switching directory to CASE: ${case_name} "
echo "Build options: res=${res}; compset=${compset}; mach=${mach}"
cd ${case_name}
echo ${pwd}
# ================================================================================

# ================================================================================
# modify XML options
echo "*** Modifying xmls  ***"
./xmlchange --file env_run.xml --id DATM_CLMNCEP_YR_START --val 1981
./xmlchange --file env_run.xml --id DATM_CLMNCEP_YR_END --val 1982
./xmlchange RUN_STARTDATE=1981-01-01
#./xmlchange --file env_run.xml --id ELM_BLDNML_OPTS --val "-bgc bgc -nutrient cnp -nutrient_comp_pathway eca -soil_decomp century"
./xmlchange --file env_run.xml --id STOP_OPTION --val ndays
./xmlchange --file env_run.xml --id STOP_N --val 10
./xmlchange JOB_QUEUE=debug
./xmlchange JOB_WALLCLOCK_TIME=00:30:00
echo "*** Running case.setup ***"
echo " "
./case.setup

# output daily data
#cat >> user_nl_elm << EOF
#hist_nhtfrq            = 0 
#hist_mfilt             = 12
#EOF

echo "*** Running case.build ***"
echo " "
./case.build

./preview_namelists
./check_input_data

echo "*** Finished building new case in CASE: ${case_name}"
./case.submit

echo "CASE has submited"
