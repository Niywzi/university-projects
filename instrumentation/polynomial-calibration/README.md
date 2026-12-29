# Polynomial calibration

Compare batch and recursive least squares and select the polynomial degree using test error.

[English translation draft](report-en.md) · [Persian report](report-fa.pdf)

## Results and setup

MATLAB requires data_A.csv, data_B_train.csv and data_B_test.csv. An independent least-squares fit to the supplied training set gave the following sums of squared errors on the test set.

| Degree | Test SSE |
| --- | ---: |
| 1 | 12.090630 |
| 3 | 10.717485 |
| 9 | 1.542571 |

## Files

- [polynomial_calibration.m](polynomial_calibration.m)
- [data_B_train.csv](data_B_train.csv)
- [data_B_test.csv](data_B_test.csv)
- [data_A.csv](data_A.csv)

[All instrumentation projects](../README.md)
