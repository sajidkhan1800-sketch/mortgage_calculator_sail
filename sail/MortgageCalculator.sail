a!interfaceDefinition(
  label: "Mortgage Calculator",
  description: "Calculate monthly mortgage payments, total interest, and amortization breakdown.",
  contents: {
    a!localVariables(
      local!loanAmount: 300000,
      local!annualInterestRate: 6.5,
      local!loanTermYears: 30,
      local!downPayment: 60000,
      local!propertyTax: 3600,
      local!homeInsurance: 1200,

      /* Derived values */
      local!principal: local!loanAmount - local!downPayment,
      local!monthlyRate: local!annualInterestRate / 100 / 12,
      local!numPayments: local!loanTermYears * 12,

      /* Monthly payment formula: P * [r(1+r)^n] / [(1+r)^n - 1] */
      local!monthlyMortgage: if(
        local!monthlyRate = 0,
        local!principal / local!numPayments,
        local!principal * (
          local!monthlyRate * (1 + local!monthlyRate) ^ local!numPayments
        ) / (
          (1 + local!monthlyRate) ^ local!numPayments - 1
        )
      ),

      local!monthlyTax: local!propertyTax / 12,
      local!monthlyInsurance: local!homeInsurance / 12,
      local!totalMonthlyPayment: local!monthlyMortgage + local!monthlyTax + local!monthlyInsurance,
      local!totalPayment: local!monthlyMortgage * local!numPayments,
      local!totalInterest: local!totalPayment - local!principal,

      a!formLayout(
        label: "Mortgage Calculator",
        instructions: "Enter your loan details below to calculate your estimated monthly payment.",
        contents: {

          /* ── INPUT SECTION ── */
          a!sectionLayout(
            label: "Loan Details",
            contents: {
              a!columnsLayout(
                columns: {
                  a!columnLayout(
                    contents: {
                      a!textField(
                        label: "Home Price ($)",
                        value: local!loanAmount,
                        saveInto: local!loanAmount,
                        inputPurpose: "digits",
                        required: true,
                        validations: if(
                          isnull(local!loanAmount) or local!loanAmount <= 0,
                          {"Home price must be greater than 0"},
                          {}
                        )
                      ),
                      a!textField(
                        label: "Down Payment ($)",
                        value: local!downPayment,
                        saveInto: local!downPayment,
                        inputPurpose: "digits",
                        validations: if(
                          local!downPayment >= local!loanAmount,
                          {"Down payment must be less than home price"},
                          {}
                        )
                      ),
                      a!textField(
                        label: "Annual Interest Rate (%)",
                        value: local!annualInterestRate,
                        saveInto: local!annualInterestRate,
                        inputPurpose: "digits",
                        required: true,
                        validations: if(
                          isnull(local!annualInterestRate) or local!annualInterestRate <= 0,
                          {"Interest rate must be greater than 0"},
                          {}
                        )
                      )
                    }
                  ),
                  a!columnLayout(
                    contents: {
                      a!dropdownField(
                        label: "Loan Term",
                        choiceLabels: {"10 Years", "15 Years", "20 Years", "25 Years", "30 Years"},
                        choiceValues: {10, 15, 20, 25, 30},
                        value: local!loanTermYears,
                        saveInto: local!loanTermYears
                      ),
                      a!textField(
                        label: "Annual Property Tax ($)",
                        value: local!propertyTax,
                        saveInto: local!propertyTax,
                        inputPurpose: "digits"
                      ),
                      a!textField(
                        label: "Annual Home Insurance ($)",
                        value: local!homeInsurance,
                        saveInto: local!homeInsurance,
                        inputPurpose: "digits"
                      )
                    }
                  )
                }
              )
            }
          ),

          /* ── SUMMARY RESULTS ── */
          a!sectionLayout(
            label: "Payment Summary",
            contents: {
              a!columnsLayout(
                columns: {
                  a!columnLayout(
                    contents: {
                      a!richTextDisplayField(
                        label: "Monthly P&I Payment",
                        value: {
                          a!richTextItem(
                            text: "$" & text(local!monthlyMortgage, "###,##0.00"),
                            size: "LARGE",
                            style: "STRONG",
                            color: "ACCENT"
                          )
                        }
                      ),
                      a!richTextDisplayField(
                        label: "Total Monthly Payment (incl. tax & ins.)",
                        value: {
                          a!richTextItem(
                            text: "$" & text(local!totalMonthlyPayment, "###,##0.00"),
                            size: "MEDIUM",
                            style: "STRONG"
                          )
                        }
                      )
                    }
                  ),
                  a!columnLayout(
                    contents: {
                      a!richTextDisplayField(
                        label: "Loan Amount (Principal)",
                        value: {
                          a!richTextItem(
                            text: "$" & text(local!principal, "###,##0.00"),
                            size: "MEDIUM"
                          )
                        }
                      ),
                      a!richTextDisplayField(
                        label: "Total Interest Paid",
                        value: {
                          a!richTextItem(
                            text: "$" & text(local!totalInterest, "###,##0.00"),
                            size: "MEDIUM",
                            color: "NEGATIVE"
                          )
                        }
                      ),
                      a!richTextDisplayField(
                        label: "Total Amount Paid",
                        value: {
                          a!richTextItem(
                            text: "$" & text(local!totalPayment, "###,##0.00"),
                            size: "MEDIUM"
                          )
                        }
                      )
                    }
                  ),
                  a!columnLayout(
                    contents: {
                      a!richTextDisplayField(
                        label: "Monthly Property Tax",
                        value: {
                          a!richTextItem(
                            text: "$" & text(local!monthlyTax, "###,##0.00"),
                            size: "MEDIUM"
                          )
                        }
                      ),
                      a!richTextDisplayField(
                        label: "Monthly Insurance",
                        value: {
                          a!richTextItem(
                            text: "$" & text(local!monthlyInsurance, "###,##0.00"),
                            size: "MEDIUM"
                          )
                        }
                      ),
                      a!richTextDisplayField(
                        label: "Down Payment %",
                        value: {
                          a!richTextItem(
                            text: text(
                              if(
                                local!loanAmount > 0,
                                local!downPayment / local!loanAmount * 100,
                                0
                              ),
                              "##0.0"
                            ) & "%",
                            size: "MEDIUM"
                          )
                        }
                      )
                    }
                  )
                }
              )
            }
          ),

          /* ── AMORTIZATION TABLE (first 12 months) ── */
          a!sectionLayout(
            label: "Amortization Schedule — First 12 Months",
            contents: {
              a!gridLayout(
                headerCells: {
                  a!gridLayoutHeaderCell(label: "Month"),
                  a!gridLayoutHeaderCell(label: "Payment"),
                  a!gridLayoutHeaderCell(label: "Principal"),
                  a!gridLayoutHeaderCell(label: "Interest"),
                  a!gridLayoutHeaderCell(label: "Balance")
                },
                rows: a!forEach(
                  items: enumerate(12) + 1,
                  expression: a!gridRowLayout(
                    contents: {
                      a!richTextDisplayField(
                        value: a!richTextItem(text: "Month " & tostring(fv!item))
                      ),
                      a!richTextDisplayField(
                        value: a!richTextItem(
                          text: "$" & text(local!monthlyMortgage, "###,##0.00")
                        )
                      ),
                      a!richTextDisplayField(
                        value: a!richTextItem(
                          text: "$" & text(
                            local!monthlyMortgage - (
                              (local!principal * (1 + local!monthlyRate) ^ (fv!item - 1) - (local!monthlyMortgage / local!monthlyRate) * ((1 + local!monthlyRate) ^ (fv!item - 1) - 1)) * local!monthlyRate
                            ),
                            "###,##0.00"
                          )
                        )
                      ),
                      a!richTextDisplayField(
                        value: a!richTextItem(
                          text: "$" & text(
                            (local!principal * (1 + local!monthlyRate) ^ (fv!item - 1) - (local!monthlyMortgage / local!monthlyRate) * ((1 + local!monthlyRate) ^ (fv!item - 1) - 1)) * local!monthlyRate,
                            "###,##0.00"
                          ),
                          color: "NEGATIVE"
                        )
                      ),
                      a!richTextDisplayField(
                        value: a!richTextItem(
                          text: "$" & text(
                            local!principal * (1 + local!monthlyRate) ^ fv!item - (local!monthlyMortgage / local!monthlyRate) * ((1 + local!monthlyRate) ^ fv!item - 1),
                            "###,##0.00"
                          )
                        )
                      )
                    }
                  )
                ),
                rowHeader: 1
              )
            }
          )

        },
        buttons: a!buttonLayout(
          primaryButtons: {
            a!buttonWidget(
              label: "Reset to Defaults",
              saveInto: {
                a!save(local!loanAmount, 300000),
                a!save(local!downPayment, 60000),
                a!save(local!annualInterestRate, 6.5),
                a!save(local!loanTermYears, 30),
                a!save(local!propertyTax, 3600),
                a!save(local!homeInsurance, 1200)
              },
              style: "SECONDARY"
            )
          }
        )
      )
    )
  }
)
