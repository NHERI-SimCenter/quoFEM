
Optimization
============

+-----------------+------------------------------------------------------------------------------------------------------------------------------------------------+
| Problem files   | `quo-06 <https://github.com/claudioperez/SimCenterDocumentation/tree/examples/docs/common/user_manual/examples/desktop/quoFEM/src/quo-06>`__   |
+-----------------+------------------------------------------------------------------------------------------------------------------------------------------------+

In this example, a **parameter estimation** routine is used to solve a
classical optimization problem for which an analytic solution is known.
Because the answer is known, the example also shows whether the method
works.

Problem description
-------------------

The Rosenbrock function is a *test function* that is often used to
evaluate numerical optimization algorithms. It is given by the following
expression:

.. math::  f(x, y) = (a-x)^{2} + b (y-x^{2})^{2}

Here :math:`a=1` and :math:`b=100`. Both terms are squares, so :math:`f` is
never negative, and it is :math:`0` only where both terms are :math:`0`: at
:math:`x=a=1` and :math:`y=a^2=1`. This is the minimum the method has to find.

The function is a hard test because its minimum lies in a long, narrow and
curved valley along :math:`y=x^2`. Getting into the valley is easy, but
following it to the minimum is not.

The problem as a calibration
----------------------------

Deterministic calibration finds the parameters :math:`\theta` for which the
outputs of a model, :math:`f_i`, are closest to the measured data,
:math:`d_i`. It makes the sum of the squared differences, the *residuals*, as
small as possible:

.. math::  \min_{\theta} \sum_{i} (f_i(\theta) - d_i)^{2}

The Rosenbrock function already is a sum of two squares. The model therefore
has two outputs, and the data for both is :math:`0`:

.. math::  f_1 = a-x

.. math::  f_2 = \sqrt{b} (y-x^{2})

With these, the sum of the squared differences is
:math:`f_1^2 + f_2^2 = f(x,y)`.

Why not one output?
-------------------

It would seem simpler to give the model one output, :math:`f` itself, with one
:math:`0` as the data. The minimum is the same, but the method does not find
it. These are the results of both, with the same settings and the same starting
point:

+------------------------------------+------------------+-------------------------------+
|                                    | One output       | Two outputs                   |
+====================================+==================+===============================+
| Outputs                            | :math:`f`        | :math:`f_1` and :math:`f_2`   |
+------------------------------------+------------------+-------------------------------+
| Best ``X``                         | 0.345            | 1                             |
+------------------------------------+------------------+-------------------------------+
| Best ``Y``                         | 0.110            | 1                             |
+------------------------------------+------------------+-------------------------------+
| Value of :math:`f` there           | 0.437            | 0                             |
+------------------------------------+------------------+-------------------------------+
| Model runs                         | 156              | 36                            |
+------------------------------------+------------------+-------------------------------+

.. figure:: figures/qfem-0006-runs.png
   :align: center
   :width: 800

   The model runs with one output (left) and with two (right). The gray lines
   are contours of the Rosenbrock function, the dashed line is the bottom of its
   valley, and the star is the minimum.

The method uses the slope of every output to choose its next step. With two
outputs it has two equations for the two parameters, and it follows the valley to
the minimum. With one output it has one equation for two parameters: it gets into
the valley, but then its steps become smaller and smaller, and it stops far from
the minimum. More iterations do not help.

.. note::

   Other sources recommend the same:

   * **Each difference as its own output.** The `Dakota manual
     <https://snl-dakota.github.io/docs/6.22.0/users/usingdakota/reference/responses-calibration_terms.html>`__
     says that for least squares calibration "the user must return each of n
     residuals separately as a separate calibration term". It also has `this same
     example <https://snl-dakota.github.io/docs/6.24.0/users/usingdakota/examples/additionalexamples.html>`__, with two outputs.

   * **At least as many outputs as parameters.** With fewer, the data cannot
     determine all the parameters. The `SciPy manual
     <https://docs.scipy.org/doc/scipy/reference/generated/scipy.optimize.least_squares.html>`__
     says that its Levenberg-Marquardt method "doesn't work" in this case, and
     `Dakota <https://snl-dakota.github.io/docs/6.24.0/users/usingdakota/studytypes/modelcalibration.html>`__ cannot give confidence
     intervals. This is a minimum: more data than that is better.

   * **More than one starting point.** NL2SOL is a local method, and its answer
     can depend on where it starts. The `Dakota manual
     <https://snl-dakota.github.io/docs/6.24.0/users/usingdakota/studytypes/modelcalibration.html>`__ describes repeating the calibration
     from different starting points.

