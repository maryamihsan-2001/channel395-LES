import re
from pathlib import Path
import numpy as np
import matplotlib.pyplot as plt

nu = 2e-5

def load(case):
    times = [p for p in Path(case).iterdir() if re.fullmatch(r"\d+(\.\d+)?", p.name)]
    last = max(times, key=lambda p: float(p.name))
    def read(name):
        text = (last / name).read_text()
        m = re.search(r"internalField\s+nonuniform\s+List<\w+>\s+(\d+)\s*\((.*?)\)\s*;", text, re.S)
        v = m.group(2).replace("(", " ").replace(")", " ").split()
        return np.array(v, float).reshape(int(m.group(1)), -1)
    y, idx = np.unique(np.round(read("Cy")[:, 0], 7), return_inverse=True)
    avg = lambda f: np.bincount(idx, f) / np.bincount(idx)
    U = avg(read("UMean")[:, 0])
    R = read("UPrime2Mean")
    ut = np.sqrt(nu * 0.5 * (U[0] / y[0] + U[-1] / (2 - y[-1])))
    h = y < 1
    rms = [np.sqrt(avg(R[:, i]))[h] / ut for i in (0, 3, 5)]
    print(case, "Re_tau =", round(ut / nu, 1))
    return y[h] * ut / nu, U[h] / ut, rms

means = np.loadtxt("chan395.means", comments="#")       # y, y+, U+, ...
stress = np.loadtxt("chan395.reystress", comments="#")  # y, y+, uu, vv, ww, ...
runs = {"LES Cs=0.17": load("case"), "LES Cs=0.10": load("caseCs010")}

plt.semilogx(means[1:, 1], means[1:, 2], "k", label="DNS (MKM)")
for name, (yp, U, _) in runs.items():
    plt.semilogx(yp, U, "o-", ms=3, label=name)
plt.xlabel("y+"); plt.ylabel("U+"); plt.legend()
plt.savefig("compare_U.png", dpi=200); plt.close()

fig, ax = plt.subplots(1, 3, figsize=(13, 4))
for i, comp in enumerate("uvw"):
    ax[i].plot(stress[:, 1], np.sqrt(stress[:, 2 + i]), "k", label="DNS")
    for name, (yp, _, rms) in runs.items():
        ax[i].plot(yp, rms[i], label=name)
    ax[i].set_xlabel("y+"); ax[i].set_title(comp + " rms+"); ax[i].legend()
fig.tight_layout(); fig.savefig("compare_rms.png", dpi=200)
