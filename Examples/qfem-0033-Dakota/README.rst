.. _qfem-0033-Dakota:

PM4Sand - Sensitivity Analysis with Polynomial Chaos Expansion
==============================================================

+---------------+----------------------------------------------+
| Problem files | :github:`Github <Examples/qfem-0033-Dakota/>`|
+---------------+----------------------------------------------+

This example does the sensitivity analysis of :ref:`qfem-0033` with another method: **Polynomial Chaos Expansion** of the **Dakota** engine instead of SimCenterUQ. It fits a polynomial to the results of the model runs, and obtains the Sobol indices from the polynomial. It runs the model 50 times instead of 500, so it can be run on a desktop computer in a few minutes.

See :ref:`qfem-0033` for the background of the problem, and for the other examples of the PM4Sand series.


Problem description
-------------------

The model is a single element of soil in a cyclic direct simple shear test. The soil model is PM4Sand, and three of its parameters are uncertain:

.. list-table:: Random variables
   :widths: 50 20 15 15
   :header-rows: 1

   * - Parameter
     - Distribution
     - Min.
     - Max.
   * - Apparent relative density, Dr
     - Uniform
     - 0.1
     - 0.5
   * - Shear modulus coefficient, G0
     - Uniform
     - 200
     - 2000
   * - Contraction rate parameter, hpo
     - Uniform
     - 0.1
     - 4

.. figure:: figures/qfem0033-fig1.png
   :align: center
   :figclass: align-center

   The soil element

The outputs are the number of load cycles until the soil liquefies, for five cyclic shear stress ratios (CSR): 0.105, 0.130, 0.151, 0.172 and 0.200. The question is which parameter matters most for the number of cycles.


Files
-----

==================================== ==========================================================
File                                 Purpose
==================================== ==========================================================
``AnalysisScript.tcl``               the main OpenSees script, also writes ``results.out``
``DSS_quad_DispControlModified.tcl`` the simulation of the test for one CSR, used by the script
``input.json``                       the input of this example, to open in quoFEM
==================================== ==========================================================


UQ Workflow
-----------

1. In the **UQ** panel change the UQ Method to **Sensitivity Analysis**, the UQ Engine to **Dakota** and the Method to **Polynomial Chaos Expansion**. Enter:

   * **Polynomial Order:** 3
   * **# Samples:** 50. This is how many times the model is run. A polynomial of order 3 in 3 random variables has 20 terms. There should be at least twice as many samples.
   * **Seed:** 827. The same seed gives the same results.

   .. figure:: figures/PCE_UQ.png
      :align: center
      :figclass: align-center

2. In the **FEM** panel choose ``AnalysisScript.tcl`` for the input script. The other file has to be in the same folder.

3. In the **RV** panel change the distribution of the three variables to **Uniform**, and enter the bounds in the table above.

4. In the **QoI** panel enter ``nCycles010_1``, ``nCycles010_2``, ``nCycles013``, ``nCycles015``, ``nCycles017`` and ``nCycles020``, all with length 1. The script writes the result of the first CSR twice, so the first two are the same.

5. Click on the **Run** button.

Instead of filling in the panels you can open the file ``input.json`` of this example.


Results
-------

When done the **RES** panel shows the Sobol indices. The main index of a variable is the part of the variance of the output that it causes by itself, the total index also includes its interactions with the other variables.

.. figure:: figures/PCE_RES.png
   :align: center
   :figclass: align-center

The relative density Dr matters most for all the CSR, then hpo. G0 has hardly any influence at the lowest CSR, but its influence increases with the CSR, and at the highest one it is as large as that of hpo. The total indices of Dr and hpo are larger than the main ones, so these parameters interact.

The indices are similar to those of SimCenterUQ in :ref:`qfem-0033`, which ran the model 500 times:

.. list-table:: Sobol indices from 50 model runs (Dakota) and from 500 (SimCenterUQ)
   :widths: 24 16 15 15 15 15
   :header-rows: 1

   * - Output
     - Variable
     - Main Dakota
     - Main SimCenterUQ
     - Total Dakota
     - Total SimCenterUQ
   * - nCycles010_1
     - Dr
     - 0.726
     - 0.715
     - 0.836
     - 0.788
   * - nCycles010_1
     - G0
     - 0.007
     - 0.031
     - 0.034
     - 0.031
   * - nCycles010_1
     - hpo
     - 0.154
     - 0.163
     - 0.246
     - 0.277
   * - nCycles013
     - Dr
     - 0.696
     - 0.684
     - 0.839
     - 0.844
   * - nCycles013
     - G0
     - 0.016
     - 0.023
     - 0.034
     - 0.042
   * - nCycles013
     - hpo
     - 0.145
     - 0.143
     - 0.273
     - 0.250
   * - nCycles015
     - Dr
     - 0.719
     - 0.774
     - 0.850
     - 0.850
   * - nCycles015
     - G0
     - 0.027
     - 0.040
     - 0.055
     - 0.064
   * - nCycles015
     - hpo
     - 0.122
     - 0.102
     - 0.229
     - 0.197
   * - nCycles017
     - Dr
     - 0.735
     - 0.752
     - 0.860
     - 0.827
   * - nCycles017
     - G0
     - 0.051
     - 0.054
     - 0.097
     - 0.093
   * - nCycles017
     - hpo
     - 0.088
     - 0.102
     - 0.170
     - 0.186
   * - nCycles020
     - Dr
     - 0.731
     - 0.765
     - 0.864
     - 0.839
   * - nCycles020
     - G0
     - 0.074
     - 0.109
     - 0.145
     - 0.145
   * - nCycles020
     - hpo
     - 0.061
     - 0.065
     - 0.128
     - 0.129

.. note::

   Sobol indices are estimates: another seed, order or number of samples gives somewhat different values. Polynomial Chaos Expansion works best for a smooth response, and cannot be used for correlated or discrete random variables. See :ref:`lblDakotaSensitivity` for the other methods and when to use them.
