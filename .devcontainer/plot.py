import re
from pathlib import Path
import numpy as np
import matplotlib.pyplot as plt

nu = 2e-5
case = Path("case")
times = [p for p in case.iterdir() if re.fullmatch(r"\d+(\.\d+)?", p.name)]
last = max(times, key=lambda p: float(p.name))

def read(name):
    text = (last / name).read_text()
    m = re.search(r"internalField\s+nonuniform\s+List<\w+>\s+(\d+)\s*\((.*?)\)\s*;",
                  text, re.S)
    values = m.group(2).replace("(", " ").replace(")", " ").split()
    return np.array(values, float).reshape(int(m.group(1)), -1)

y = read("Cy")[:, 0]
U = read("UMean")[:, 0]
R = read("UPrime2Mean")          # xx xy xz yy yz zz

# average over x-z planes (cells are uniform in x and z)
levels, idx = np.unique(np.round(y, 7), return_inverse=True)
avg = lambda f: np.bincount(idx, f) / np.bincount(idx)
U = avg(U)
rms = [np.sqrt(avg(R[:, i])) for i in (0, 3, 5)]

# friction velocity from both walls
u_tau = np.sqrt(nu * 0.5 * (U[0]/levels[0] + U[-1]/(2 - levels[-1])))
print("Re_tau =", u_tau / nu)

half = levels < 1
yp = levels[half] * u_tau / nu

plt.semilogx(yp, U[half]/u_tau, "o-", label="LES")
plt.semilogx(yp[yp < 10], yp[yp < 10], "--", label="U+ = y+")
plt.semilogx(yp[yp > 30], np.log(yp[yp > 30])/0.41 + 5.2, "--", label="log law")
plt.xlabel("y+"); plt.ylabel("U+"); plt.legend()
plt.savefig("mean_velocity.png", dpi=200); plt.close()

for r, label in zip(rms, ["u rms", "v rms", "w rms"]):
    plt.plot(yp, r[half]/u_tau, label=label)
plt.xlabel("y+"); plt.ylabel("rms / u_tau"); plt.legend()
plt.savefig("rms.png", dpi=200)
