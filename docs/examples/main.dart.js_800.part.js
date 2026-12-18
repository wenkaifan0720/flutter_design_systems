((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,V,G,A3,T,A4,D,O,A5,L,A6,P,W,A7,I,A8,A9,Q,Aa,Ab,A_,X,Ac,Ad,Ae,A0,R,Af,Ag,U,S,Ah,Ai,Aj,Ak,A1,Al,N,H,M,Am,An,Ao,Ap,Aq,A={
nPq(d){var x,w,v,u,t=null,s=Q.wf(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=B.d(new D.e(s).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
s=B.d(new D.e(s).aY(r),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=q===0
v=w?t:new D.e(d.a.c.b.b).aY(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=N.dS
break A}u=N.eS
break A}s=A.n8L(v,w?t:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),x,t,u,s)
x=d.a.c.b.b
v=B.d(new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).aY(p),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return B.a([s,A.n8L(t,t,v,B.d(new D.e(d.a.c.b.b).q0(o),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x)],y.z)},
oxX(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=B.d(new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=B.d(new D.e(w).pk(x.gpB(),t),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=A.n8L(u,u,v,B.d(new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,x)
break A}return x},
nP5(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wd(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glb()
s=Q.we(s)
return B.h(B.a([E.Xt(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.afQ(new E.bvR(t.c,t.a,t.b,p,0,60,r,s,x),x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nOM(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.cP(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.cO():m).b.r,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.cP(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.cO():m).b.r,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wb(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bw1(n,m,new A.kgE(d),new D.e(x.b.b).glb(),Q.wc(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.Xt(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),E.afQ(p,w,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
oBh(d){var x=null
return An.vH(B.J(x,x,x,B.tT(C.m,x,d.f,C.dZ,B.uL(),new A.lmF(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lmG(d),y.H)},
oAS(d){return new A.lfP(d)},
nQZ(d){var x
d.e.fJ(M.dr)
x=d.a.c
new A.lhh().$1(x.c)
x.W()},
oB3(d){var x,w,v,u,t,s,r,q,p,o=null,n="Search tasks",m="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",l="Aufgaben durchsuchen",k=d.a.c,j=k.c,i=k.gjo(),h=J.hf(d.a.c.z.a[3])&&j.gng()
k=d.a.c
x=k.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.aYO(B.a([E.Xu(E.xs(B.b6(F.aBi,o,o,o,o,o,o,o,o,o,o,o,o,o),k.gdV(),o,x,o),x),d.giB()],v),o,w)
t=new A.liB()
w=d.a.c.b.b
x=new D.e(w).j(n,m,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",l)
x=B.J(o,o,o,E.ntq(d.e,new D.e(w).j(n,m,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",l),new A.lk_(d)),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,x,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o)
w=A.oAB(d)
k=j.giZ()
s=d.a
if(k===0)k=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{k=s.c.b.b
k=new D.e(k).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(k).dL(j.giZ())+")"}w=E.l9(B.d(k,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,F.dDU,!1,o,w,!1)
k=d.a.c
s=k.e
r=B.b6(s?K.Ty:F.cIM,o,o,o,o,o,o,o,o,o,o,o,o,o)
k=k.b.b
k=B.a([x,A_.tr(w,o,o,8,E.l9(B.d(s?new D.e(k).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(k).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,r,!1,o,new A.lk0(d),!1),8)],v)
if(j.giZ()>0){x=B.a([],v)
w=j.a
if(w!==L.fn)x.push(t.$2(new D.e(d.a.c.b.b).tq(w),new A.lk1(d)))
for(w=j.d,w=w.gaN(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.c7(s),new A.lk2(d,s)))}for(w=j.e,w=w.gaN(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.cZ(s),new A.lk3(d,s)))}k.push(A1.hX(x,M.av,C.w,8,8))}if(d.a.c.e)k.push(A.ozM(d))
x=d.a
if(h){w=B.b6(K.Tz,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=x.c.b.b
s=B.d(new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
r=B.d(new D.e(x).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
q=A.oAS(d)
p=E.a2I(B.a([E.l9(B.d(new D.e(x).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,o,!1,o,q,!1)],v),w,r,K.Bb,s)}else{w=B.b6(K.a9B,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=x.c.b.b
s=B.d(new D.e(x).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
p=E.a2I(C.aD,w,B.d(new D.e(x).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),K.Bb,s)}x=d.a.c
if(x.y!==L.eq){k=B.aL(k,y.l)
k.push(d.jR(new A.lk4(p)))
return E.n8J(A.afT(B.h(k,C.k,o,C.b,C.j,16,C.c),o,o,!0,u),x.gdV())}k=B.aL(k,y.l)
w=i.length
if(w===0)k.push(p)
else k.push(E.Xt(B.d(new D.e(d.a.c.b.b).oo(w),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)))
return E.n8J(A.afT(Aq.t9(0,o,C.m,o,C.u,o,M.h6,o,o,o,!1,o,C.y,!1,B.a([new At.ob(B.h(k,C.k,o,C.b,C.j,16,C.c),o),Au.Jl(new A.lk5(i,d),i.length,o),Av.a0r],v)),o,o,!1,u),x.gdV())},
ozM(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=y.N,k=A.nQu(d,T.fI(d.a.c.d,l)),j=d.a.c
j=B.J(m,m,m,E.eKV(m,B.d(new D.e(j.b.b).or(T.fI(j.d,l).a.a),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),K.Er,m),!1,m,m,m,m,m,!1,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,!0,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)
x=d.a.c
w=y.p
x=H.bd(M.L,B.a([j,E.Kj(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),!1,m,x.goq(),!1)],w),M.ax,C.w,M.L,8,8,m)
j=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=k.length,t=y.v,s=0;s<k.length;k.length===u||(0,B.H)(k),++s){r=k[s]
q=r.a
p=r.c
p.toString
o=d.a.c
n=B.mz(l)
n.D(0,o.d)
v.push(new E.ag1(q,new E.a2E(p,q,new T.lD(n,t).gag(0)===0?m:r.b,m,m,m),m))}return B.h(B.a([x,E.ntz(v,j)],w),C.k,m,C.b,C.j,8,C.c)},
ozZ(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cu([p],o),m=d.a.c
if(m.e)x=T.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.Hv(new A.bXv(x,q),q):new A.aTn(o.cZ(e.e),q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c7(e.d)
v=d.a.c.b.b
u=v===I.ao?"\u060c ":" \xb7 "
t=E.wt(new B.a6(!0,o,q),new A.lak(d,e),x,B.d(m+u+new D.e(v).hK(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),w,q,q)
o=d.a.c
if(o.e)t=new B.cV(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=o.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=E.ntt(t,B.a([new E.Nh(m,new A.lal(d,n,e),!1),new E.Nh(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.lam(d,n),!0)],y.o))
if(d.a.c.e)r=s
else{if(x){o=d.c
o.toString
o=E.cP(o)
if(o==null)o=$.cO()
m=d.c
m.toString
m=E.ntk(o.a,E.q6(m)+1)
o=m}else o=C.E
r=new B.aA(o,!0,H.D(B.a([H.R(s,1),new B.n(Ak.mj,A.oA9(d,n,p),q)],y.p),C.h,q,C.b,C.j,0,q,q),q)}if(!f)return r
p=d.c
p.toString
p=E.cP(p)
return new B.ad(new B.ai(q,q,new B.c7(C.p,C.p,new B.au((p==null?$.cO():p).a.ch,1,C.O,-1),C.p),q,q,q,q,C.V),C.cL,r,q)},
nQu(d,e){var x,w,v,u,t=null,s=e.gf8(e)&&J.n8(d.a.c.z.a[3],new A.l9g(e)).cK(0,new A.l9h()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}u=B.b6(s?F.cJ6:K.FS,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new E.zk(x,new A.l9i(d,e,s),u,!1),new E.zk(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.l9j(d,e),B.b6(F.cIS,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.zk(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.l9k(d,e),B.b6(K.aBk,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.Z)},
oA9(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===I.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.n8G(new A.laG(t+s+f),A.nQu(d,e),u)},
bq7(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bq7=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cI(),$async$bq7)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bq7,w)},
nQN(d,e){return A.bq7(d,e,new A.lh2(d,e))},
ejK(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ejK=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mbP(null,new A.lgv(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ejK)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bq7(d,e,new A.lgx(d,e,u)),$async$ejK)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ejK,w)},
lbn(d){return A.oAk(d)},
oAk(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$lbn=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u={}
t=d.a.c
s=t.c
u.a=s.a
u.b=s.b
u.c=s.d
u.d=s.e
v=d.c
v.toString
t=t.b.b
x=2
return B.ae(A.mbP(new A.ldW(u,d),new A.ldY(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lbn)
case 2:return B.ap(null,w)}})
return B.aq($async$lbn,w)},
oAB(d){return new A.lfv(d)},
oHe(d){return new G.a5(new A.m4D(d),null)},
mbP(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mcJ(x,i))
return E.o5u(e,g,v==null?C.aD:v,w,i)}return E.csp(u,new A.mcK(d,h,e,f,i),g,i)},
ls_(d,e,f){var x,w,v,u,t=null,s=E.Xt(B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=G.a_(f,0,y.h),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Y())
q.push(u.b.$1(u.a<f.length-1))}return B.h(B.a([s,E.eJ5(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
oCg(d){var x,w,v,u,t,s=null,r="Zeiterfassung",q=d.a.c,p=q.w,o=new D.e(q.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),n=B.a([],y.A)
for(x=y.D,w=0;w<2;++w){v=Aa.eL[w]
u=new D.e(d.a.c.b.b)
n.push(new E.uh(v,[u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],x))}t=E.n8O(q.gV8(),o,n,p,y.aG)
q=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
q=E.aYO(B.a([d.giB()],y.p),s,q)
return A.afT(d.jR(new A.lyA(t,d,p)),s,1136,!0,q)},
nRs(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qj(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Xu(E.xs(B.b6(K.a9C,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lsw(d),v,x,v),x)
w=H.R(B.J(v,v,v,new B.a6(!0,new G.a5(new A.lsy(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return H.D(B.a([x,w,E.Xu(E.xs(B.b6(K.a9D,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lsz(d),v,u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
oBF(a8,a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=a8.c
a7.toString
a7=E.cP(a7)
if(a7==null)a7=$.cO()
x=a8.c
x.toString
x=E.cP(x)
w=(x==null?$.cO():x).a
x=a8.a.c
v=x.Q
u=x.mp(v)
x=a8.c
x.toString
x=B.S(x,C.z)
x=x==null?a6:x.gR()
t=(x==null?C.x:x).a_(1)>=1.6
if(u.length===0)return E.a2I(C.aD,F.aCK,a6,K.Bb,B.d(new D.e(a8.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6))
x=a8.a.c.pv(v,a9)
s=y.p
r=B.a([],s)
for(q=a8.a.c.nl(v),p=q.length,a7=a7.b.x,o=w.cQ,n=y.R,m=w.cY,l=0;l<q.length;q.length===p||(0,B.H)(q),++l){k=q[l]
j=new D.e(a8.a.c.b.b).nk(k)
if(t)i="\n"
else i=a8.a.c.b.b===I.ao?"\u060c ":" \xb7 "
h=a8.a.c
h=new D.e(h.b.b).aY(h.hp(v)[B.b5(k)-1])
i=B.a([new B.bQ(i+h,a6,a6,C.a2,a6,a6,a6,a6,a6,a6,new B.aD(!0,m,a6,a6,a6,a6,a6,C.aF,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6))],n)
h=B.a([],s)
for(g=C.d.gaN(u),f=new B.mb(g,new A.lrL(k));f.B();){e=g.gF().a
d=e[4]
a0=a8.a.c.b.b
a1=D.aW(e[3],a0)
a0=new D.e(a0).fN(e[5])
a2=new D.e(a8.a.c.b.b).fN(e[1])
a3=a8.a.c
a4=a3.b.b===I.ao?"\u060c ":" \xb7 "
a3=a3.c7(e[4])
a5=t?"\n"+new D.e(a8.a.c.b.b).aY(e[1]-e[5]):""
e=t?a6:new B.N(new D.e(a8.a.c.b.b).aY(e[1]-e[5]),a6,a7.cE(o,V.a6),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6)
h.push(new E.Ng(new B.N(a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),new B.N(a0+"\u2013"+a2+a4+a3+a5,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),new A.Hv(new A.bmv(d,a6),a6),e,a6,a6,!1,a6))}r.push(new E.a2C(new B.N(a6,new B.bQ(j,i,a6,C.a2,a6,a6,a6,a6,a6,a6,a6),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),B.h(h,C.k,a6,C.b,C.j,0,C.c),!1,a6,k,a6))}return E.nt3(r,x,K.eRH,!0,new A.lrM(a8,v))},
oCy(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kz(7,f)
for(x=0;x<7;++x)e[x]=B.U(B.an(a0),B.aw(a0),B.aG(a0)+x,0,0,0,0)
w=d.a.c.hp(a0)
v=y.s
u=B.a([],v)
for(f=G.a_(e,0,f),t=J.P(f.a),f=f.b,s=new G.a0(t,f);s.B();){r=s.c
r=r>=0?new B.v(f+r,t.gF()):B.M(B.Y())
q=d.a.c.b.b
u.push(new D.e(q).gcs()[B.b5(r.b)-1]+" "+new D.e(q).aY(w[r.a]))}f=d.c
f.toString
f=B.S(f,C.z)
f=f==null?k:f.gR()
f=(f==null?C.x:f).a_(12)
t=d.a.c.b.b
s=new D.e(t).j(j,i,h,g)
t=C.d.aD(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===I.ao?I.ce[B.b5(o)-1]:new D.e(u).gcs()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=G.a_(w,0,y.S),n=J.P(q.a),q=q.b,m=new G.a0(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gF()):B.M(B.Y())
r.push(new R.cG(l.a,l.b/60))}u=B.a([new R.dd(u,r)],y.c)
r=new D.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a6(!0,E.nt5(v,180*C.i.G(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
lsL(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lsL=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.g)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mbP(new A.ltm(u,d),new A.ltn(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lsL)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n0Q(t,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.ap(null,w)}})
return B.aq($async$lsL,w)},
nRt(d){return new A.ltI(d)},
oBX(d){return new A.lu0(d)},
lxA(d){var x=0,w=B.ar(y.H),v
var $async$lxA=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.csp(null,new A.ly6(d),v,y.y),$async$lxA)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fc(I.bj)}return B.ap(null,w)}})
return B.aq($async$lxA,w)},
lqF(d,e,f,g,h,i,j){return new A.lrr(e,f,i,d,h,g,j)},
oC2(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.cP(i)
if(i==null)i=$.cO()
x=y.Y
w=A.ls_(d,new D.e(d.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.lvv(d),new A.lvw(d,i.a.e9)],x))
i=d.a.c.b.b
v=new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.lqF(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gCU(),new A.lvy(j),L.ix,j.a,y.Q)
t=new D.e(i).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.ls_(d,v,B.a([u,A.lqF(d,t,new A.lvz(d),new A.lvA(j),Aw.xq,s,y.i),A.lqF(d,new D.e(i).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lvB(),new A.lvC(j),I.i9,j.b,y.aa),A.lqF(d,new D.e(i).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.lvD(d),new A.lvE(j),Ax.GT,j.c,y.y)],x))
i=d.a.c.b.b
s=E.Xt(B.d(new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=y.p
q=B.h(B.a([s,E.ntp(new A.lvF(d),5,60,5,new A.lvG(j),new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),t/60)],u),C.k,n,C.b,C.j,0,C.c)
t=new A.lxp(P.et())
p=A.ls_(d,new D.e(d.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.lvH(d,t),new A.lvJ(d,t)],x))
o=A.ls_(d,new D.e(d.a.c.b.b).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.lvK(d)],x))
x=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.afT(new G.a5(new A.lvL(w,q,o,r,p,d),n),n,1136,!0,E.aYO(B.a([d.giB()],u),n,x))},
oHP(d,e,f){return E.n8R(d,new A.m5a(f),new R.ew(C.q.ct(e,60),C.q.a5(e,60),0))},
niV(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.x:x).a_(1)>=1.5)x="\n"
else x=d.a.c.b.b===I.ao?"\u060c ":" \xb7 "
return x},
elD(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).dL(0)+new D.e(d.a.c.b.b).dL(e):new D.e(x.c.b.b).dL(e)},
oF5(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.aYO(B.a([E.Xu(E.xs(B.b6(F.cIT,x,x,x,x,x,x,x,x,x,x,x,x,x),d.gip(),x,w,x),w),new G.cp(d.giB(),d.z)],y.p),x,v)
return A.afT(d.jR(new A.lON(d)),x,1136,!0,v)},
oDE(d,e,f,g){var x=null,w=new A.lFR()
return B.h(B.a([w.$2(E.Xt(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.Xt(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))),w.$3$level(B.iy(e.xf(),d.x,x,x),f.xf(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oEf(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj7()
v=B.aN(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lHY(j),v),v.l("b7.E"))
w=d.c
w.toString
w=E.cP(w)
t=(w==null?$.cO():w).a
w=d.c
w.toString
w=E.cP(w)
s=(w==null?$.cO():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gR()
q=(w==null?C.x:w).a_(1)
w=new A.lHj(d,j,s,x,t)
v=d.a
if(x){p=v.c
o=new D.e(p.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")
n=o
o=p
p=n}else{p=v.c
o=new D.e(p.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
n=o
o=p
p=n}p=B.d(p,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
p=E.eKV(Ae.m9,p,K.Pe,x?K.akC:K.akD)
o=o.b
if(x){v.toString
v=o.b
v=D.aW(i.b,v)}else{v.toString
v=new D.e(o.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")}o=x?t.cQ:t.cY
m=y.p
o=B.a([new B.a7(C.F,l,l,p,l),B.d(v,L.jh,l,l,l,l,l,l,l,l,s.ch.u(o),l,l,l,l,l)],m)
if(x)o.push(B.d(d.a.c.c7(i.d)+A.niV(d)+new D.e(d.a.c.b.b).os(j.a),l,l,l,l,l,l,l,l,l,s.r.u(t.cY),l,l,l,l,l))
else{if(r!=null){v=r.a
v=v[1]===I.ld&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
o.push(B.d(new D.e(v.b.b).l5(r,v.cZ(r.a[3])),l,l,l,l,l,l,l,l,l,s.r.u(t.cY),l,l,l,l,l))}else if(u.length===0)o.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.r.u(t.cY),l,l,l,l,l))}v=B.h(o,C.k,l,C.b,C.j,4,C.c)
p=d.a
if(k)k=w.$1(p.c.a.e.$0())
else{k=p.c.jv(C.eJ)
k=O.ll(new A.lHZ(w),d.a.c.a.e.$0(),k,y.k)}return new G.a5(new A.lI_(d,u,new A.lI9(x,d,q,u),x,E.afQ(B.h(B.a([v,k],m),C.k,l,C.cU,C.j,8,C.c),Ac.lc,l,l,l)),L.iN)},
oED(d){var x=$.dp(),w=B.U(B.an(x),B.aw(x),B.aG(x)+(1-B.b5(x)),0,0,0,0)
return new G.a5(new A.lKC(d,d.a.c.jc(w),d.a.c.hp(w)),null)},
oDS(d,e,f){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.z.a[4]
p=p==null?r:p.b
x=e.a
w=q.c7(e.d)
q=d.a.c.b.b
v=y.O
u=e.y
t=B.d(D.aW(e.b,q),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
q=p===x?B.J(r,r,r,F.fq1,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(q).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cV(B.J(r,r,u,E.wt(new B.a6(!0,new A.Hv(new A.bXv(u,r),new G.ay("today-plan-lead-"+x,v)),r),new A.lGe(d,e),!1,s,t,q,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new G.ay("plan-"+x,v))},
mZG(d){var x=0,w=B.ar(y.l),v
var $async$mZG=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o_P(),$async$mZG)
case 3:v=new A.bRo(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mZG,w)},
nlp(d){return A4.zH(new A.mdn(d),C.ac,null,C.ac,y.H)},
c_X:function c_X(d,e,f){this.c=d
this.d=e
this.a=f},
c0e:function c0e(){var _=this
_.e=_.d=$
_.c=_.a=null},
iFf:function iFf(d){this.a=d},
iFg:function iFg(d){this.a=d},
iFO:function iFO(d){this.a=d},
iFQ:function iFQ(d){this.a=d},
iKO:function iKO(d){this.a=d},
iKr:function iKr(d,e){this.a=d
this.b=e},
iKE:function iKE(){},
iIm:function iIm(d){this.a=d},
iIb:function iIb(d,e){this.a=d
this.b=e},
iIc:function iIc(d,e){this.a=d
this.b=e},
iIg:function iIg(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iGm:function iGm(d,e){this.a=d
this.b=e},
iGn:function iGn(d,e){this.a=d
this.b=e},
iId:function iId(d,e){this.a=d
this.b=e},
iIe:function iIe(d,e){this.a=d
this.b=e},
iIf:function iIf(d,e){this.a=d
this.b=e},
iIh:function iIh(d,e){this.a=d
this.b=e},
iIi:function iIi(d,e){this.a=d
this.b=e},
iIj:function iIj(d){this.a=d},
kgE:function kgE(d){this.a=d},
lmG:function lmG(d){this.a=d},
lmF:function lmF(d){this.a=d},
lmc:function lmc(d){this.a=d},
llY:function llY(d){this.a=d},
llK:function llK(d){this.a=d},
llm:function llm(d){this.a=d},
lll:function lll(d,e){this.a=d
this.b=e},
llj:function llj(){},
lli:function lli(d,e){this.a=d
this.b=e},
lkt:function lkt(d,e){this.a=d
this.b=e},
llk:function llk(d){this.a=d},
lfP:function lfP(d){this.a=d},
lhh:function lhh(){},
liB:function liB(){},
liG:function liG(d){this.a=d},
lk_:function lk_(d){this.a=d},
lip:function lip(d){this.a=d},
lk0:function lk0(d){this.a=d},
lk1:function lk1(d){this.a=d},
lio:function lio(){},
lk2:function lk2(d,e){this.a=d
this.b=e},
lin:function lin(d){this.a=d},
lk3:function lk3(d,e){this.a=d
this.b=e},
lim:function lim(d){this.a=d},
lk4:function lk4(d){this.a=d},
lk5:function lk5(d,e){this.a=d
this.b=e},
lak:function lak(d,e){this.a=d
this.b=e},
lal:function lal(d,e,f){this.a=d
this.b=e
this.c=f},
l9R:function l9R(d,e,f){this.a=d
this.b=e
this.c=f},
lam:function lam(d,e){this.a=d
this.b=e},
l9g:function l9g(d){this.a=d},
l9h:function l9h(){},
l9i:function l9i(d,e,f){this.a=d
this.b=e
this.c=f},
l8N:function l8N(d,e,f){this.a=d
this.b=e
this.c=f},
l9j:function l9j(d,e){this.a=d
this.b=e},
l9k:function l9k(d,e){this.a=d
this.b=e},
laG:function laG(d){this.a=d},
lh2:function lh2(d,e){this.a=d
this.b=e},
lgR:function lgR(d,e){this.a=d
this.b=e},
lgv:function lgv(d){this.a=d},
lgi:function lgi(d,e){this.a=d
this.b=e},
lgx:function lgx(d,e,f){this.a=d
this.b=e
this.c=f},
lfv:function lfv(d){this.a=d},
ldY:function ldY(d,e){this.a=d
this.b=e},
ldA:function ldA(d,e){this.a=d
this.b=e},
ld5:function ld5(d,e,f){this.a=d
this.b=e
this.c=f},
lcw:function lcw(d,e){this.a=d
this.b=e},
lbN:function lbN(d,e){this.a=d
this.b=e},
lcx:function lcx(d,e){this.a=d
this.b=e},
lbL:function lbL(d,e){this.a=d
this.b=e},
lcy:function lcy(d,e){this.a=d
this.b=e},
lbK:function lbK(d,e){this.a=d
this.b=e},
lcz:function lcz(d,e){this.a=d
this.b=e},
lbJ:function lbJ(d,e){this.a=d
this.b=e},
ldW:function ldW(d,e){this.a=d
this.b=e},
ldC:function ldC(d,e){this.a=d
this.b=e},
ldD:function ldD(d,e,f){this.a=d
this.b=e
this.c=f},
ld6:function ld6(d){this.a=d},
m4D:function m4D(d){this.a=d},
mcJ:function mcJ(d,e){this.a=d
this.b=e},
mcK:function mcK(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mcd:function mcd(d,e){this.a=d
this.b=e},
mce:function mce(d){this.a=d},
lyA:function lyA(d,e,f){this.a=d
this.b=e
this.c=f},
lyf:function lyf(d,e,f){this.a=d
this.b=e
this.c=f},
lsw:function lsw(d){this.a=d},
lsy:function lsy(d,e){this.a=d
this.b=e},
lsz:function lsz(d){this.a=d},
lrM:function lrM(d,e){this.a=d
this.b=e},
lrL:function lrL(d){this.a=d},
ltI:function ltI(d){this.a=d},
ltn:function ltn(d,e){this.a=d
this.b=e},
ltm:function ltm(d,e){this.a=d
this.b=e},
lsX:function lsX(d,e){this.a=d
this.b=e},
lu0:function lu0(d){this.a=d},
ly6:function ly6(d){this.a=d},
lxN:function lxN(d){this.a=d},
lxP:function lxP(d){this.a=d},
lrr:function lrr(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lra:function lra(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lqX:function lqX(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lqM:function lqM(d,e){this.a=d
this.b=e},
lqW:function lqW(d,e,f){this.a=d
this.b=e
this.c=f},
lqN:function lqN(d,e){this.a=d
this.b=e},
lvv:function lvv(d){this.a=d},
lvw:function lvw(d,e){this.a=d
this.b=e},
lvy:function lvy(d){this.a=d},
lv4:function lv4(d,e){this.a=d
this.b=e},
lvz:function lvz(d){this.a=d},
lvA:function lvA(d){this.a=d},
lv3:function lv3(d,e){this.a=d
this.b=e},
lvB:function lvB(){},
lvC:function lvC(d){this.a=d},
lv2:function lv2(d,e){this.a=d
this.b=e},
lvD:function lvD(d){this.a=d},
lvE:function lvE(d){this.a=d},
lv1:function lv1(d,e){this.a=d
this.b=e},
lvF:function lvF(d){this.a=d},
lvG:function lvG(d){this.a=d},
lv0:function lv0(d,e){this.a=d
this.b=e},
lxp:function lxp(d){this.a=d},
lvH:function lvH(d,e){this.a=d
this.b=e},
lvJ:function lvJ(d,e){this.a=d
this.b=e},
lvK:function lvK(d){this.a=d},
lvL:function lvL(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aVv:function aVv(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c9s:function c9s(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jGS:function jGS(d){this.a=d},
jGJ:function jGJ(d,e){this.a=d
this.b=e},
aUc:function aUc(d,e){this.c=d
this.a=e},
c0H:function c0H(){this.d=$
this.c=this.a=null},
iNN:function iNN(d){this.a=d},
iNt:function iNt(d){this.a=d},
iN_:function iN_(d,e){this.a=d
this.b=e},
iNv:function iNv(d){this.a=d},
iMZ:function iMZ(d,e){this.a=d
this.b=e},
iNw:function iNw(d){this.a=d},
iMX:function iMX(d,e){this.a=d
this.b=e},
m5a:function m5a(d){this.a=d},
lON:function lON(d){this.a=d},
lNO:function lNO(d){this.a=d},
lNe:function lNe(d){this.a=d},
lNf:function lNf(d,e){this.a=d
this.b=e},
lNg:function lNg(d,e){this.a=d
this.b=e},
lLO:function lLO(){},
lLP:function lLP(d){this.a=d},
lNh:function lNh(d){this.a=d},
lNi:function lNi(d,e){this.a=d
this.b=e},
lNj:function lNj(d){this.a=d},
lLN:function lLN(d){this.a=d},
lNk:function lNk(d){this.a=d},
lNl:function lNl(d,e){this.a=d
this.b=e},
lLM:function lLM(d,e){this.a=d
this.b=e},
lNm:function lNm(d,e){this.a=d
this.b=e},
lNo:function lNo(d,e,f){this.a=d
this.b=e
this.c=f},
lLK:function lLK(d){this.a=d},
lLL:function lLL(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lO7:function lO7(){},
lFR:function lFR(){},
lHY:function lHY(d){this.a=d},
lI9:function lI9(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lIL:function lIL(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lIz:function lIz(d){this.a=d},
lIA:function lIA(d,e){this.a=d
this.b=e},
lHj:function lHj(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lHZ:function lHZ(d){this.a=d},
lI_:function lI_(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lKC:function lKC(d,e,f){this.a=d
this.b=e
this.c=f},
lKs:function lKs(d){this.a=d},
lKk:function lKk(d){this.a=d},
lGe:function lGe(d,e){this.a=d
this.b=e},
Hv:function Hv(d,e){this.c=d
this.a=e},
bmv:function bmv(d,e){this.c=d
this.a=e},
jNH:function jNH(d){this.a=d},
dHt:function dHt(d){this.a=d},
bXv:function bXv(d,e){this.c=d
this.a=e},
ci3:function ci3(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
VV:function VV(d,e,f){this.c=d
this.e=e
this.a=f},
epg:function epg(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lVN:function lVN(){},
drP:function drP(d,e,f){this.c=d
this.d=e
this.a=f},
ixW:function ixW(d,e){this.a=d
this.b=e},
brF:function brF(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m0z:function m0z(){},
m0h:function m0h(d){this.a=d},
m_X:function m_X(d){this.a=d},
m_Y:function m_Y(d){this.a=d},
m_Z:function m_Z(d){this.a=d},
m1f:function m1f(d,e){this.a=d
this.b=e},
lZT:function lZT(d){this.a=d},
lZB:function lZB(d){this.a=d},
lZD:function lZD(d){this.a=d},
lZC:function lZC(d){this.a=d},
eeh:function eeh(d){this.a=d},
aTn:function aTn(d,e){this.d=d
this.a=e},
dwR:function dwR(d,e){this.c=d
this.a=e},
bRo:function bRo(d,e){this.c=d
this.a=e},
edZ:function edZ(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kOn:function kOn(d){this.a=d},
kOo:function kOo(d){this.a=d},
kOp:function kOp(d){this.a=d},
kOl:function kOl(d){this.a=d},
kOm:function kOm(d){this.a=d},
kOk:function kOk(d,e){this.a=d
this.b=e},
kOj:function kOj(d){this.a=d},
kOi:function kOi(d){this.a=d},
mdn:function mdn(d){this.a=d},
cmE:function cmE(d,e){this.c=d
this.a=e},
ntf(d){return new E.bvT(d,null)},
n8L(d,e,f,g,h,i){return new E.R6(i,f,g,d,h,!0,e,null,null,null)},
afT(d,e,f,g,h){return new E.R5(d,h,e,g,f,null)}},F,E,K,Ar,Y,A2,Z,As,At,Au,Av,Aw,Ax,Ay,Az
J=c[1]
B=c[0]
C=c[2]
V=c[372]
G=c[362]
A3=c[457]
T=c[361]
A4=c[355]
D=c[246]
O=c[241]
A5=c[185]
L=c[991]
A6=c[326]
P=c[192]
W=c[280]
A7=c[222]
I=c[988]
A8=c[563]
A9=c[353]
Q=c[221]
Aa=c[994]
Ab=c[285]
A_=c[178]
X=c[211]
Ac=c[1023]
Ad=c[356]
Ae=c[1021]
A0=c[1022]
R=c[348]
Af=c[999]
Ag=c[171]
U=c[330]
S=c[373]
Ah=c[997]
Ai=c[1044]
Aj=c[255]
Ak=c[625]
A1=c[315]
Al=c[210]
N=c[365]
H=c[360]
M=c[382]
Am=c[276]
An=c[237]
Ao=c[229]
Ap=c[202]
Aq=c[320]
A=a.updateHolder(c[33],A)
F=c[1038]
E=c[59]
K=c[548]
Ar=c[1039]
Y=c[1040]
A2=c[1043]
Z=c[1041]
As=c[1042]
At=c[219]
Au=c[163]
Av=c[1045]
Aw=c[1046]
Ax=c[1047]
Ay=c[173]
Az=c[1002]
A.c_X.prototype={
p(){return new A.c0e()}}
A.c0e.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new H.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new H.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
m(){var x=this.gee(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
ciG(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jF(u.d).length===0)return E.a2I(C.aD,F.dCW,v,K.Bb,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.cP(u)
if(x==null)x=$.cO()
u=w.a
return new O.qL(u.c.a.c,u.d,new A.iFf(x),new A.iFg(w),L.lu,v)},
ciH(){return new Al.t8(new A.iFO(this),new A.iFQ(this),null)},
cf(){var x=0,w=B.ar(y.H),v=this
var $async$cf=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cI(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fg(null)
return B.ap(null,w)}})
return B.aq($async$cf,w)},
h(d){return new B.bx(new A.iKO(this),null,this.a.c.a.c,null)}}
A.aVv.prototype={
p(){return new A.c9s(this.$ti.l("c9s<1>"))}}
A.c9s.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nto(t,w.e,new A.jGS(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aUc.prototype={
p(){return new A.c0H()}}
A.c0H.prototype={
gc3(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dp()
v=O.uk(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc3()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bx(new A.iNN(this),null,this.gc3(),null)}}
A.Hv.prototype={
h(d){return B.b8(B.Q(B.bt(this.c,Ar.Ld),null,null),24,null)}}
A.bmv.prototype={
h(d){var x,w,v=E.cP(d)
if(v==null)v=$.cO()
x=C.d.ei(I.bh,new A.jNH(this))
w=x<0?0:x
return B.b8(new B.aA(E.bsr(v.a,w),!0,null,null),12,null)}}
A.dHt.prototype={
h(d){var x=null,w=E.cP(d)
if(w==null)w=$.cO()
return B.b8(new B.ad(new H.bm(w.a.ck,x,x,x,new B.lJ(0,C.p)),C.S,x,x),10,x)}}
A.bXv.prototype={
h(d){var x,w,v=null,u=E.cP(d),t=(u==null?$.cO():u).a
u=this.c
x=u?t.ry:v
w=u?v:Ab.e4(t.ry,-1,C.O,1)
u=u?new E.bvK(!0,t.R8,v,v):v
return B.b8(new B.ad(new B.ai(x,v,w,C.ym,v,v,v,C.V),C.S,u,v),16,v)}}
A.ci3.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.cP(d)
if(q==null)q=$.cO()
x=q.b
w=s.d
v=s.e
u=q.a.cY
t=y.p
return E.afQ(new B.a6(!0,B.h(B.a([H.D(B.a([B.b6(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new H.at(1,C.R,B.d(w,r,r,r,r,r,r,r,r,r,x.a.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.CW.d5(V.a6),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),r),r,s.f,w+", "+v,r)}}
A.VV.prototype={
xg(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=G.a_(x,0,y.h),v=J.P(w.a),w=w.b,u=new G.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.Y())
r.push(t.b.$1(t.a<x.length-1))}return E.eJ5(r,null,s)},
xf(){return this.xg(!0)},
h(d){var x=null
return B.h(B.a([E.Xt(B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),this.xg(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.epg.prototype={
h(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=E.cP(a8)
if(a7==null)a7=$.cO()
x=a7.a
w=$.dp()
v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.q.ct(C.d.aM(u,480,new A.lVN())+479,480)*480
s=this.c
r=a7.b.a
q=x.cY
p=B.d(s.aY(t),a6,a6,a6,a6,a6,a6,a6,a6,a6,r.u(q),a6,a6,a6,a6,a6)
o=y.p
n=B.a([],o)
for(u=G.a_(u,0,y.S),m=J.P(u.a),u=u.b,l=new G.a0(m,u),k=y.O,j=this.e,i=x.cQ,h=s.a===I.ao,g=w.a,f=w.b,w=w.c;l.B();){e=l.c
e=e>=0?new B.v(u+e,m.gF()):B.M(B.Y())
d=e.a
a0=e.b
e=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
e=s.gcs()[B.b5(e)-1]
a1=s.aY(a0)
a2=""+d
a3=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
a3=a3.a===g&&a3.b===f&&a3.c===w
if(j){a4=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
a4=(h?I.ce[B.b5(a4)-1]:s.gcs()[B.b5(a4)-1])[0]}else{a4=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
a4=h?I.ce[B.b5(a4)-1]:s.gcs()[B.b5(a4)-1]}a5=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
a2=B.h(B.a([new H.br(1,C.a9,new A.drP(a0/t,a3,new G.ay("today-day-slot-"+a2,k)),a6),new B.N(a4,a6,r.yt(a5.a===g&&a5.b===f&&a5.c===w?i:q,0),a6,a6,a6,a6,a6,a6,a6,1,a6,a6,a6,a6,a6,new G.ay("today-day-label-"+a2,k))],o),C.h,a6,C.b,C.j,8,C.c)
n.push(new H.br(1,C.a9,new B.dj(new B.fZ(a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,e+", "+a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6,a6,a6,a6),!1,!1,a6,!0,!1,a2,a6),a6))}return E.afQ(B.h(B.a([p,H.R(H.D(n,C.k,Y.AK,C.b,C.j,0,a6,a6),1)],o),C.k,a6,C.b,C.j,4,C.c),L.iO,a6,a6,a6)}}
A.drP.prototype={
h(d){var x=E.cP(d)
return new G.a5(new A.ixW(this,(x==null?$.cO():x).a),null)}}
A.brF.prototype={
gfh(){var x=this.d
return x===$?this.d=A5.zK(new A.m0z()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.S()},
cI(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cI=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghY())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.csp(null,new A.m0h(r),p,y.y),$async$cI)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jy()
v=p
s=[1]
x=4
break
s.push(5)
x=4
break
case 3:s=[2]
case 4:u=2
r.r=!1
x=s.pop()
break
case 5:case 1:return B.ap(v,w)
case 2:return B.ao(t.at(-1),w)}})
return B.aq($async$cI,w)},
bw(d){return this.bmH(d)},
bmH(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bw=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cI(),$async$bw)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fg(null)
x=6
return B.ae($.aE.gpp(),$async$bw)
case 6:case 5:if(u.c!=null)u.a.c.fc(d)
case 1:return B.ap(v,w)}})
return B.aq($async$bw,w)},
du(d){return this.cHq(d)},
cHq(d){var x=0,w=B.ar(y.H),v=this,u,t
var $async$du=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cI(),$async$du)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fg(d)
return B.ap(null,w)}})
return B.aq($async$du,w)},
hl(){var x=this,w=x.a.c,v=!1
if(w.f)if(!x.r)if(w.r===I.d7){w=w.as
w=(w==null?null:w.ghY())===!0&&x.a.c.jy()}else w=v
else w=v
else w=v
if(w){A7.wr()
w=x.gfh()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.n0Q(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
ed(){var x=0,w=B.ar(y.H),v=this,u
var $async$ed=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bw(I.bj),$async$ed)
case 2:if(v.c!=null&&v.a.c.r===I.bj){u=v.a.c
u.fc(I.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ed,w)},
i8(){var x,w,v,u,t,s,r,q=this,p=q.a.c
if(!p.f||q.r||p.CW!=null)return
x=q.c
x.toString
p=new D.e(p.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.K)
for(v=0;v<4;++v){u=I.bJ[v]
t=new D.e(q.a.c.b.b)
w.push(new E.Kk([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],new A.m1f(q,u),null,C.ap))}w.push(new E.Kk(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.nRt(q),null,C.ap))
w.push(new E.Kk(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.gip(),null,C.ap))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.et()
w.push(new E.Kk(t,q.gic(),W.ie(s,new B.cH(C.cT,!P.et(),!1,!1,r,C.aO),!0),C.ap))}E.o5v(x,w,p)},
giB(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.aa,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Xu(E.xs(B.b6(K.Tz,t,t,t,t,t,t,t,t,t,t,t,t,t),x,t,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.et()
v=r+"  "+W.ie(w,new B.cH(C.fa,!P.et(),!1,!1,v,C.aO),!0)
v=E.Xu(E.xs(B.b6(F.cJ0,t,t,t,t,t,t,t,t,t,t,t,t,t),x,t,v,t),v)
r=v}return r},
jR(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.a2I(B.a([E.l9(B.d(R.T(v).ghV(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,F.dDI,!1,t,s.gdV(),!1)],y.p),t,x,K.Pd,w)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(F.bkG)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bx(new A.lZT(this),null,this.a.c,null)}}
A.eeh.prototype={
h(d){var x,w=null,v=E.cP(d)
if(v==null)v=$.cO()
x=v.a
return B.J(w,w,w,H.D(B.a([B.b8(new B.aA(x.x1,!0,B.Q(B.b6(F.cJa,w,w,x.RG,w,w,w,w,w,w,w,20,w,w),w,w),w),32,w),new H.at(1,C.R,B.d("Stint",w,w,w,w,w,w,w,w,w,v.b.at,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,12,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aTn.prototype={
h(d){var x=null
return new B.a6(!0,new E.Xo(this.d,x,36,x,x),x)}}
A.dwR.prototype={
h(d){var x=null,w=E.cP(d)
if(w==null)w=$.cO()
return B.J(x,x,x,new B.n(A8.ei,B.d(this.c,x,x,x,x,x,x,x,x,x,w.b.r.u(w.a.e9),x,x,x,x,x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)}}
A.bRo.prototype={
p(){return new A.edZ(new B.al(null,y.t))}}
A.edZ.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oK()
w=O.uz(x,v.a.c,$.obr())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bx(new A.kOn(this),null,this.gfw().b,null)}}
A.cmE.prototype={
p(){var x=null,w=y.J
return new A.brF(new H.cC(M.bw,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["Ng(A)","~(k0)","A(ha)","R3(c)","~()","eC(c,C)","a5()","~(ew?)","bX<~>()","aZ2()","R5(c)","afS(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","b9(c,cC,~()?)","cp(c,x)","kc<a8?>(c,b?)","ag1(c,~(),A)","aYZ(c)","fg(c)","~(el)","~(ek)","hu(c,C)","a5(c,b?)","hn(c,b?)","aUc(c)","kd<l>(c,C)","~(eT)","l(ef)","~(ef)","l(r,ff)","VV(c,iF<aX>)","Xs<~>(b(c))","a2K(b)","afP(c,b?)","R7(dD)","~(Z<en>)"])
A.iFf.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.a.u(w.a.cY),C.a1,x,x,x,x)},
$S:59}
A.iFg.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?N.cg:N.f0
x=v.cZ(x)
v=t[0]
return E.of4(null,e.c,x,w,t[3],u,v)},
$S:z+11}
A.iFO.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mo(x.d,d)},
$S:1}
A.iFQ.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return H.D(B.a([H.R(E.a2J(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x),1),E.xs(F.dE7,f,x,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+12}
A.iKO.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.iKr(x,v),null,v,null)},
$S:12}
A.iKr.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null,d="Task details",a0="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a1="Estimate (minutes)",a2="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a3="Sch\xe4tzung (Minuten)",a4="Priority",a5="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a6="Priorit\xe4t",a7=this.a,a8=this.b,a9=a7.a.c.a.c.jF(a8.b.a),b0=a7.a.c.a.c,b1=b0.x===I.h8,b2=a8.b,b3=a8.c?a8.jl(new D.e(b0.b.b)):C.dE,b4=new A.iKE()
b0=a7.a
x=b0.c
w=E.aYO(C.aD,a7.giv(),B.d(new D.e(x.a.c.b.b).j(d,a0,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e))
if(b1){x=a7.ciH()
v=x
x=b0
b0=v}else{b0=x.c
b0.toString
x=P.et()
x=W.ie(b0,new B.cH(C.cT,!P.et(),!1,!1,x,C.aO),!0)
b0=a8.ghY()?a7.a.c.gic():e
u=a7.a
x=E.Xu(E.Eb(!1,B.d(new D.e(u.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),F.dDf,!1,e,b0,!1),x)
b0=x
x=u}x=x.c.a.c
u=x.b.b
t=new D.e(u).j(d,a0,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
s=x.x
r=y.B
q=y.p
s=B.a([E.n8O(x.gV7(),t,B.a([new E.uh(I.y_,new D.e(u).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),r),new E.uh(I.h8,new D.e(u).pL(a9.length),r)],y.V),s,y.m)],q)
if(b1)s.push(a7.ciG())
else{x=E.eKV(e,B.d(b2.a,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),K.Pe,e)
u=new D.e(a7.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.a2J(e,!1,a7.gee(),!0,e,b3.v(0,"title"),e,e,e,e,e,e,e,u,e,1,e,!1,new A.iIb(a7,a8),e,e,e,e,e,e)
t=new D.e(a7.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.a2J(e,!1,a7.giP(),!0,e,e,e,e,e,e,e,e,e,t,e,7,3,!1,new A.iIc(a7,a8),e,e,e,e,e,e)
r=$.dp()
p=new D.e(a7.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
o=B.U(2020,1,1,0,0,0,0)
n=B.U(2040,12,31,0,0,0,0)
n=E.ntb(r,b3.v(0,"due"),o,p,n,a8.gqJ(),b2.f)
p=new D.e(a7.a.c.a.c.b.b).j(a1,a2,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a3)
o=b3.v(0,"estimate")
r=C.q.G(b2.r,5,480)
o=b4.$3$error(p,new B.a7(C.F,e,e,new B.u(220,e,E.ntl(480,5,new A.iId(a8,b2),new D.e(a7.a.c.a.c.b.b).j(a1,a2,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a3),5,r),e),e),o)
r=a7.a.c.a.c.b.b
p=new D.e(r).j(a4,a5,"\u512a\u5148\u5ea6",a6)
r=new D.e(r).j(a4,a5,"\u512a\u5148\u5ea6",a6)
m=y.W
l=B.cu([b2.w],m)
k=B.a([],y.u)
for(j=y.C,i=0;i<3;++i){h=L.j5[i]
g=new D.e(a7.a.c.a.c.b.b)
k.push(new E.uh(h,[g.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),g.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),g.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][h.a],j))}r=b4.$2(p,E.n8K(!0,new A.iIe(a8,b2),k,l,r,m))
p=new D.e(a7.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
m=B.a([],q)
for(l=b2.x.a,i=0;i<3;++i){f=I.hR[i]
k=new D.e(a7.a.c.a.c.b.b)
m.push(new E.bvJ(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][f.a],e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),l.k(0,f),new A.iIf(a8,f),e))}p=b4.$2(p,new B.a7(C.F,e,e,A1.hX(m,M.av,C.w,8,8),e))
m=a7.a.c.a.c.b.b
l=b2.z
q=B.a([new B.a7(C.F,e,e,x,e),u,t,new G.a5(new A.iIg(a7,b3,b2,a8),e),n,o,r,p,new B.a7(C.F,e,e,E.eI1(e,B.d(new D.e(m).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),new A.iIh(a8,b2),e,!1,b2.y),e),new B.a7(C.F,e,e,E.ntu(new D.e(m).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),new A.iIi(a8,b2),e,l),e)],q)
if(l){x=b2.Q
q.push(new B.a7(C.F,e,e,E.n8R(new D.e(a7.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),new A.iIj(a8),new R.ew(C.q.ct(x,60),C.q.a5(x,60),0)),e))}C.d.D(s,q)}return H.pM(!1,A.afT(B.h(s,C.k,e,C.b,C.j,24,C.c),b0,672,!0,w),new A.iIm(a7),y.X)},
$S:z+14}
A.iKE.prototype={
$3$error(d,e,f){var x=null
return E.I_(e,x,!0,x,f,x,x,x,x,d,x)},
$2(d,e){return this.$3$error(d,e,null)},
$S:372}
A.iIm.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.iIb.prototype={
$1(d){return this.b.oX(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iIc.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iIg.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gR()
w=(x==null?C.x:x).a_(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new D.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=u.v(0,"project")
s=m.c
r=y.s
q=B.a([],r)
for(p=0;p<3;++p)q.push(I.bh[p].a)
o=m.d
n=y.N
q=E.n8D(x.a.c.a.c.gkX(),t,l,v,new A.iGm(o,s),q,s.d,n)
v=new D.e(x.a.c.a.c.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
u=u.v(0,"assignee")
t=new D.e(x.a.c.a.c.b.b).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
r=B.a([],r)
for(p=0;p<5;++p)r.push(I.bS[p].a)
return H.bd(M.L,B.a([new B.u(k,l,q,l),new B.u(k,l,E.n8D(x.a.c.a.c.gkU(),u,t,v,new A.iGn(o,s),r,s.e,n),l)],y.p),M.av,C.w,M.L,24,16,l)},
$S:z+5}
A.iGm.prototype={
$1(d){var x=this.a
x.b=this.b.oH(d)
x.W()
return null},
$S:1}
A.iGn.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iId.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oD(C.i.a3(d))
x.W()}},
$S:91}
A.iIe.prototype={
$1(d){var x=this.a
x.b=this.b.oG(d.gai(d))
x.W()
return null},
$S:z+34}
A.iIf.prototype={
$1(d){return this.a.na(this.b)},
$S:3}
A.iIh.prototype={
$1(d){var x=this.a
x.b=this.b.n3(d===!0)
x.W()
return null},
$S:23}
A.iIi.prototype={
$1(d){var x=this.a
x.b=this.b.ni(d)
x.W()
return null},
$S:3}
A.iIj.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=x.b.oI(d.a*60+d.b)
x.W()}},
$S:z+7}
A.kgE.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d))},
$S:4}
A.lmG.prototype={
$1(d){var x=this.a.f.gbd()
return x==null?null:x.iS()},
$S:96}
A.lmF.prototype={
$1(d){return A.nlp(new A.lmc(this.a))},
$S:103}
A.lmc.prototype={
$1(d){var x=this.a
return new B.bx(new A.llY(x),null,x.a.c,null)},
$S:139}
A.llY.prototype={
$2(d,e){return new G.a5(new A.llK(this.a),null)},
$S:z+21}
A.llK.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vY(new A.lli(w,x),new A.llj(),new A.llk(w),new A.lll(w,x),462,new A.llm(w),v,null,y.N)},
$S:z+24}
A.llm.prototype={
$1(d){if(d==null)this.a.a.c.fg(null)},
$S:63}
A.lll.prototype={
$1(d){var x=this.a
return x.gfh().rF(A.oB3(x),this.b)},
$S:7}
A.llj.prototype={
$1(d){return E.n8H(d,null,y.H)},
$S:z+30}
A.lli.prototype={
$2(d,e){var x=this.a
return x.gfh().rt(new G.a5(new A.lkt(e,x),null),this.b)},
$S:85}
A.lkt.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c_X(this.b,x,new G.ay(x,y.O))}return x},
$S:10}
A.llk.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.aYO(C.aD,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===L.eq&&t.gjo().length!==0
x=B.b6(F.cJ9,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.afT(A.oHe(Am.oY(E.a2I(C.aD,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),K.Bb,w),!1,!1,!1,t)),v,v,!1,s)},
$S:z+10}
A.lfP.prototype={
$0(){return A.nQZ(this.a)},
$S:0}
A.lhh.prototype={
$1(d){return d.lm()},
$S:z+1}
A.liB.prototype={
$2(d,e){var x=null
return E.nt6(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.liG(e),!0)},
$S:312}
A.liG.prototype={
$1(d){return this.a.$0()},
$S:3}
A.lk_.prototype={
$1(d){var x=this.a.a.c
new A.lip(d).$1(x.c)
x.W()
return null},
$S:1}
A.lip.prototype={
$1(d){return d.c=this.a},
$S:z+1}
A.lk0.prototype={
$0(){return this.a.a.c.p_()},
$S:0}
A.lk1.prototype={
$0(){var x=this.a.a.c
new A.lio().$1(x.c)
x.W()
return null},
$S:0}
A.lio.prototype={
$1(d){return d.a=L.fn},
$S:z+1}
A.lk2.prototype={
$0(){var x=this.a.a.c
new A.lin(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lin.prototype={
$1(d){return d.d=d.d.dX(B.cu([this.a],y.X))},
$S:z+1}
A.lk3.prototype={
$0(){var x=this.a.a.c
new A.lim(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lim.prototype={
$1(d){return d.e=d.e.dX(B.cu([this.a],y.X))},
$S:z+1}
A.lk4.prototype={
$0(){return this.a},
$S:z+9}
A.lk5.prototype={
$2(d,e){var x=this.a,w=x[e]
return new G.cp(A.ozZ(this.b,w,e<x.length-1),new G.ay("task-frame-row-"+w.a,y.O))},
$S:z+13}
A.lak.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mC(v.a):x.du(v)},
$S:0}
A.lal.prototype={
$0(){var x=this.a,w=this.b
return A.bq7(x,w,new A.l9R(x,w,this.c))},
$S:0}
A.l9R.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.lam.prototype={
$0(){return A.nQN(this.a,this.b)},
$S:0}
A.l9g.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.l9h.prototype={
$1(d){return d.y},
$S:z+2}
A.l9i.prototype={
$0(){var x=this.a,w=this.b
return A.bq7(x,w,new A.l8N(x,w,this.c))},
$S:0}
A.l8N.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l9j.prototype={
$0(){return A.ejK(this.a,this.b)},
$S:0}
A.l9k.prototype={
$0(){return A.nQN(this.a,this.b)},
$S:0}
A.laG.prototype={
$3(d,e,f){var x=this.a
return E.Xu(E.xs(F.dD6,e,null,x,null),x)},
$S:z+15}
A.lh2.prototype={
$0(){var x=this.a,w=x.a.c.oL(this.b),v=x.gfh(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.n0Q(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.lgR(x,w))},
$S:0}
A.lgR.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oV(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.lgv.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=I.bh[w]
t.push(new E.Ng(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.Hv(new A.bmv(v.a,u),u),u,u,new A.lgi(d,v),!1,u))}return E.eJ5(t,u,u)},
$S:z+16}
A.lgi.prototype={
$0(){B.aB(this.a,!1).aR(this.b.a)
return null},
$S:0}
A.lgx.prototype={
$0(){return this.a.a.c.oA(this.b,this.c)},
$S:0}
A.lfv.prototype={
$0(){return A.lbn(this.a)},
$S:9}
A.ldY.prototype={
$1(d){return new Aj.fg(new A.ldA(this.a,this.b),null)},
$S:z+17}
A.ldA.prototype={
$2(d,e){return B.h(B.a([new G.a5(new A.ld5(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:125}
A.ld5.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gR()
w=e.b/(x==null?C.x:x).a_(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.G)
for(q=y.j,p=0;p<3;++p){o=L.iX[p]
n=new D.e(x.a.c.b.b)
r.push(new E.zl(o,[n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],q))}q=this.c
s=E.eKq(r,u,new A.lcw(t,q),s,y.b3)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.E)
for(m=y.d,p=0;p<3;++p){o=L.j0[p]
l=new D.e(x.a.c.b.b)
n.push(new E.zl(o,[l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],m))}u=E.eKq(n,u,new A.lcx(t,q),r,y.cL)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(I.bh[p].a)
l=x.a.c
k=y.N
m=E.n8C(j,j,l.gkX(),r,new A.lcy(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(I.bS[p].a)
return H.bd(M.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.n8C(j,j,x.a.c.gkU(),l,new A.lcz(t,q),n,j,t.d,k),j)],y.p),M.av,C.w,M.L,16,24,j)},
$S:z+5}
A.lcw.prototype={
$1(d){return this.b.$1(new A.lbN(this.a,d))},
$S:z+18}
A.lbN.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lcx.prototype={
$1(d){return this.b.$1(new A.lbL(this.a,d))},
$S:z+19}
A.lbL.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lcy.prototype={
$1(d){return this.b.$1(new A.lbK(this.a,d))},
$S:17}
A.lbK.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lcz.prototype={
$1(d){return this.b.$1(new A.lbJ(this.a,d))},
$S:17}
A.lbJ.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.ldW.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.Kj(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.ldC(w,d),!1),E.Eb(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ldD(this.a,w,d),!1)],y.p)},
$S:187}
A.ldC.prototype={
$0(){A.nQZ(this.a)
this.b.$0()},
$S:0}
A.ldD.prototype={
$0(){var x=this.b.a.c
new A.ld6(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.ld6.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+1}
A.m4D.prototype={
$2(d,e){var x=null
return H.a3(new B.t(new B.C(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+20}
A.mcJ.prototype={
$1(d){return this.a.aR(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mcK.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mcd(d,u.e))
if(r==null)r=C.aD
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cw(r)
if(v.gag(r)>1)C.d.D(w,v.qh(r,v.gag(r)-1))
w.push(E.Kj(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,t,new A.mce(d),!1))
if(v.gf8(r))w.push(v.gb6(r))
return E.bvP(w,x,s)},
$S:z+3}
A.mcd.prototype={
$1(d){B.aB(this.a,!1).aR(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mce.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lyA.prototype={
$0(){return new G.a5(new A.lyf(this.a,this.b,this.c),null)},
$S:z+6}
A.lyf.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(H.D(B.a([H.R(i,1),new B.u(280,n,A.nRs(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nRs(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.cP(m)
x=(m==null?$.cO():m).b
m=h.c
m.toString
m=E.cP(m)
if(m==null)m=$.cO()
i=h.a.c
w=i.jc(i.Q)
i=h.a.c
v=i.b.e
u=Ao.vd(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
t=(i==null?C.x:i).a_(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gn7()
q=E.nte(n,s,n,u.b,n,new D.e(i).pu(w,v),160*C.i.G(t,1,1.6),u.a,r)
m=m.a.cY
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.a.u(m),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aY(v),n,n,n,n,n,n,n,n,n,x.ch,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).oZ(w,v),n,n,n,n,n,n,n,n,n,x.r.u(m),n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(H.D(B.a([q,H.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oCy(h,h.a.c.Q))
i=A.nRt(h)
m.push(E.Eb(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),K.aaa,!1,n,i,!1))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.oBF(h,l)
m=l?H.D(B.a([H.R(m,2),H.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.oxX(h)
if(m==null){m=B.a([new X.hI(A.nPq(h),150,8,n),A.nP5(h)],k)
if(o!=null)m.push(o)
m.push(A.nOM(h,220))}else{i=B.aL(A.nPq(h),y.l)
if(o!=null)i.push(o)
m=B.a([new X.hI(i,150,8,n),new X.hI(B.a([A.nP5(h),A.nOM(h,Math.max(220,m*7/12-43))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lsw.prototype={
$0(){return this.a.a.c.jV(-1)},
$S:0}
A.lsy.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.cP(p)
x=(p==null?$.cO():p).b.a
p=this.b
w=B.bf(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gR()
t=Ap.ks(r,w,v,u==null?C.x:u)
q=q.a.c
s=new D.e(q.b.b).p6(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:100}
A.lsz.prototype={
$0(){return this.a.a.c.jV(1)},
$S:0}
A.lrM.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d.oa(0,y.k))
x.W()
return null},
$S:1541}
A.lrL.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:92}
A.ltI.prototype={
$0(){return A.lsL(this.a)},
$S:9}
A.ltn.prototype={
$1(d){return new A.aUc(this.a.a.c,this.b)},
$S:z+23}
A.ltm.prototype={
$1(d){var x=null
return B.a([E.Eb(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),K.aaa,!1,x,new A.lsX(this.a,d),!1)],y.p)},
$S:192}
A.lsX.prototype={
$0(){var x=this.a.gbd()
x=x==null?null:x.a.c.oy(x.gc3())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lu0.prototype={
$0(){return A.lxA(this.a)},
$S:9}
A.ly6.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bvP(B.a([E.Kj(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.lxN(d),!1),E.Eb(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lxP(d),!1)],y.p),x,v)},
$S:z+3}
A.lxN.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.lxP.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.lrr.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t)
return B.J(w,!0,w,E.wt(w,new A.lra(t,x.d,v,x.e,u,x.f,x.r),!1,w,B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,u.$1(t)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:233}
A.lra.prototype={
$0(){return this.blQ()},
blQ(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:p={}
o=v.a
p.a=o
u=v.b
t=u.c
t.toString
s=v.c
r=v.r
x=2
return B.ae(A.mbP(new A.lqW(p,u,r),new A.lqX(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lqX.prototype={
$1(d){var x=this,w=x.f
return new A.aVv(x.b,x.c,x.d,x.e,new A.lqM(x.a,w),null,w.l("aVv<0>"))},
$S(){return this.f.l("aVv<0>(c)")}}
A.lqM.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lqW.prototype={
$1(d){var x=null
return B.a([E.Eb(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lqN(this.a,d),!1)],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lqN.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lvv.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.cZ("maya"),t=B.d(v.a.c.cZ("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.wt(new A.aTn(u,x),x,!1,B.d(new D.e(v.a.c.b.b).j(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x,x)},
$S:z+0}
A.lvw.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=B.b6(F.cJ3,x,x,this.b,x,x,x,x,x,x,x,x,x,x)
s=B.d(new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return B.J(x,!0,x,E.wt(new A.Hv(q,x),A.oBX(t),!1,x,s,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:233}
A.lvy.prototype={
$1(d){var x=this.a
new A.lv4(x,d).$0()
x.W()
return null},
$S:z+25}
A.lv4.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lvz.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vr(d)},
$S:4}
A.lvA.prototype={
$1(d){var x=this.a
new A.lv3(x,d).$0()
x.W()
return null},
$S:8}
A.lv3.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lvB.prototype={
$1(d){return d.c},
$S:z+26}
A.lvC.prototype={
$1(d){var x=this.a
new A.lv2(x,d).$0()
x.W()
return null},
$S:z+27}
A.lv2.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lvD.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:315}
A.lvE.prototype={
$1(d){var x=this.a
new A.lv1(x,d).$0()
x.W()
return null},
$S:3}
A.lv1.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lvF.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:z+28}
A.lvG.prototype={
$1(d){var x=this.a
new A.lv0(x,d).$0()
x.W()
return null},
$S:8}
A.lv0.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.lxp.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,H.D(B.a([A.ntf(B.d(w?"Cmd":"Ctrl",x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),A.ntf(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))],y.p),C.h,x,C.b,C.f,4,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:171}
A.lvH.prototype={
$1(d){var x=null
return E.wt(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"),x)},
$S:z+0}
A.lvJ.prototype={
$1(d){var x=null
return E.wt(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"),x)},
$S:z+0}
A.lvK.prototype={
$1(d){var x=null
return E.wt(F.fqi,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:z+0}
A.lvL.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=H.D(B.a([H.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),H.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.aa,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:50}
A.jGS.prototype={
$1(d){var x=this.a
x.n(new A.jGJ(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jGJ.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iNN.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc3(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qN(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=B.a([E.ntc($.dp(),p.v(0,"start"),m,u,o,l,q.gpE(),n),new B.a7(C.F,u,u,A.oHP(r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iNt(t)),u)],y.p)
x=p.v(0,"end")
if(x!=null)n.push(new A.dwR(x,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.x)
for(l=y.F,w=0;w<3;++w){v=I.bh[w]
m.push(new E.zl(v.a,D.aW(v.b,s),l))}n.push(E.eKq(m,o,new A.iNv(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
n.push(E.a2J(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,u,s,u,5,2,!1,new A.iNw(t),u,u,u,u,u,u))
return B.h(n,C.k,u,C.b,C.f,16,C.c)},
$S:88}
A.iNt.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iN_(x,d).$0()
w.W()
return null},
$S:2}
A.iN_.prototype={
$0(){return this.a.gc3().c=this.b},
$S:0}
A.iNv.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iMZ(x,d).$0()
w.W()
return null},
$S:1}
A.iMZ.prototype={
$0(){return this.a.gc3().d=this.b},
$S:0}
A.iNw.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iMX(x,d).$0()
w.W()
return null},
$S:1}
A.iMX.prototype={
$0(){return this.a.gc3().e=this.b},
$S:0}
A.m5a.prototype={
$1(d){if(d!=null)this.a.$1(d.a*60+d.b)},
$S:z+7}
A.lON.prototype={
$0(){return new G.a5(new A.lNO(this.a),null)},
$S:z+6}
A.lNO.prototype={
$2(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=B.S(a4,C.z)
a3=a3==null?a2:a3.gR()
x=(a3==null?C.x:a3).a_(1)
w=a5.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===I.ao?"\u060c ":" \xb7 "
a3=this.a
t=a3.a.c.gnR()
s=new D.e(a3.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
A.elD(a3,1)
r=y.Y
q=B.a([],r)
if(t.length===0)q.push(new A.lNe(a3))
for(p=t.length,o=0;o<t.length;t.length===p||(0,B.H)(t),++o)q.push(new A.lNf(a3,t[o]))
q.push(new A.lNg(a3,t))
n=new A.VV(s,q,Ah.il)
m=a3.a.c.go2()
s=new D.e(a3.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
A.elD(a3,v?3:2)
q=B.a([],r)
if(m.length===0)q.push(new A.lNh(a3))
for(p=G.a_(m,0,y._),l=J.P(p.a),p=p.b,k=new G.a0(l,p);k.B();){j={}
i=k.c
i=i>=0?new B.v(p+i,l.gF()):B.M(B.Y())
j.a=j.b=null
j.b=i.a
j.a=i.b
q.push(new A.lNi(j,a3))}q.push(new A.lNj(a3))
h=new A.VV(s,q,Z.ny)
g=a3.a.c.gmO()
s=new D.e(a3.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
A.elD(a3,v?4:5)
q=B.a([],r)
if(g.length===0)q.push(new A.lNk(a3))
for(p=g.length,o=0;o<g.length;g.length===p||(0,B.H)(g),++o)q.push(new A.lNl(g[o],a3))
f=new A.VV(s,q,Z.nA)
s=new D.e(a3.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
A.elD(a3,v?2:3)
r=B.a([],r)
for(o=0;o<5;++o)r.push(new A.lNm(I.bS[o],a3))
e=new A.VV(s,r,Z.ma)
s=a3.a.c.jv(I.iS)
d=O.ll(new A.lNo(a3,v,u),a3.a.c.a.e.$0(),s,y.k)
s=new A.lO7()
a0=new G.cp(A.oEf(a3),a3.w)
a1=new G.cp(A.oED(a3),a3.y)
r=a3.a.c.b.b
q=$.dp()
p=new D.e(r).gcs()[B.b5(q)-1]
l=r===I.ao?"\u060c ":" \xb7 "
q=new D.e(r).hK(q)
r=a3.c
r.toString
r=E.cP(r)
if(r==null)r=$.cO()
k=a3.c
k.toString
k=E.cP(k)
if(k==null)k=$.cO()
k=B.d(p+l+q,a2,a2,a2,a2,a2,a2,a2,a2,a2,r.b.a.u(k.a.cY),a2,a2,a2,a2,a2)
r=new D.e(a3.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a3.c
q.toString
q=E.cP(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a2,a2,a2,B.d(r,a2,a2,a2,a2,a2,a2,a2,a2,a2,(q==null?$.cO():q).b.cx,a2,a2,a2,a2,a2),!1,a2,a2,a2,a2,a2,!1,a2,!1,a2,a2,!0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2)],p),C.v,a2,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([U.lT(a2,B.a([new U.fu(a2,a2,B.a([a0,C.an,a1],p))],y.T),Y.nZ,S.dC,S.fE),A.oDE(a3,n,e,t.length!==0),H.D(B.a([H.R(s.$1(B.a([h,f],p)),1),H.R(d,1)],p),C.v,a2,C.b,C.j,24,a2,a2)],p))
else C.d.D(q,B.a([a0,a1,B.iy(n,a3.x,a2,a2),h,e,d,f],p))
return s.$1(q)},
$S:10}
A.lNe.prototype={
$1(d){var x=null
return E.wt(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lNf.prototype={
$1(d){return A.oDS(this.a,this.b,d)},
$S:58}
A.lNg.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:new D.e(v).o1(new B.aV(t,new A.lLO(),B.aN(t).l("aV<1>")).gag(0),t.length)
v=v==null?x:B.d(v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.wt(F.fqh,new A.lLP(w),!1,v,u,x,x)},
$S:z+0}
A.lLO.prototype={
$1(d){return d.y},
$S:z+2}
A.lLP.prototype={
$0(){return this.a.bw(I.d7)},
$S:0}
A.lNh.prototype={
$1(d){var x=null
return E.wt(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lNi.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aW(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.wt(new A.Hv(new A.bmv(w,t),new G.ay("today-blocks-lead-"+r,y.O)),t,!1,B.d(new D.e(v).nQ(q)+A.niV(s)+s.a.c.c7(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t,t)},
$S:58}
A.lNj.prototype={
$1(d){var x=null,w=this.a
return E.wt(F.fq7,new A.lLN(w),!1,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:z+0}
A.lLN.prototype={
$0(){return this.a.bw(I.fb)},
$S:0}
A.lNk.prototype={
$1(d){var x=null
return E.wt(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lNl.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aW(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.wt(new A.Hv(F.dEl,new G.ay("today-later-lead-"+w.a,y.O)),new A.lLM(v,w),!1,B.d(new D.e(u).gcs()[B.b5(w.f)-1]+A.niV(v)+v.a.c.c7(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x,x)},
$S:z+0}
A.lLM.prototype={
$0(){return this.a.du(this.b)},
$S:0}
A.lNm.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aW(u,q)
q=B.d(D.aW(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jk(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aW(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.wt(new A.aTn(x,new G.ay("today-team-lead-"+t,y.O)),v,!1,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v,v)},
$S:z+0}
A.lNo.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this.a,p=new D.e(q.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten")
A.elD(q,this.b?5:4)
x=B.a([],y.Y)
if(J.fh(q.a.c.z.a[0]))x.push(new A.lLK(q))
for(w=G.a_(q.a.c.z.a[0],0,y.n),v=J.P(w.a),w=w.b,u=new G.a0(v,w),t=this.c;u.B();){s={}
r=u.c
r=r>=0?new B.v(w+r,v.gF()):B.M(B.Y())
s.a=s.b=null
s.b=r.a
s.a=r.b
x.push(new A.lLL(s,q,t,e))}return new A.VV(p,x,As.pM)},
$S:z+29}
A.lLK.prototype={
$1(d){var x=null
return E.wt(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lLL.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=K.FS
break
case 1:x=F.aBh
break
case 2:x=K.a9z
break
case 3:x=K.FT
break
default:x=t}x=B.b6(x,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=u.b
v=w.a.c
p=B.d(new D.e(v.b.b).l5(q,v.cZ(p[3])),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=w.a.c.b.b
s=s.a.a
v=D.aW(s[4],w)
s=s[0]
q=u.d.b
q.toString
q=new D.e(w).oW(s,q)
return E.wt(new A.Hv(x,new G.ay("today-feed-lead-"+r,y.O)),t,!1,B.d(v+u.c+B.jG(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t,t)},
$S:z+0}
A.lO7.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lFR.prototype={
$3$level(d,e,f){var x=f?S.fE:S.m7
return U.lT(null,B.a([new U.fu(null,null,B.a([d,C.an,e],y.p))],y.T),Y.nZ,S.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:175}
A.lHY.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.lI9.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.csp(null,new A.lIL(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o3(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lIL.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a,m=B.d(n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),l=p.b,k=B.a([E.Kj(B.d(new D.e(l.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,o,new A.lIz(d),!1)],y.p),j=p.c,i=C.i.G(j,1,1.6)
j=j>1.4?4:6
x=new D.e(l.a.c.b.b).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
w=B.a([],y.K)
for(v=p.d,u=v.length,t=y.s,s=0;s<v.length;v.length===u||(0,B.H)(v),++s){r=v[s]
q=l.a.c
w.push(new E.Kk(D.aW(r.b,q.b.b),new A.lIA(d,r),o,B.a([q.c7(r.d)],t)))}return E.bvP(k,B.J(o,o,o,new B.t(new B.C(0,1/0,0,52*i*j),E.nt9(!0,w,o,x,o),o),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o),m)},
$S:z+3}
A.lIz.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lIA.prototype={
$0(){B.aB(this.a,!1).aR(this.b.a)
return null},
$S:0}
A.lHj.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dX(s.a)
x=new D.e(t).of(s)
u=new D.e(u.a.c.b.b).oO(x)
t=w.e
t=w.d?t.cQ:t.cY
return new B.he(B.J(v,v,v,A9.cK(C.F,B.d(x,L.ji,v,v,v,v,v,v,v,v,w.c.cy.cE(t,V.a6),v,C.U,v,v,v),A3.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lHZ.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lI_.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.Eb(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),F.dDj,!1,A0.hI,s.gou(),!1)
s=u.b.length===0
x=s?t:u.c
w=E.l9(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,F.dCQ,!1,A0.i1,x,!1)
if(u.d)v=A_.tr(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.Eb(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),F.dDH,!1,t,s,!1)}s=e.d<1/0?C.a9:C.R
return B.h(B.a([new H.at(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lKC.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gR()
x=(o==null?C.x:o).a_(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dL(v.gj7().length)
t=new D.e(o.a.c.b.b).aY(this.b)
v=o.a.c.b.b
s=new A.ci3(F.a9E,new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lKs(o),A2.w6)
r=new A.ci3(K.FT,new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lKk(o),A2.w7)
q=new A.epg(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new A6.eb(H.D(B.a([H.R(s,1),H.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(H.R(q,1))
else o.push(new B.u(p,148*C.i.G(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lKs.prototype={
$0(){return this.a.bw(I.d7)},
$S:0}
A.lKk.prototype={
$0(){return this.a.bw(I.fb)},
$S:0}
A.lGe.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.jNH.prototype={
$1(d){return d.a===this.a.c},
$S:94}
A.lVN.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ixW.prototype={
$2(d,e){var x,w,v=null,u=B.a([],y.p),t=this.a,s=t.c
if(s>0){x=e.d
w=this.b
u.push(new B.u(16,C.i.G(x*s,2,x-1),new B.aA(Ag.rL(E.bsr(w,0),B.a([w.x2],y.a),3),!0,v,v),v))}s=this.b
u.push(new B.u(24,1,new B.aA(t.d?s.Q:s.as,!0,v,v),v))
return B.h(u,C.h,v,C.dn,C.j,0,C.c)},
$S:16}
A.m0z.prototype={
$1(d){return new E.a2K(d,null)},
$S:z+31}
A.m0h.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bvP(B.a([E.Kj(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.m_X(d),!1),E.l9(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,!0,x,new A.m_Y(d),!1),E.Eb(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.m_Z(d),!1)],y.p),u,v)},
$S:z+3}
A.m_X.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.m_Y.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.m_Z.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.m1f.prototype={
$0(){return this.a.bw(this.b)},
$S:0}
A.lZT.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="maya",i="Fieldwork Studio",h=this.a,g=h.a.c
if(!g.f){g=g.b.b
x=B.d(new D.e(g).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
return A.afT(E.a2I(B.a([E.Eb(!1,B.d(new D.e(g).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,new A.lZB(h),!1)],y.p),k,k,K.akA,x),k,k,!0,k)}g=B.a([],y.L)
for(x=G.a_(B.a([new B.v(h.w,N.aG),new B.v(h.x,N.bq),new B.v(h.y,N.bq),new B.v(h.z,N.aG)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Y())
t=u.a
s=u.b
u=h.a.c.b.b
g.push(new E.a2L(s.a,new D.e(u).gkh()[t].a,new D.e(u).gkh()[t].b,s.b))}x=h.a.c
w=x.CW
v=B.a([],y.P)
for(r=0;r<4;++r){u=I.bJ[r].a
q=F.dMZ[u]
p=new D.e(h.a.c.b.b)
v.push(new E.HZ(new B.c4(q,k,k,k,k,k,k,k,k,k,k,k,k,k),[p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u]))}u=h.a.c
q=u.r
p=u.as
o=new D.e(u.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
u=u.cZ(j)
n=h.a.c.cZ(j)
m=B.d(h.a.c.cZ(j),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=h.a.c
u=B.J(k,!0,k,E.wt(new A.aTn(n,k),new A.lZC(h),!1,B.d(new D.e(l.b.b).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,k),!1,k,k,k,k,k,!0,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,o+", "+u,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,k)
switch(l.r.a){case 0:o=A.oF5(h)
break
case 1:o=A.oBh(h)
break
case 2:o=A.oCg(h)
break
case 3:o=A.oC2(h)
break
default:o=k}return E.ntA(new E.aZ0(v,q.a,new A.lZD(h),o,k,!1,F.fsP,u,p==null,k),x.gpH(),w,g)},
$S:135}
A.lZB.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fc(I.bj)
return null},
$S:0}
A.lZD.prototype={
$1(d){return this.a.bw(I.bJ[d])},
$S:2}
A.lZC.prototype={
$0(){return this.a.bw(I.o4)},
$S:0}
A.kOn.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.kOo(w),t=new A.kOp(v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return E.nt4(q,new A.kOk(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kOl(u),new A.kOm(u),L.ia,s,"Stint")},
$S:z+32}
A.kOo.prototype={
$1(d){var x=this.a
return new A.cmE(x.gfw(),x.e)},
$S:7}
A.kOp.prototype={
$1(d){var x=this.a,w=E.o61(x.r,x.f,d)
if(x.c)return w.lD(Az.i_)
return w},
$S:z+33}
A.kOl.prototype={
$1(d){return B.a([A.nlp(this.a)],y.f)},
$S:153}
A.kOm.prototype={
$1(d){return A.nlp(this.a)},
$S:103}
A.kOk.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.x}else q=new B.c0(q)
q=r.oJ(!0,q)
r=this.a
x=B.az(y.q,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a2(0,new B.cH(C.cT,!u,!1,!1,u,C.aO),new A.kOi(r))}e.toString
return new O.hn(s,B.hx(Ay.Dq(new Ad.hw(x,e,t),new A.kOj(r)),q),t)},
$S:z+22}
A.kOj.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.i8()},
$S:0}
A.kOi.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.hl()},
$S:0}
A.mdn.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:131};(function installTearOffs(){var x=a._instance_0u
x(A.c0e.prototype,"giv","cf",8)
var w
x(w=A.brF.prototype,"gic","hl",4)
x(w,"gip","ed",8)
x(w,"gkT","i8",4)})();(function inheritance(){var x=a.inheritMany
x(B.k,[A.c_X,A.aVv,A.aUc,A.bRo,A.cmE])
x(B.m,[A.c0e,A.c9s,A.c0H,A.brF,A.edZ])
x(B.dV,[A.iFf,A.iFg,A.iKO,A.iKr,A.iIm,A.iIg,A.llY,A.llK,A.lli,A.lkt,A.liB,A.lk5,A.ldA,A.ld5,A.m4D,A.lyf,A.lsy,A.lvF,A.lvL,A.iNN,A.lNO,A.lNo,A.lHZ,A.lI_,A.lKC,A.lVN,A.ixW,A.lZT,A.kOn,A.kOk])
x(B.d8,[A.iFO,A.iFQ,A.iKE,A.iIb,A.iIc,A.iGm,A.iGn,A.iId,A.iIe,A.iIf,A.iIh,A.iIi,A.iIj,A.kgE,A.lmG,A.lmF,A.lmc,A.llm,A.lll,A.llj,A.llk,A.lhh,A.liG,A.lk_,A.lip,A.lio,A.lin,A.lim,A.l9g,A.l9h,A.laG,A.lgv,A.ldY,A.lcw,A.lcx,A.lcy,A.lcz,A.ldW,A.ld6,A.mcJ,A.mcK,A.mcd,A.lrM,A.lrL,A.ltn,A.ltm,A.ly6,A.lrr,A.lqX,A.lqM,A.lqW,A.lvv,A.lvw,A.lvy,A.lvz,A.lvA,A.lvB,A.lvC,A.lvD,A.lvE,A.lvG,A.lxp,A.lvH,A.lvJ,A.lvK,A.jGS,A.iNt,A.iNv,A.iNw,A.m5a,A.lNe,A.lNf,A.lNg,A.lLO,A.lNh,A.lNi,A.lNj,A.lNk,A.lNl,A.lNm,A.lLK,A.lLL,A.lO7,A.lFR,A.lHY,A.lIL,A.lHj,A.jNH,A.m0z,A.m0h,A.lZD,A.kOo,A.kOp,A.kOl,A.kOm,A.mdn])
x(B.dR,[A.lfP,A.lk0,A.lk1,A.lk2,A.lk3,A.lk4,A.lak,A.lal,A.l9R,A.lam,A.l9i,A.l8N,A.l9j,A.l9k,A.lh2,A.lgR,A.lgi,A.lgx,A.lfv,A.lbN,A.lbL,A.lbK,A.lbJ,A.ldC,A.ldD,A.mce,A.lyA,A.lsw,A.lsz,A.ltI,A.lsX,A.lu0,A.lxN,A.lxP,A.lra,A.lqN,A.lv4,A.lv3,A.lv2,A.lv1,A.lv0,A.jGJ,A.iN_,A.iMZ,A.iMX,A.lON,A.lLP,A.lLN,A.lLM,A.lI9,A.lIz,A.lIA,A.lKs,A.lKk,A.lGe,A.m_X,A.m_Y,A.m_Z,A.m1f,A.lZB,A.lZC,A.kOj,A.kOi])
x(B.i,[A.Hv,A.bmv,A.dHt,A.bXv,A.ci3,A.VV,A.epg,A.drP,A.eeh,A.aTn,A.dwR])})()
B.cz(b.typeUniverse,JSON.parse('{"c_X":{"k":[],"b":[]},"aVv":{"k":[],"b":[]},"aUc":{"k":[],"b":[]},"c0H":{"m":["aUc"]},"VV":{"i":[],"b":[]},"brF":{"m":["cmE"]},"bRo":{"k":[],"b":[]},"cmE":{"k":[],"b":[]},"c0e":{"m":["c_X"]},"c9s":{"m":["aVv<1>"]},"Hv":{"i":[],"b":[]},"bmv":{"i":[],"b":[]},"dHt":{"i":[],"b":[]},"bXv":{"i":[],"b":[]},"ci3":{"i":[],"b":[]},"epg":{"i":[],"b":[]},"drP":{"i":[],"b":[]},"eeh":{"i":[],"b":[]},"aTn":{"i":[],"b":[]},"dwR":{"i":[],"b":[]},"edZ":{"m":["bRo"]}}'))
var y=(function rtii(){var x=B.L
return{Q:x("eT"),C:x("uh<en>"),B:x("uh<uC>"),D:x("uh<xd>"),F:x("zl<l>"),d:x("zl<ek>"),j:x("zl<el>"),k:x("aX"),I:x("e3"),K:x("o<Kk>"),P:x("o<HZ>"),Z:x("o<zk>"),u:x("o<uh<en>>"),V:x("o<uh<uC>>"),A:x("o<uh<xd>>"),x:x("o<zl<l>>"),E:x("o<zl<ek>>"),G:x("o<zl<el>>"),z:x("o<R6>"),o:x("o<Nh>"),L:x("o<a2L>"),a:x("o<f>"),R:x("o<fM>"),e:x("o<cG>"),c:x("o<dd>"),U:x("o<+(dO<m<k>>,jv)>"),f:x("o<d5<@>>"),s:x("o<l>"),T:x("o<fu>"),p:x("o<b>"),Y:x("o<b(A)>"),r:x("al<fk>"),J:x("al<m<k>>"),g:x("al<c0H>"),t:x("al<brF>"),w:x("eU"),W:x("en"),b:x("+(dO<m<k>>,jv)"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),q:x("h_"),aa:x("ef"),N:x("l"),cL:x("ek"),b3:x("el"),m:x("uC"),aG:x("xd"),v:x("lD<l>"),O:x("ay<l>"),l:x("b"),h:x("b(A)"),y:x("A"),i:x("r"),S:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
F.bkG=new E.afW(null,56,null)
F.cIM=new B.j(57367,"CarbonIcons","carbon_ui",!1)
F.cIS=new B.j(57397,"CarbonIcons","carbon_ui",!1)
F.cIT=new B.j(57400,"CarbonIcons","carbon_ui",!1)
F.cJ0=new B.j(57409,"CarbonIcons","carbon_ui",!1)
F.a9E=new B.j(57414,"CarbonIcons","carbon_ui",!1)
F.cJ3=new B.j(57418,"CarbonIcons","carbon_ui",!1)
F.aBh=new B.j(57430,"CarbonIcons","carbon_ui",!1)
F.aBi=new B.j(57433,"CarbonIcons","carbon_ui",!1)
F.cJ6=new B.j(57434,"CarbonIcons","carbon_ui",!1)
F.cJ9=new B.j(57448,"CarbonIcons","carbon_ui",!1)
F.cJa=new B.j(57450,"CarbonIcons","carbon_ui",!1)
F.cIG=new B.j(57352,"CarbonIcons","carbon_ui",!1)
F.dCQ=new B.c4(F.cIG,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dCW=new B.c4(K.a9z,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dD6=new B.c4(K.a9F,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dDf=new B.c4(K.FS,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cIL=new B.j(57366,"CarbonIcons","carbon_ui",!1)
F.dDj=new B.c4(F.cIL,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.aCK=new B.c4(K.FT,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dDH=new B.c4(F.aBh,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dDI=new B.c4(F.aBi,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cIR=new B.j(57393,"CarbonIcons","carbon_ui",!1)
F.dDU=new B.c4(F.cIR,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cJ7=new B.j(57437,"CarbonIcons","carbon_ui",!1)
F.dE7=new B.c4(F.cJ7,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dEl=new B.c4(K.aBd,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cJ1=new B.j(57411,"CarbonIcons","carbon_ui",!1)
F.cJ8=new B.j(57438,"CarbonIcons","carbon_ui",!1)
F.dMZ=x([F.cJ1,F.a9E,K.FT,F.cJ8],B.L("o<j>"))
F.fq1=new A.dHt(Af.kR)
F.fq7=new A.Hv(F.aCK,null)
F.dDV=new B.c4(F.a9E,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.fqh=new A.Hv(F.dDV,Ai.oT)
F.cIZ=new B.j(57406,"CarbonIcons","carbon_ui",!1)
F.dDp=new B.c4(F.cIZ,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.fqi=new A.Hv(F.dDp,null)
F.fsP=new A.eeh(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"piI","ocZ",()=>{var w,v,u=B.a([],B.L("o<dX>"))
for(w=$.nqY(),v=0;v<6;++v)u.push(w[v].d)
return u})
x($,"pfL","obr",()=>{var w,v,u,t,s=B.a([],B.L("o<oL>"))
for(w=$.ocZ(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["acE2s7mXZ83eUTd0sHq6nEGEe0Q="]=a.current})($__dart_deferred_initializers__);