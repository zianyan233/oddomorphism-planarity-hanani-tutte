#!/usr/bin/env python3
"""Independent, exact replay of crossing systems and parity transfers."""
from collections import defaultdict
from itertools import combinations, permutations

def independent(e, f):
    return not set(e).intersection(f)

def cross(e, f, r):
    a, b = sorted(r[x] for x in e)
    return int(sum(a < r[x] < b for x in f) == 1)

def delta(e, f, s):
    return (sum(s(x, f) for x in e) + sum(s(x, e) for x in f)) % 2

def solve(vertices, edges, rank):
    cols = {(v, e): i for i, (v, e) in enumerate(
        (v, e) for e in edges for v in vertices if v not in e)}
    pivots = {}
    for e, f in combinations(edges, 2):
        if not independent(e, f):
            continue
        row = sum(1 << cols[v, f] for v in e) | sum(1 << cols[v, e] for v in f)
        rhs = cross(e, f, rank)
        while row:
            p = row.bit_length() - 1
            if p not in pivots:
                pivots[p] = row, rhs
                break
            r, b = pivots[p]
            row ^= r
            rhs ^= b
        else:
            if rhs:
                return None
    sol = 0
    for p, (row, rhs) in sorted(pivots.items()):
        if ((row & sol).bit_count() % 2) != rhs:
            sol |= 1 << p
    def switch(v, e):
        return ((sol >> cols[v, e]) & 1) if (v, e) in cols else 0
    assert all(delta(e, f, switch) == cross(e, f, rank)
               for e, f in combinations(edges, 2) if independent(e, f))
    return switch

def canon(e):
    return tuple(sorted(e))

def odd_data(phi, F, V, G, w):
    vf = {v: [x for x in phi if phi[x] == v] for v in V}
    ef = defaultdict(list)
    for i in F:
        e = canon(map(phi.get, i))
        assert e in G
        ef[e].append(i)
    vertex = all(sum(w[x] for x in vf[v]) % 2 == 1 for v in V)
    local = all(sum(x in i for i in ef[e]) % 2 == w[x]
                for x in phi for e in G if phi[x] in e)
    return vf, ef, vertex, local

def test_transfer(phi, F, V, G, w, orders):
    vf, ef, vertex, local = odd_data(phi, F, V, G, w)
    assert vertex and local
    assert all(len(ef[e]) % 2 for e in G)
    tested = systems = 0
    for order in orders:
        r = {v: i for i, v in enumerate(order)}
        for reverse in (False, True):
            # Reverse the order inside fibers without changing the block order.
            rr = {x: i for i, x in enumerate(sorted(phi, key=lambda x:
                  (r[phi[x]], -x if reverse else x)))}
            ss = solve(phi, F, rr)
            assert ss is not None
            def t(v, e):
                return sum(w[x] * ss(x, j) for x in vf[v] for j in ef[e]) % 2
            assert solve(V, G, r) is not None
            for e, f in combinations(G, 2):
                if not independent(e, f):
                    continue
                traces = 0
                for i in ef[e]:
                    for j in ef[f]:
                        assert independent(i, j)
                        assert cross(i, j, rr) == cross(e, f, r)
                        traces ^= delta(i, j, ss)
                        tested += 1
                assert delta(e, f, t) == traces == cross(e, f, r)
            systems += 1
    return systems, tested

def positive():
    V = tuple(range(5))
    G = [(0,1),(0,2),(0,3),(1,2),(2,3),(1,3)]  # K4 + isolated vertex
    phi, w, F = {}, {}, []
    for _ in range(3):
        n = len(phi)
        phi.update({v+n: v for v in V})
        w.update({v+n: 1 for v in V})
        F.extend(canon([a+n,b+n]) for a,b in G)
    for a,b in G:  # Planar squares: extra even vertices in both fibers.
        n = len(phi)
        phi.update({n: a, n+1: a, n+2: b, n+3: b})
        w.update({n+j: 0 for j in range(4)})
        F.extend((n+i,n+j) for i in (0,1) for j in (2,3))
    # Add one bridge joining two components; the weak witness deletes it.
    bridge = (0, 6)
    assert bridge not in F
    assert odd_data(phi, F+[bridge], V, G, w)[2:] == (True, False)
    grouped = {x: i for i,x in enumerate(sorted(phi, key=lambda x: (phi[x],x)))}
    assert solve(phi, F+[bridge], grouped) is not None
    n, m = test_transfer(phi, F, V, G, w, permutations(V))
    print(f"PASS: weak witness, mixed local parities, isolated target vertex; {n} exact systems, {m} lift-pair checks")