Model files
-----------

#. `Rosen.py <https://github.com/NHERI-SimCenter/quoFEM/blob/master/Examples/qfem-0006/src/Rosen.py>`__:
   This file is a Python script which computes :math:`f_1` and :math:`f_2`, and
   writes them on one line to ``results.out``, in the order in which the
   outputs are defined in the **QoI** tab. It is supplied to the **Input
   Script** field of the **FEM** tab. Because it writes ``results.out`` itself,
   no **Postprocess Script** is needed.

#. `RosenParams.py <https://github.com/NHERI-SimCenter/quoFEM/blob/master/Examples/qfem-0006/src/RosenParams.py>`__:
   This file is a Python script which defines the parameters ``X`` and ``Y``. It
   is supplied to the **Parameters Script** field of the **FEM** tab. *The
   literal values which are assigned to variables in this file will be varied
   at runtime by the UQ engine.*

#. `minimumValue.txt <https://github.com/NHERI-SimCenter/quoFEM/blob/master/Examples/qfem-0006/src/minimumValue.txt>`__:
   This file has the data: one line with a :math:`0` for each of the two
   outputs. It is supplied to the **Calibration data file** field of the **UQ**
   tab.

UQ Workflow
-----------

1. In the **UQ** tab, select **Dakota** as the engine and **Deterministic
   Calibration** as the method category, and enter the following inputs:

   +----------------------------+----------------------+-------------------------------------------------------------+
   | Input                      | Value                | Meaning                                                     |
   +============================+======================+=============================================================+
   | **Method**                 | NL2SOL               | a least squares method that uses the slopes of the outputs  |
   +----------------------------+----------------------+-------------------------------------------------------------+
   | **Max # Iterations**       | 50                   | the method stops after this many steps, if not before       |
   +----------------------------+----------------------+-------------------------------------------------------------+
   | **Convergence Tol**        | 1e-10                | the method stops when a step improves the fit by less       |
   +----------------------------+----------------------+-------------------------------------------------------------+
   | **Calibration data file**  | ``minimumValue.txt`` | the data the outputs are compared with                      |
   +----------------------------+----------------------+-------------------------------------------------------------+

2. In the **FEM** tab, select the two Python scripts described above.

3. In the **RV** tab, both parameters have the **ContinuousDesign**
   distribution: they have no probabilities, only bounds and a point to start
   from.

   +-----------+-----------------+-----------------+-------------------+
   | Parameter | Lower bound     | Upper bound     | Initial point     |
   +===========+=================+=================+===================+
   | ``X``     | :math:`-2`      | :math:`2`       | :math:`0`         |
   +-----------+-----------------+-----------------+-------------------+
   | ``Y``     | :math:`-2`      | :math:`2`       | :math:`0`         |
   +-----------+-----------------+-----------------+-------------------+

4. In the **QoI** tab, define the two outputs, ``f1`` and ``f2``, each of
   length 1.

5. Click **RUN**.

Results
-------

The **Summary** shows the best value of each parameter, which is the known
minimum:

+-----------+------------+
| Name      | Best value |
+===========+============+
| ``X``     | 1          |
+-----------+------------+
| ``Y``     | 1          |
+-----------+------------+

**Model Runs** shows the 36 runs of the model that it took. Most steps of the
method are three runs: one at the new point, and one with each parameter
changed a little, to find the slopes. Select the columns for ``X`` and ``Y`` to
see the method follow the valley from :math:`(0, 0)` to :math:`(1, 1)`.
