
# Loop constraints
directive set /matrix_mult/core/main CSTEPS_FROM {{. == 2}}
directive set /matrix_mult/core/main/loop1 CSTEPS_FROM {{. == 14} {.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-1:loop3 CSTEPS_FROM {{. == 2} {.. == 0}}
directive set /matrix_mult/core/main/loop1/loop2-2:loop3 CSTEPS_FROM {{. == 2} {.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-3:loop3 CSTEPS_FROM {{. == 2} {.. == 4}}
directive set /matrix_mult/core/main/loop1/loop2-4:loop3 CSTEPS_FROM {{. == 2} {.. == 6}}
directive set /matrix_mult/core/main/loop1/loop2-5:loop3 CSTEPS_FROM {{. == 2} {.. == 8}}
directive set /matrix_mult/core/main/loop1/loop2-6:loop3 CSTEPS_FROM {{. == 2} {.. == 10}}
directive set /matrix_mult/core/main/loop1/loop2-7:loop3 CSTEPS_FROM {{. == 2} {.. == 12}}

# IO operation constraints
directive set /matrix_mult/core/main/io_write(output_valid:rsc.d) CSTEPS_FROM {{.. == 1}}

# Real operation constraints
directive set /matrix_mult/core/main/loop1/loop2-1:loop3/loop3:acc#9 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-1:loop3/loop2-1:loop3:acc#7 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-1:loop3/loop3:read_mem(input_matrix1:rsc.d) CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-1:loop3/loop2-1:loop3:acc#8 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-1:loop3/loop3:read_mem(input_matrix2:rsc.d) CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-1:loop3/loop2-1:loop3:mul#2 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-1:loop3/loop2-1:loop3:acc#5 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-1:loop3/loop2-1:loop3:acc#6 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-1:loop3/loop2-1:loop3:acc CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-1:acc#4 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2:write_mem(output:rsc.d) CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-2:loop3/loop3:acc#10 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-2:loop3/loop2-2:loop3:acc#7 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-2:loop3/loop3:read_mem(input_matrix1:rsc.d)#1 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-2:loop3/loop3:acc#14 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-2:loop3/loop3:read_mem(input_matrix2:rsc.d)#1 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-2:loop3/loop2-2:loop3:mul#2 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-2:loop3/loop2-2:loop3:acc#5 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-2:loop3/loop2-2:loop3:acc#6 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-2:loop3/loop2-2:loop3:acc CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2:acc#8 CSTEPS_FROM {{.. == 3}}
directive set /matrix_mult/core/main/loop1/loop2:write_mem(output:rsc.d)#1 CSTEPS_FROM {{.. == 3}}
directive set /matrix_mult/core/main/loop1/loop2-3:loop3/loop3:acc#15 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-3:loop3/loop2-3:loop3:acc#7 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-3:loop3/loop3:read_mem(input_matrix1:rsc.d)#2 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-3:loop3/loop3:acc#16 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-3:loop3/loop2-3:loop3:acc#8 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-3:loop3/loop3:read_mem(input_matrix2:rsc.d)#2 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-3:loop3/loop2-3:loop3:mul#2 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-3:loop3/loop2-3:loop3:acc#5 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-3:loop3/loop2-3:loop3:acc#6 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-3:loop3/loop2-3:loop3:acc CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2:acc#9 CSTEPS_FROM {{.. == 5}}
directive set /matrix_mult/core/main/loop1/loop2-3:acc#4 CSTEPS_FROM {{.. == 5}}
directive set /matrix_mult/core/main/loop1/loop2:write_mem(output:rsc.d)#2 CSTEPS_FROM {{.. == 5}}
directive set /matrix_mult/core/main/loop1/loop2-4:loop3/loop3:acc#17 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-4:loop3/loop2-4:loop3:acc#7 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-4:loop3/loop3:read_mem(input_matrix1:rsc.d)#3 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-4:loop3/loop3:acc#18 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-4:loop3/loop3:read_mem(input_matrix2:rsc.d)#3 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-4:loop3/loop2-4:loop3:mul#2 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-4:loop3/loop2-4:loop3:acc#5 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-4:loop3/loop2-4:loop3:acc#6 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-4:loop3/loop2-4:loop3:acc CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2:acc#10 CSTEPS_FROM {{.. == 7}}
directive set /matrix_mult/core/main/loop1/loop2:write_mem(output:rsc.d)#3 CSTEPS_FROM {{.. == 7}}
directive set /matrix_mult/core/main/loop1/loop2-5:loop3/loop3:acc CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-5:loop3/loop2-5:loop3:acc#7 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-5:loop3/loop3:read_mem(input_matrix1:rsc.d)#4 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-5:loop3/loop3:acc#19 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-5:loop3/loop2-5:loop3:acc#8 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-5:loop3/loop3:read_mem(input_matrix2:rsc.d)#4 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-5:loop3/loop2-5:loop3:mul#2 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-5:loop3/loop2-5:loop3:acc#5 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-5:loop3/loop2-5:loop3:acc#6 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-5:loop3/loop2-5:loop3:acc CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2:acc CSTEPS_FROM {{.. == 9}}
directive set /matrix_mult/core/main/loop1/loop2-5:acc#4 CSTEPS_FROM {{.. == 9}}
directive set /matrix_mult/core/main/loop1/loop2:write_mem(output:rsc.d)#4 CSTEPS_FROM {{.. == 9}}
directive set /matrix_mult/core/main/loop1/loop2-6:loop3/loop3:acc#20 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-6:loop3/loop2-6:loop3:acc#7 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-6:loop3/loop3:read_mem(input_matrix1:rsc.d)#5 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-6:loop3/loop3:acc#21 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-6:loop3/loop2-6:loop3:acc#8 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-6:loop3/loop3:read_mem(input_matrix2:rsc.d)#5 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-6:loop3/loop2-6:loop3:mul#2 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-6:loop3/loop2-6:loop3:acc#5 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-6:loop3/loop2-6:loop3:acc#6 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-6:loop3/loop2-6:loop3:acc CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2:acc#11 CSTEPS_FROM {{.. == 11}}
directive set /matrix_mult/core/main/loop1/loop2-6:acc#4 CSTEPS_FROM {{.. == 11}}
directive set /matrix_mult/core/main/loop1/loop2:write_mem(output:rsc.d)#5 CSTEPS_FROM {{.. == 11}}
directive set /matrix_mult/core/main/loop1/loop2-7:loop3/loop3:acc#22 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-7:loop3/loop2-7:loop3:acc#7 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-7:loop3/loop3:read_mem(input_matrix1:rsc.d)#6 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-7:loop3/loop3:acc#23 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-7:loop3/loop2-7:loop3:acc#8 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-7:loop3/loop3:read_mem(input_matrix2:rsc.d)#6 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-7:loop3/loop2-7:loop3:mul#2 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-7:loop3/loop2-7:loop3:acc#5 CSTEPS_FROM {{.. == 2}}
directive set /matrix_mult/core/main/loop1/loop2-7:loop3/loop2-7:loop3:acc#6 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2-7:loop3/loop2-7:loop3:acc CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2:acc#12 CSTEPS_FROM {{.. == 13}}
directive set /matrix_mult/core/main/loop1/loop2-7:acc#4 CSTEPS_FROM {{.. == 13}}
directive set /matrix_mult/core/main/loop1/loop2:write_mem(output:rsc.d)#6 CSTEPS_FROM {{.. == 13}}
directive set /matrix_mult/core/main/loop1/loop1:acc#1 CSTEPS_FROM {{.. == 13}}
directive set /matrix_mult/core/main/loop1/loop1:acc CSTEPS_FROM {{.. == 13}}
