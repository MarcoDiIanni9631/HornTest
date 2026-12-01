# Validation of the Docker image

We ran the full benchmark inside the Docker image and compared the results
with the ones in `experiments/`.

- 206 contracts, 2 routes (yul2chc and SolCMC): 412 runs
- compared: generated tests, constraints and Foundry results
- result: **410 of 412 runs give the same results**

The 2 differences are SolCMC runs that are close to the 600 s timeout.
Timeouts depend on the speed of the machine, so a run near the limit can
stop at a different point and give slightly different tests.
