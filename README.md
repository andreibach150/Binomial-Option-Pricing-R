# Binomial Option Pricing Model in R

## Overview

This project explores the pricing of European call options through
the Cox-Ross-Rubinstein (CRR) binomial model, using Intel Corporation
(INTC) as a practical application.

The main objective is to understand the mathematical and financial
foundations of option pricing by implementing the model from scratch
in R.

## Methodology

- Historical stock price collection from Yahoo Finance.
- Effective Federal Funds Rate (EFFR) retrieval from the New York Fed.
- Logarithmic returns and annualized historical volatility estimation.
- Construction of a recombining binomial price tree.
- Risk-neutral probability estimation.
- Option payoff calculation.
- Backward induction to determine the theoretical option premium.
- Comparison between theoretical and observed market premiums.

## Technologies

- R
- quantmod
- dplyr
- jsonlite

## Future Improvements

- European put options.
- American options.
- Black-Scholes model comparison.
- Implied volatility estimation.
- Option Greeks and hedging strategies.

## Disclaimer

This project was developed for educational and research purposes
and does not constitute investment advice.

This project was developed in CALL only, i pretend to update and made a put option but not in this version yet.
