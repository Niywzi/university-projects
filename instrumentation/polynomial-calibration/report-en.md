# Polynomial calibration

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 5–13 of the original Persian report.

## Polynomial regression

I used least squares in MATLAB to fit polynomials of degrees 1, 3 and 9. The graph shows the original data and the fitted functions. Of these three degrees, 9 gives the best fit to the original data.

## Recursive least squares

I implemented the recursive least squares (RLS) algorithm in MATLAB for a ninth-degree polynomial. The listing on page 6 shows the implementation and the resulting parameter vector.

The LS and RLS parameter vectors are close. Subtracting them gives the vector shown on page 7. It is not close to zero because the initial value chosen for P is too small.

Setting P = 10¹⁰ I gives the difference vector and norm shown. Its norm, 1.5042 × 10⁻⁴, is nearly zero, indicating that the vector tends to zero. With these new initial conditions the two methods give the same result.

## Fitted curves

Returning to the original initial conditions, I compared the algorithms by plotting the original data and the fitted functions. The two curves agree very closely.

Zooming in on the first peak reveals a slight difference despite the close agreement. This arises from the difference between the two parameter vectors, which in turn results from the small initial value of P.

Repeating RLS with the second initial condition, P = 10¹⁰ I, and plotting the result makes the difference too small to distinguish. The magnification has to be increased severalfold before the difference becomes discernible. In this case the two curves practically coincide.

## Normal equations

Minimize J = Σ(φᵢᵀθ − yᵢ)². Expand each term as θᵀφᵢφᵢᵀθ − θᵀφᵢyᵢ − yᵢᵀφᵢᵀθ + yᵢᵀyᵢ.

Set the derivative with respect to θ to zero. Summing the terms gives 2Σφᵢφᵢᵀθ − 2Σφᵢyᵢ = 0, hence Σφᵢφᵢᵀθ = Σφᵢyᵢ.

Stacking the rows φᵢᵀ in Φ gives ΦᵀΦθ = ΦᵀY and therefore θ = (ΦᵀΦ)⁻¹ΦᵀY. The handwritten derivation on page 11 shows the intermediate products.

## Model selection and overfitting

To find the best polynomial degree, we compare the sums of squared errors (SSE) on the test data for the different degrees. This gives degree 9 as the best choice.

Extending the range of degrees shows that the error increases exponentially beyond degree 9. This is due to overfitting. The function has effectively memorized the training data and no longer performs acceptably on the test data. Noise is one factor contributing to this behavior.
