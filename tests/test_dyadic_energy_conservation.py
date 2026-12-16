"""Numerical verification & negative controls for closed-boundary dyadic shell energy balance."""

from __future__ import annotations

import math
import pytest


def dyadic_net_transfers(fluxes: list[float]) -> list[float]:
    """Given interface fluxes F_0..F_N (len N+1), return shell transfers T_n = F_n - F_{n+1}."""
    if len(fluxes) < 2:
        raise ValueError("Need at least 2 interface fluxes (F_0, F_1)")
    return [fluxes[i] - fluxes[i + 1] for i in range(len(fluxes) - 1)]


def dyadic_viscous_dissipation(energies: list[float], nu: float, k0: float = 1.0) -> float:
    if nu < 0.0 or any(e < 0.0 for e in energies):
        raise ValueError("Viscosity nu and shell energies must be non-negative")
    return sum(nu * ((k0 * (2.0**n)) ** 2) * e for n, e in enumerate(energies))


def test_closed_boundary_flux_conservation_and_viscous_decay() -> None:
    fluxes = [0.0, 1.35, -0.42, 2.71, 0.88, 0.0]
    transfers = dyadic_net_transfers(fluxes)
    assert math.isclose(sum(transfers), 0.0, abs_tol=1e-14)

    energies = [1.0, 0.5, 0.25, 0.125, 0.0625]
    diss = dyadic_viscous_dissipation(energies, nu=1e-3)
    assert diss > 0.0
    assert sum(energies) - 0.01 * diss < sum(energies)


def test_open_boundary_and_negative_viscosity_controls() -> None:
    open_fluxes = [0.0, 1.0, 0.5]
    assert not math.isclose(sum(dyadic_net_transfers(open_fluxes)), 0.0, abs_tol=1e-9)
    with pytest.raises(ValueError):
        dyadic_viscous_dissipation([1.0], nu=-0.1)
