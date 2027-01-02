
# Optimization

|  |  |
|----------|------|
| Problem files | [quo-06](https://github.com/claudioperez/SimCenterDocumentation/tree/examples/docs/common/user_manual/examples/desktop/quoFEM/src/quo-06) |

In this example, a **parameter estimation** routine is used to solve a classical optimization problem for which an analytic solution is known.

The Rosenbrock function is a *test function* that is often used to evaluate numerical optimization algorithms. It is given by the following expression:
$$ f(x, y)=(a-x)^{2}+b\left(y-x^{2}\right)^{2} $$

Here $a=1$ and $b=100$, and the minimum is $f=0$ at $(a, a^2) = (1, 1)$.

Parameter estimation finds the parameters for which the sum of the squared differences between the outputs of the model and the data is smallest. The Rosenbrock function is a sum of two squares, so the model has its two parts as outputs, and the data for both is $0$:
$$ f_1 = a-x, \qquad f_2 = \sqrt{b}\left(y-x^{2}\right) $$



The following parameters are defined in the **RV** tab of quoFEM:



1. First variable, `X`: **ContinuousDesign**, with a lower bound of $-2$, an upper bound of $2$, and an initial point of $0$

1. Second variable, `Y`: **ContinuousDesign**, with a lower bound of $-2$, an upper bound of $2$, and an initial point of $0$


## UQ Workflow


To define the uncertainty workflow in quoFEM, select **Deterministic Calibration** for the **Dakota Method Category**, and enter the following inputs:



|   |   |
|---|---|
| **Convergence Tol** | 1e-10 |
| **Max # Iterations** | 50 |
| **Method** | NL2SOL |



## Model Files

The following files make up the **FEM** model definition.


#. [Rosen.py](https://github.com/NHERI-SimCenter/quoFEM/blob/master/Examples/qfem-0006/src/Rosen.py): This file is a Python script which implements the two parts of the Rosenbrock function. It is supplied to the **Input Script** field of the **FEM** tab. Because this file write directly to `results.out`, it obviates the need for supplying a **Postprocess Script**. When invoked in the workflow, the Python routine is supplied a set of random variable realizations through the star-import of the script supplied to the **Parameters Script** field.

#. [RosenParams.py](https://github.com/NHERI-SimCenter/quoFEM/blob/master/Examples/qfem-0006/src/RosenParams.py): This file is a Python script which defines the problem's random variables as objects in the Python runtime. It is supplied to the **Parameters Script** field of the **FEM** tab. *The literal values which are assigned to variables in this file will be varied at runtime by the UQ engine.*

#. [minimumValue.txt](https://github.com/NHERI-SimCenter/quoFEM/blob/master/Examples/qfem-0006/src/minimumValue.txt): This file has the data, a $0$ for each of the two outputs. It is supplied to the **Calibration data file** field of the **UQ** tab.



## Results

The solution converges to the known minimum, $x=1$ and $y=1$.

The outputs have to be $f_1$ and $f_2$, and not only their sum of squares $f$. NL2SOL is a least squares method, and with one output it has one equation for two parameters: it then stops at $x=0.345$, $y=0.11$, which is not the minimum.
