
# Loop constraints
directive set /matrix_mult/core/main CSTEPS_FROM {{. == 2}}
directive set /matrix_mult/core/main/loop1 CSTEPS_FROM {{. == 1} {.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2 CSTEPS_FROM {{. == 2} {.. == 0}}
directive set /matrix_mult/core/main/loop1/loop2/loop3 CSTEPS_FROM {{. == 1} {.. == 0}}

# IO operation constraints
directive set /matrix_mult/core/main/loop1/loop2/loop3/loop3:io_read(input_matrix1:rsc.d) CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2/loop3/loop3:io_read(input_matrix2:rsc.d) CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2/loop2:io_write(output:rsc.d) CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/io_write(output_valid:rsc.d) CSTEPS_FROM {{.. == 1}}

# Real operation constraints
directive set /matrix_mult/core/main/loop1/loop2/loop3/loop3:acc#9 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2/loop3/loop3:acc#8 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2/loop3/loop3:mux CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2/loop3/loop3:mux#1 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2/loop3/loop3:mul#2 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2/loop3/loop3:acc#5 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2/loop3/loop3:acc CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2/loop2:mux CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2/loop2:mux#1 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2/loop2:mux#2 CSTEPS_FROM {{.. == 1}}
directive set /matrix_mult/core/main/loop1/loop2/loop2:mux#3 CSTEPS_FROM {{.. == 1}}