def connected():
    V = tuple(range(4))
    G = list(combinations(V, 2))
    phi = {x: x for x in V}
    w = dict.fromkeys(V, 1)
    F = []
    # Subdivide each edge twice, colouring along it a,b,a,b.
    # New internal vertices are locally even; old vertices are locally odd.
    for a, b in G:
        n = len(phi)
        phi.update({n: b, n+1: a})
        w.update({n: 0, n+1: 0})
        F.extend([canon((a,n)), canon((n,n+1)), canon((n+1,b))])
    seen = {0}
    for _ in phi:
        seen.update(x for i in F if seen.intersection(i) for x in i)
    assert set(phi) == seen
    n, m = test_transfer(phi, F, V, G, w, permutations(V))
    print(f"PASS: connected subdivided K4, odd paths; {n} exact systems, {m} lift-pair checks")

def negatives():
    V = tuple(range(6))
    G = sorted({canon((i,(i+1)%6)) for i in V} |
               {canon((i,(i+3)%6)) for i in V})
    assert len(G) == 9 and all(a % 2 != b % 2 for a,b in G)
    F = sorted({canon((i+6*z, (i+1)%6+6*z)) for i in V for z in (0,1)} |
               {(i,i+6) for i in V})
    phi = {i+6*z: (i+3*z)%6 for i in V for z in (0,1)}
    w = dict.fromkeys(phi, 1)
    assert odd_data(phi,F,V,G,w)[2:] == (False,True)
    nat = {v:v for v in V}
    assert solve(phi,F,{v:v for v in phi}) is not None
    assert solve(V,G,nat) is None
    counts = {e: sum(independent(e,f) for f in G) for e in G}
    assert all(d == 4 for d in counts.values())
    assert sum(cross(e,f,nat) for e,f in combinations(G,2) if independent(e,f)) % 2 == 1
    print("PASS: hexagonal-prism cover of K3,3 is locally odd but fails vertex-fiber parity")
    phi = {2*j+t: e[t] for j,e in enumerate(G) for t in (0,1)}
    F = [(2*j,2*j+1) for j in range(len(G))]
    first = {min(x for x in phi if phi[x] == v) for v in V}
    w = {x: int(x in first) for x in phi}
    _, ef, vert, local = odd_data(phi,F,V,G,w)
    assert vert and not local and all(len(ef[e]) == 1 for e in G)
    assert solve(phi,F,{x:x for x in phi}) is not None
    print("PASS: disjoint-edge lift of K3,3 has both global fiber counts odd but fails local incidence parity")

def obstruction():
    for name, V, G in [
            ("K5", tuple(range(5)), list(combinations(range(5), 2))),
            ("K3,3", tuple(range(6)), [(v,w) for v in range(3) for w in range(3,6)])]:
        pairs = [(i,j) for i,j in combinations(G,2) if independent(i,j)]
        # Sum all rows: every vertex-edge switch occurs an even number of times.
        for i in G:
            for v in V:
                if v not in i:
                    assert sum((i == a and v in b) or (i == b and v in a)
                               for a,b in pairs) % 2 == 0
        for order in permutations(V):
            r = {v: i for i,v in enumerate(order)}
            assert sum(cross(a,b,r) for a,b in pairs) % 2 == 1
        print(f"PASS: {name} all-row obstruction at every vertex order")

if __name__ == "__main__":
    positive()
    connected()
    negatives()
    obstruction()
