# 照上游 .github/scripts/run_regression_test.sh 的 COMMON_PARAMS 与 USER_MODE；预编译的 hex 是按它编的
P="-set bitmanip_zba -set bitmanip_zbb -set bitmanip_zbc -set bitmanip_zbe -set bitmanip_zbf -set bitmanip_zbp -set bitmanip_zbr -set bitmanip_zbs -set=fpga_optimize=0"
U="-set=user_mode=1 -set=smepmp=1"
