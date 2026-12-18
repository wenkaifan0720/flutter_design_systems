((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ae,Af,Ag,Ah,Ai,Aj,Z,Ak,Al,V,H,A4,Am,W,An,Ao,Ap,Aq,Ar,A5,As,At,Au,S,Av,Aw,T,Ax,A={
nPj(d){var x,w,v,u,t=null,s=Q.wf(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=new D.e(s).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(s).aY(r)
w=q===0
v=w?t:new D.e(d.a.c.b.b).aY(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=N.dS
break A}u=N.eS
break A}s=A.fvZ(v,w?t:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),t,x,t,u,s)
x=d.a.c.b.b
v=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aY(p)
return B.a([s,A.fvZ(t,t,new D.e(d.a.c.b.b).q0(o),v,t,t,x)],y.o)},
oxP(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pk(x.gpB(),t)
x=A.fvZ(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,u,x)
break A}return x},
nOy(d,e,f){var x=null
return new A.dxx(B.a([E.bFT(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),E.fth(new B.a7(C.aV,x,x,f,x),x)],y.p),x)},
nPe(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wd(d.a.c),t=d.a.c,s=t.b.b
return A.nOy(d,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),new E.bFH(u.c,u.a,u.b,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new D.e(s).glb(),Q.we(t),null))},
nOF(a1,a2){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Estimate and actual time",k="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",j="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",i="Gesch\xe4tzte und tats\xe4chliche Zeit",h=new D.e(a1.a.c.b.b).j(l,k,j,i),g=y.p,f=B.a([],g),e=a1.a.c.glk().length,d=a1.a,a0=a1.c
if(e===0){g=new D.e(d.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
a0.toString
a0=E.d9(a0)
f.push(B.d(g,m,m,m,m,m,m,m,m,m,(a0==null?$.d4():a0).b.w,m,m,m,m,m))}else{e=new D.e(d.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
a0.toString
a0=E.d9(a0)
e=B.d(e,m,m,m,m,m,m,m,m,m,(a0==null?$.d4():a0).b.w,m,m,m,m,m)
d=new D.e(a1.a.c.b.b).j(l,k,j,i)
a0=B.a([],y.q)
for(x=Q.wb(a1.a.c),w=x.length,v=y.f,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=B.a([],v)
for(r=t.b,q=r.length,p=0;p<r.length;r.length===q||(0,B.H)(r),++p){o=r[p]
n=o.b
if(n!=null)s.push(new B.v(o.a/60,n/60))}a0.push(new E.aud(t.a,s))}x=a1.a.c
w=new D.e(x.b.b).gn7()
C.d.D(f,B.a([e,E.nB_(new A.kgv(a1),a2,d,Q.wc(x),a0,w)],g))}return A.nOy(a1,h,B.h(f,C.k,m,C.b,C.j,12,C.c))},
oBo(d){var x=null
return AT.vH(B.J(x,x,x,B.tT(C.m,x,d.f,C.dZ,B.uL(),new A.lms(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lmt(d),y.H)},
oAO(d){return new A.lfL(d)},
nQV(d){var x
d.e.fJ(M.dr)
x=d.a.c
new A.lhd().$1(x.c)
x.W()},
nR4(d){var x,w,v,u,t,s,r,q,p=null,o=d.a.c,n=o.c,m=o.gjo(),l=J.hf(d.a.c.z.a[3])&&n.gng()
o=d.a.c
x=o.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b4I(B.a([E.Zb(E.AI(B.b6(AQ.qc,p,p,p,p,p,p,p,p,p,p,p,p,p),o.gdV(),!1,p,x),x),d.giB()],v),p,w)
t=new A.liz()
w=d.a.c.b.b
x=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(p,p,p,E.nB1(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),p,new A.ljn(d)),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,x,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
w=A.oAx(d)
o=n.giZ()
s=d.a
if(o===0)o=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{o=s.c.b.b
o=new D.e(o).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(o).dL(n.giZ())+")"}w=E.kP(B.d(o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),W.G3,!1,p,w)
o=d.a.c
s=o.e
r=B.b6(s?V.es:Ao.tz,p,p,p,p,p,p,p,p,p,p,p,p,p)
o=o.b.b
o=B.a([x,A8.tr(w,p,p,8,E.kP(B.d(s?new D.e(o).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(o).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),r,!1,p,new A.ljo(d)),8)],v)
if(n.giZ()>0){x=B.a([],v)
w=n.a
if(w!==L.fn)x.push(t.$2(new D.e(d.a.c.b.b).tq(w),new A.ljp(d)))
for(w=n.d,w=w.gaN(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.c7(s),new A.ljr(d,s)))}for(w=n.e,w=w.gaN(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.cZ(s),new A.ljs(d,s)))}o.push(Aa.hX(x,M.av,C.w,8,8))}if(d.a.c.e)o.push(A.ozG(d))
x=d.a
if(l){x=x.c.b.b
w=B.d(new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
s=B.d(new D.e(x).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
r=A.oAO(d)
q=E.a4H(B.a([E.kP(B.d(new D.e(x).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,r)],v),Az.aCP,s,w,p)}else{x=x.c.b.b
w=B.d(new D.e(x).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
q=E.a4H(C.aD,I.dDv,B.d(new D.e(x).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),w,K.tx)}x=d.a.c
if(x.y!==L.eq){o=B.aL(o,y.l)
o.push(d.jR(new A.ljt(q)))
return E.ncI(new A.HF(B.h(o,C.k,p,C.b,C.j,16,C.c),u,p,!0,1136,p),x.gdV())}o=B.aL(o,y.l)
w=m.length
if(w===0)o.push(q)
else o.push(E.bFT(B.d(new D.e(d.a.c.b.b).oo(w),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!0))
return E.ncI(new A.HF(B_.t9(0,p,C.m,p,C.u,p,M.h6,p,p,p,!1,p,C.y,!1,B.a([new Ad.ob(B.h(o,C.k,p,C.b,C.j,16,C.c),p),Ba.Jl(new A.lju(m,d),m.length,p),I.eXU],v)),u,p,!1,1136,p),x.gdV())},
ozG(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nQo(d,S.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.cL5(p,B.d(new D.e(m.b.b).or(S.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,K.a9u),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bd(M.L,B.a([m,E.Sv(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x.goq())],w),M.ax,C.w,M.L,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mz(o)
q.D(0,r.d)
r=new S.lD(q,u).gag(0)===0?p:s.d
v.push(new E.Ir(K.b5N,r,new B.N(s.a,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),s.c,s.x,!1,p))}return B.h(B.a([x,E.nBb(v,new A.l9A(d,n),m)],w),C.k,p,C.b,C.j,8,C.c)},
ozV(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cu([p],o),m=d.a.c
if(m.e)x=S.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.Ht(E.ncA(q,q,C.n,x),q):new A.aTl(o.cZ(e.e),q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c7(e.d)
v=d.a.c.b.b
u=v===G.ao?"\u060c ":" \xb7 "
v=B.d(m+u+new D.e(v).hK(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=d.a.c
u=m.e
t=u?q:Ay.agg
s=E.xF(new B.a6(!0,o,q),new A.la6(d,e),x,v,w,t)
if(u)s=new B.cV(B.J(q,q,x,s,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=m.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
o=B.a([new Ab.ej(m,q,new A.la7(d,n,e),!1,q),new Ab.ej(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.la8(d,n),!0,q)],y.C)
r=E.nB4(d.a.c.e?s:new B.ac(C.aK,q,C.a0,C.m,B.a([s,new B.n(Aj.z_,A.oA3(d,n,p),q)],y.p),q),o)
if(!f)return r
return B.h(B.a([r,I.aB2],y.p),C.k,q,C.b,C.j,0,C.c)},
nQo(d,e){var x,w,v,u,t=null,s=e.gf8(e)&&J.n8(d.a.c.z.a[3],new A.l8V(e)).cK(0,new A.l8W()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}u=B.b6(s?An.L5:V.cW,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new Y.cW(x,t,u,new A.l8X(d,e,s),t,t,t,t,!1,!1),new Y.cW(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,I.dE2,new A.l8Y(d,e),t,t,t,t,!1,!1),new Y.cW(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,Av.TN,new A.l8Z(d,e),t,t,t,t,!0,!1)],y.r)},
oA3(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===G.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.fuu(new A.laN(t+s+f),A.nQo(d,e),u)},
bq3(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bq3=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cI(),$async$bq3)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bq3,w)},
nQJ(d,e){return A.bq3(d,e,new A.lgZ(d,e))},
ejG(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ejG=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mbW(null,new A.lgn(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ejG)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bq3(d,e,new A.lgo(d,e,u)),$async$ejG)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ejG,w)},
lbj(d){return A.oAg(d)},
oAg(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$lbj=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.mbW(new A.ldO(u,d),new A.ldP(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lbj)
case 2:return B.ap(null,w)}})
return B.aq($async$lbj,w)},
oAx(d){return new A.lfr(d)},
oH7(d){return new H.a5(new A.m4w(d),null)},
mbW(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mcx(x,i))
if(v==null)v=C.aD
return E.o5F(new A.mcy(e),g,v,w,i)}return E.exT(new A.mcz(d,h,e,f,i),g,!1,i)},
nTs(d,e,f,g,h){var x,w,v,u=null,t=B.a([],y.p)
for(x=g.length,w=0;w<g.length;g.length===x||(0,B.H)(g),++w){v=g[w]
t.push(new E.b4K(h.k(0,v),new A.m4W(f,h,v),new B.N(d.$1(v),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,u))}return E.nAC(t,u,u,e)},
oCl(d){var x,w,v,u,t,s,r,q=null,p="Zeiterfassung",o=d.a.c,n=o.w
o=new D.e(o.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",p)
x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?q:x.gR()
x=(x==null?C.x:x).a_(1)
w=y.p
v=B.a([],w)
for(u=0;u<2;++u){t=A7.eL[u]
s=new D.e(d.a.c.b.b)
v.push(new B.N([s.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),s.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][t.a],q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q))}r=E.ncK(x>1.4,new A.lyG(d),n.a,o,v)
o=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",p),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
o=E.b4I(B.a([d.giB()],w),q,o)
return new A.HF(d.jR(new A.lyH(r,d,n)),o,q,!0,1136,q)},
nRm(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qj(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Zb(E.AI(B.b6(AU.r9,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lsd(d),!1,v,x),x)
w=F.R(B.J(v,v,v,new B.a6(!0,new H.a5(new A.lse(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.D(B.a([x,w,E.Zb(E.AI(B.b6(AV.r8,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lsf(d),!1,v,u),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
oBJ(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
a5.toString
a5=E.d9(a5)
if(a5==null)a5=$.d4()
x=a6.c
x.toString
x=E.d9(x)
w=(x==null?$.d4():x).a
x=a6.a.c
v=x.Q
u=x.mp(v)
if(u.length===0)return E.a4H(C.aD,At.tA,a4,B.d(new D.e(a6.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4)
x=a6.a.c.pv(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nl(v),q=r.length,a5=a5.b.f,p=w.r,o=y.R,n=w.w,m=0;m<r.length;r.length===q||(0,B.H)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).nk(l)
j=a6.a.c
i=j.b.b
h=i===G.ao?"\u060c ":" \xb7 "
j=new D.e(i).aY(j.hp(v)[B.b5(l)-1])
j=B.a([new B.bQ(h+j,a4,a4,C.a2,a4,a4,a4,a4,a4,a4,new B.aD(!0,n,a4,a4,a4,a4,a4,C.aF,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaN(u),g=new B.mb(h,new A.lry(l));g.B();){f=h.gF().a
e=f[4]
d=a6.a.c.b.b
a0=D.aW(f[3],d)
d=new D.e(d).fN(f[5])
a1=new D.e(a6.a.c.b.b).fN(f[1])
a2=a6.a.c
a3=a2.b.b===G.ao?"\u060c ":" \xb7 "
i.push(new E.Z7(new B.N(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.N(d+"\u2013"+a1+a3+a2.c7(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.Ht(new A.bmt(e,a4),a4),new B.N(new D.e(a6.a.c.b.b).aY(f[1]-f[5]),a4,a5.cE(p,Z.a6),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,a4))}s.push(E.nAJ(B.h(i,C.k,a4,C.b,C.j,0,C.c),new B.N(a4,new B.bQ(k,j,a4,C.a2,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),l))}return E.nAx(s,x,B6.dF,!0,new A.lrz(a6,v),y.k)},
oCv(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Hours logged",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",k="\u8a18\u9332\u3057\u305f\u6642\u9593",j="Erfasste Stunden",i=y.k,h=J.kz(7,i)
for(x=0;x<7;++x)h[x]=B.U(B.an(e),B.aw(e),B.aG(e)+x,0,0,0,0)
w=d.a.c.hp(e)
v=y.s
u=B.a([],v)
for(i=H.a_(h,0,i),t=J.P(i.a),i=i.b,s=new H.a0(t,i);s.B();){r=s.c
r=r>=0?new B.v(i+r,t.gF()):B.M(B.Y())
q=d.a.c.b.b
u.push(new D.e(q).gcs()[B.b5(r.b)-1]+" "+new D.e(q).aY(w[r.a]))}i=d.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
i=(i==null?C.x:i).a_(12)
t=d.a.c.b.b
s=new D.e(t).j(m,l,k,j)
t=C.d.aD(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=h[p]
u=d.a.c.b.b
v.push(u===G.ao?G.ce[B.b5(o)-1]:new D.e(u).gcs()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(m,l,k,j)
r=B.a([],y.c)
for(p=0;p<7;++p)r.push(w[p]/60)
u=B.a([new E.a4C(u,r)],y.P)
r=new D.e(d.a.c.b.b).j(m,l,k,j)
return B.J(n,n,n,new B.a6(!0,E.nAz(180*C.i.G(i/12,1,1.6),v,r,u),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,t)},
lsQ(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lsQ=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.E)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mbW(new A.ltb(u,d),new A.ltc(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lsQ)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n2H(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$lsQ,w)},
ltB(d){return new A.ltN(d)},
oBT(d){return new A.ltX(d)},
lxw(d){var x=0,w=B.ar(y.H),v
var $async$lxw=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.exT(new A.ly2(d),v,!0,y.y),$async$lxw)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fc(G.bj)}return B.ap(null,w)}})
return B.aq($async$lxw,w)},
niI(d,e,f,g,h,i,j){var x=null,w=f.$1(i),v=B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=f.$1(i),t=d.c
t.toString
t=E.d9(t)
return B.J(x,!0,x,E.xF(x,new A.lrp(i,d,e,h,f,g,j),!1,x,v,B.d(u,x,x,x,x,x,x,x,x,x,(t==null?$.d4():t).b.w,x,x,x,x,x)),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,w)},
oC7(a0){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Fieldwork Studio",k="Sign out",j="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",i="Abmelden",h="Weekly target",g="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",f="Wochenziel",e=a0.a.c.b,d=a0.c
d.toString
d=E.d9(d)
x=(d==null?$.d4():d).a.at
d=a0.a.c
w=new D.e(d.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
d=d.cZ("maya")
v=B.d(a0.a.c.cZ("maya"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
u=a0.a.c.b.b
v=E.xF(new A.aTl(d,m),m,!1,B.d(new D.e(u).j(l,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",l),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v,m)
d=new D.e(u).j(k,j,"\u30ed\u30b0\u30a2\u30a6\u30c8",i)
t=B.b6(AX.ra,m,m,x,m,m,m,m,m,m,m,m,m,m)
u=B.d(new D.e(u).j(k,j,"\u30ed\u30b0\u30a2\u30a6\u30c8",i),m,m,m,m,m,m,m,m,m,B.dk(m,m,x,m,m,m,m,m,m,m,m,m,m,m,m,m,m,!0,m,m,m,m,m,m,m,m),m,m,m,m,m)
s=y.p
r=E.b4O(B.a([v,B.J(m,!0,m,E.xF(new A.Ht(t,m),A.oBT(a0),!1,m,u,m),!1,m,m,m,m,m,!0,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)],s),B.d(w,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
w=a0.a.c.b.b
d=new D.e(w).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
w=A.niI(a0,new D.e(w).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(w).gCU(),new A.lwG(e),L.ix,e.a,y.h)
u=new D.e(a0.a.c.b.b).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=e.d
v=t==null?0:t
q=E.b4O(B.a([w,A.niI(a0,u,new A.lwH(a0),new A.lwI(e),Bb.xq,v,y.cb),A.niI(a0,new D.e(a0.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lwJ(),new A.lwL(e),G.i9,e.b,y.G)],s),B.d(d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
d=a0.a.c.b.b
v=B.d(new D.e(d).j(h,g,"\u9031\u306e\u76ee\u6a19\u6642\u9593",f),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
u=e.e
p=E.b4O(B.a([new A.aVc(B.Q(E.nAI(new A.lwM(a0),60,5,new A.lwN(e),new D.e(d).j(h,g,"\u9031\u306e\u76ee\u6a19\u6642\u9593",f),1,u/60),m,m),m)],s),v)
v=new A.lxn(a0,P.et())
u=a0.a.c.b.b
d=new D.e(u).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
o=E.b4O(B.a([E.xF(m,m,!1,m,B.d(new D.e(u).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v.$1(C.fa)),E.xF(m,m,!1,m,B.d(new D.e(a0.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v.$1(C.cT))],s),B.d(d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
d=a0.a.c.b.b
v=new D.e(d).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
n=E.b4O(B.a([E.xF(I.fq5,m,!1,m,B.d(new D.e(d).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),m,m,8,m,m,m,m,m,m,m,m,m,m,m,m),m)],s),B.d(v,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
v=B.d(new D.e(a0.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
return new A.HF(new H.a5(new A.lwO(r,p,n,q,o,a0),m),E.b4I(B.a([a0.giB()],s),m,v),m,!0,1136,m)},
niT(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.x:x).a_(1)>=1.5)x="\n"
else x=d.a.c.b.b===G.ao?"\u060c ":" \xb7 "
return x},
oEY(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b4I(B.a([E.Zb(E.AI(B.b6(AM.ow,x,x,x,x,x,x,x,x,x,x,x,x,x),d.gip(),!1,x,w),w),new H.cp(d.giB(),d.z)],y.p),x,v)
return new A.HF(d.jR(new A.lOF(d)),v,x,!0,1136,x)},
oDB(d,e,f,g){var x=null,w=new A.lFO()
return B.h(B.a([w.$2(E.bFT(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),E.bFT(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1)),w.$3$level(B.iy(e.xf(),d.x,x,x),f.xf(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oEl(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj7()
v=B.aN(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lHJ(j),v),v.l("b7.E"))
w=d.c
w.toString
w=E.d9(w)
t=(w==null?$.d4():w).a
w=d.c
w.toString
w=E.d9(w)
s=(w==null?$.d4():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gR()
q=(w==null?C.x:w).a_(1)
w=new A.lHf(d,j,s,x,t)
v=d.c
v.toString
v=B.S(v,C.z)
v=v==null?l:v.gR()
if(v==null)v=C.x
p=s.x
o=p.r
o.toString
o=v.a_(o)
v=C.i.G(q,1,1.35)
n=d.a
n=x?new D.e(n.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(n.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
m=y.p
p=F.D(B.a([new A.dIm(o*0.3,new A.c5A(x,10*v,AH.nz),l),new F.at(1,C.R,B.d(n,AI.m9,l,l,l,l,l,l,l,l,p.u(x?t.r:t.w),l,l,l,l,l),l)],m),C.ds,l,C.b,C.j,8,C.aN,l)
v=d.a
if(x){v=v.c.b.b
v=D.aW(i.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
o=x?t.r:t.w
o=B.a([p,B.d(v,L.jh,l,l,l,l,l,l,l,l,s.e.u(o),l,l,l,l,l)],m)
if(x)o.push(B.d(d.a.c.c7(i.d)+A.niT(d)+new D.e(d.a.c.b.b).os(j.a),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))
else{if(r!=null){v=r.a
v=v[1]===G.ld&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
o.push(B.d(new D.e(v.b.b).l5(r,v.cZ(r.a[3])),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))}else if(u.length===0)o.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))}v=B.h(o,C.k,l,C.b,C.j,4,C.c)
p=d.a
if(k)k=w.$1(p.c.a.e.$0())
else{k=p.c.jv(C.eJ)
k=O.ll(new A.lHK(w),d.a.c.a.e.$0(),k,y.k)}return new H.a5(new A.lHL(d,u,new A.lIe(x,d,q,u),x,E.fth(B.h(B.a([v,k],m),C.k,l,C.cU,C.j,8,C.c),AF.lc)),L.iN)},
oEH(d){var x=$.dp(),w=B.U(B.an(x),B.aw(x),B.aG(x)+(1-B.b5(x)),0,0,0,0)
return new H.a5(new A.lKy(d,d.a.c.jc(w),d.a.c.hp(w)),null)},
oE_(d,e){var x,w,v,u,t,s,r,q=null,p=d.a.c,o=p.z.a[4]
o=o==null?q:o.b
x=e.a
w=p.c7(e.d)
v=D.aW(e.b,d.a.c.b.b)
p=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.d9(t)
t=B.dk(q,q,(t==null?$.d4():t).a.w,q,C.kj,q,q,q,q,q,q,q,q,q,q,q,q,!0,q,q,q,q,q,q,q,q)}else t=q
t=B.d(v,q,q,q,q,q,q,q,q,q,t,q,q,q,q,q)
s=B.d(w,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
r=E.ncA(q,q,C.n,u)
o=o===x?B.J(q,q,q,I.fq_,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q):q
return new B.cV(B.J(q,q,u,E.xF(new B.a6(!0,new A.Ht(r,new H.ay("today-plan-lead-"+x,p)),q),new A.lG8(d,e),!1,s,t,o),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),new H.ay("plan-"+x,p))},
oL3(d){var x,w=C.A.lu(C.A.ca(d),B.f_("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.mi(new B.nV(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.mi(new B.nV(C.d.gb6(w)).gai(0))},
mZO(d){var x=0,w=B.ar(y.l),v
var $async$mZO=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o3D(),$async$mZO)
case 3:v=new A.bRy(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mZO,w)},
c_S:function c_S(d,e,f){this.c=d
this.d=e
this.a=f},
c0o:function c0o(){var _=this
_.e=_.d=$
_.c=_.a=null},
iF_:function iF_(d){this.a=d},
iF1:function iF1(d){this.a=d},
iFB:function iFB(d){this.a=d},
iFC:function iFC(d){this.a=d},
iKY:function iKY(d,e){this.a=d
this.b=e},
iKk:function iKk(d,e,f){this.a=d
this.b=e
this.c=f},
iGT:function iGT(d){this.a=d},
iGI:function iGI(d){this.a=d},
iGJ:function iGJ(d,e){this.a=d
this.b=e},
iGK:function iGK(d,e){this.a=d
this.b=e},
iGS:function iGS(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iGb:function iGb(d,e){this.a=d
this.b=e},
iGc:function iGc(d,e){this.a=d
this.b=e},
iGM:function iGM(d,e){this.a=d
this.b=e},
iGN:function iGN(d,e){this.a=d
this.b=e},
iGO:function iGO(d,e){this.a=d
this.b=e},
iGP:function iGP(d,e){this.a=d
this.b=e},
iGQ:function iGQ(d,e){this.a=d
this.b=e},
iGR:function iGR(d){this.a=d},
aVc:function aVc(d,e){this.c=d
this.a=e},
dmn:function dmn(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ihY:function ihY(d){this.a=d},
kgv:function kgv(d){this.a=d},
dxx:function dxx(d,e){this.c=d
this.a=e},
V6:function V6(d,e,f){this.dm$=d
this.ad$=e
this.a=f},
ccE:function ccE(d,e,f,g,h){var _=this
_.cq$=d
_.Z$=e
_.bb$=f
_.dy=g
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=h
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
k9X:function k9X(d){this.a=d},
ka1:function ka1(d){this.a=d},
ka_:function ka_(d){this.a=d},
ka0:function ka0(d){this.a=d},
k9Z:function k9Z(d){this.a=d},
k9Y:function k9Y(d){this.a=d},
lmt:function lmt(d){this.a=d},
lms:function lms(d){this.a=d},
lmi:function lmi(d){this.a=d},
lm3:function lm3(d){this.a=d},
llP:function llP(d){this.a=d},
ll0:function ll0(d){this.a=d},
ll_:function ll_(d,e){this.a=d
this.b=e},
lkY:function lkY(){},
lkX:function lkX(d,e){this.a=d
this.b=e},
lkp:function lkp(d,e){this.a=d
this.b=e},
lkZ:function lkZ(d){this.a=d},
lfL:function lfL(d){this.a=d},
lhd:function lhd(){},
liz:function liz(){},
liE:function liE(d){this.a=d},
ljn:function ljn(d){this.a=d},
lhW:function lhW(d){this.a=d},
ljo:function ljo(d){this.a=d},
ljp:function ljp(d){this.a=d},
lhV:function lhV(){},
ljr:function ljr(d,e){this.a=d
this.b=e},
lhU:function lhU(d){this.a=d},
ljs:function ljs(d,e){this.a=d
this.b=e},
lhT:function lhT(d){this.a=d},
ljt:function ljt(d){this.a=d},
lju:function lju(d,e){this.a=d
this.b=e},
l9A:function l9A(d,e){this.a=d
this.b=e},
l9w:function l9w(d){this.a=d},
la6:function la6(d,e){this.a=d
this.b=e},
la7:function la7(d,e,f){this.a=d
this.b=e
this.c=f},
l9N:function l9N(d,e,f){this.a=d
this.b=e
this.c=f},
la8:function la8(d,e){this.a=d
this.b=e},
l8V:function l8V(d){this.a=d},
l8W:function l8W(){},
l8X:function l8X(d,e,f){this.a=d
this.b=e
this.c=f},
l8J:function l8J(d,e,f){this.a=d
this.b=e
this.c=f},
l8Y:function l8Y(d,e){this.a=d
this.b=e},
l8Z:function l8Z(d,e){this.a=d
this.b=e},
laN:function laN(d){this.a=d},
lgZ:function lgZ(d,e){this.a=d
this.b=e},
lgN:function lgN(d,e){this.a=d
this.b=e},
lgn:function lgn(d){this.a=d},
lge:function lge(d,e){this.a=d
this.b=e},
lgo:function lgo(d,e,f){this.a=d
this.b=e
this.c=f},
lfr:function lfr(d){this.a=d},
ldP:function ldP(d,e){this.a=d
this.b=e},
ldn:function ldn(d,e){this.a=d
this.b=e},
lcX:function lcX(d,e,f){this.a=d
this.b=e
this.c=f},
lce:function lce(d,e){this.a=d
this.b=e},
lbv:function lbv(d,e){this.a=d
this.b=e},
lcf:function lcf(d,e){this.a=d
this.b=e},
lbu:function lbu(d,e){this.a=d
this.b=e},
lcg:function lcg(d,e){this.a=d
this.b=e},
lbt:function lbt(d,e){this.a=d
this.b=e},
lci:function lci(d,e){this.a=d
this.b=e},
lbs:function lbs(d,e){this.a=d
this.b=e},
ldO:function ldO(d,e){this.a=d
this.b=e},
ldo:function ldo(d,e){this.a=d
this.b=e},
ldp:function ldp(d,e,f){this.a=d
this.b=e
this.c=f},
lcY:function lcY(d){this.a=d},
m4w:function m4w(d){this.a=d},
mcy:function mcy(d){this.a=d},
mcx:function mcx(d,e){this.a=d
this.b=e},
mcz:function mcz(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mc2:function mc2(d,e){this.a=d
this.b=e},
mc3:function mc3(d){this.a=d},
m4W:function m4W(d,e,f){this.a=d
this.b=e
this.c=f},
lyG:function lyG(d){this.a=d},
lyH:function lyH(d,e,f){this.a=d
this.b=e
this.c=f},
lyn:function lyn(d,e,f){this.a=d
this.b=e
this.c=f},
lsd:function lsd(d){this.a=d},
lse:function lse(d,e){this.a=d
this.b=e},
lsf:function lsf(d){this.a=d},
lrz:function lrz(d,e){this.a=d
this.b=e},
lry:function lry(d){this.a=d},
ltN:function ltN(d){this.a=d},
ltc:function ltc(d,e){this.a=d
this.b=e},
ltb:function ltb(d,e){this.a=d
this.b=e},
lt1:function lt1(d,e){this.a=d
this.b=e},
ltX:function ltX(d){this.a=d},
ly2:function ly2(d){this.a=d},
lxF:function lxF(d){this.a=d},
lxG:function lxG(d){this.a=d},
lrp:function lrp(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lr8:function lr8(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lqS:function lqS(d,e){this.a=d
this.b=e},
lri:function lri(d,e,f){this.a=d
this.b=e
this.c=f},
lqT:function lqT(d,e){this.a=d
this.b=e},
lwG:function lwG(d){this.a=d},
lux:function lux(d,e){this.a=d
this.b=e},
lwH:function lwH(d){this.a=d},
lwI:function lwI(d){this.a=d},
luw:function luw(d,e){this.a=d
this.b=e},
lwJ:function lwJ(){},
lwL:function lwL(d){this.a=d},
luv:function luv(d,e){this.a=d
this.b=e},
lwM:function lwM(d){this.a=d},
lwN:function lwN(d){this.a=d},
luu:function luu(d,e){this.a=d
this.b=e},
lxn:function lxn(d,e){this.a=d
this.b=e},
lwO:function lwO(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aVt:function aVt(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c9q:function c9q(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jGQ:function jGQ(d){this.a=d},
jGH:function jGH(d,e){this.a=d
this.b=e},
aU8:function aU8(d,e){this.c=d
this.a=e},
c0D:function c0D(){this.d=$
this.c=this.a=null},
iNJ:function iNJ(d){this.a=d},
iNg:function iNg(d){this.a=d},
iMM:function iMM(d,e){this.a=d
this.b=e},
iNh:function iNh(d){this.a=d},
iML:function iML(d,e){this.a=d
this.b=e},
iNi:function iNi(d){this.a=d},
iMK:function iMK(d,e){this.a=d
this.b=e},
lOF:function lOF(d){this.a=d},
lNC:function lNC(d){this.a=d},
lMy:function lMy(d){this.a=d},
lMz:function lMz(d,e){this.a=d
this.b=e},
lMA:function lMA(d,e){this.a=d
this.b=e},
lLB:function lLB(){},
lLC:function lLC(d){this.a=d},
lMB:function lMB(d){this.a=d},
lMC:function lMC(d,e){this.a=d
this.b=e},
lMD:function lMD(d){this.a=d},
lLA:function lLA(d){this.a=d},
lME:function lME(d){this.a=d},
lMF:function lMF(d,e){this.a=d
this.b=e},
lLz:function lLz(d,e){this.a=d
this.b=e},
lMH:function lMH(d,e){this.a=d
this.b=e},
lMI:function lMI(d,e){this.a=d
this.b=e},
lLx:function lLx(d){this.a=d},
lLy:function lLy(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lO3:function lO3(){},
lFO:function lFO(){},
lHJ:function lHJ(d){this.a=d},
lIe:function lIe(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lIQ:function lIQ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lID:function lID(d){this.a=d},
lIE:function lIE(d,e){this.a=d
this.b=e},
lHf:function lHf(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lHK:function lHK(d){this.a=d},
lHL:function lHL(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lKy:function lKy(d,e,f){this.a=d
this.b=e
this.c=f},
lKo:function lKo(d){this.a=d},
lKp:function lKp(d){this.a=d},
lG8:function lG8(d,e){this.a=d
this.b=e},
Ht:function Ht(d,e){this.c=d
this.a=e},
bmt:function bmt(d,e){this.c=d
this.a=e},
jNF:function jNF(d){this.a=d},
dIm:function dIm(d,e,f){this.e=d
this.c=e
this.a=f},
dYW:function dYW(d,e,f,g){var _=this
_.A=d
_.A$=e
_.dy=f
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=g
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
c5A:function c5A(d,e,f){this.c=d
this.d=e
this.a=f},
ci1:function ci1(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
VS:function VS(d,e,f){this.c=d
this.d=e
this.a=f},
kua:function kua(d){this.a=d},
ep9:function ep9(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lVx:function lVx(){},
drN:function drN(d,e,f){this.c=d
this.d=e
this.a=f},
ixU:function ixU(d){this.a=d},
bry:function bry(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m0v:function m0v(){},
m0a:function m0a(d){this.a=d},
m_A:function m_A(d){this.a=d},
m_B:function m_B(d){this.a=d},
m_C:function m_C(d){this.a=d},
m18:function m18(d,e){this.a=d
this.b=e},
lZM:function lZM(d){this.a=d},
lZ8:function lZ8(d){this.a=d},
lZa:function lZa(d){this.a=d},
lZ9:function lZ9(d){this.a=d},
HF:function HF(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
e4C:function e4C(d){this.d=d
this.c=this.a=null},
kt2:function kt2(d){this.a=d},
eei:function eei(d){this.a=d},
aTl:function aTl(d,e){this.d=d
this.a=e},
bRy:function bRy(d,e){this.c=d
this.a=e},
ee9:function ee9(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kP2:function kP2(d){this.a=d},
kP1:function kP1(d,e){this.a=d
this.b=e},
kP0:function kP0(d){this.a=d},
kP_:function kP_(d){this.a=d},
cmz:function cmz(d,e){this.c=d
this.a=e},
etg:function etg(){},
eth:function eth(){},
fvZ(d,e,f,g,h,i,j){return new E.Sx(g,j,d,i,!0,e,f,null,null,h,null)},
o4A(d){return B.a([d.e,d.f,d.c],y.d)}},I,E,K,Ay,Az,A6,D,O,AA,L,AB,P,A_,AC,G,AD,Q,A7,AE,A8,A0,AF,AG,AH,AI,A9,AJ,R,AK,X,U,AL,AM,AN,AO,AP,Y,Aa,AQ,AR,N,F,M,AS,AT,AU,AV,AW,AX,AY,AZ,B_,B0,B1,B2,B3,Ab,A1,B4,B5,B6,B7,B8,A2,Ac,A3,B9,Ad,Ba,Bb,Bc
J=c[1]
B=c[0]
C=c[2]
Ae=c[1052]
Af=c[1054]
Ag=c[1055]
Ah=c[1056]
Ai=c[1057]
Aj=c[558]
Z=c[372]
Ak=c[1066]
Al=c[1118]
V=c[615]
H=c[362]
A4=c[1065]
Am=c[1073]
W=c[1070]
An=c[1076]
Ao=c[1071]
Ap=c[1062]
Aq=c[1077]
Ar=c[409]
A5=c[793]
As=c[1068]
At=c[1079]
Au=c[457]
S=c[361]
Av=c[1087]
Aw=c[1027]
T=c[420]
Ax=c[739]
A=a.updateHolder(c[42],A)
I=c[1117]
E=c[69]
K=c[784]
Ay=c[917]
Az=c[1119]
A6=c[355]
D=c[246]
O=c[241]
AA=c[185]
L=c[991]
AB=c[326]
P=c[192]
A_=c[280]
AC=c[222]
G=c[988]
AD=c[353]
Q=c[221]
A7=c[994]
AE=c[993]
A8=c[178]
A0=c[211]
AF=c[1023]
AG=c[356]
AH=c[1020]
AI=c[1021]
A9=c[1022]
AJ=c[750]
R=c[348]
AK=c[999]
X=c[330]
U=c[373]
AL=c[456]
AM=c[1019]
AN=c[997]
AO=c[1044]
AP=c[255]
Y=c[264]
Aa=c[315]
AQ=c[1011]
AR=c[210]
N=c[365]
F=c[360]
M=c[382]
AS=c[276]
AT=c[237]
AU=c[1015]
AV=c[1016]
AW=c[229]
AX=c[1088]
AY=c[202]
AZ=c[1008]
B_=c[320]
B0=c[1032]
B1=c[1024]
B2=c[1025]
B3=c[1037]
Ab=c[273]
A1=c[609]
B4=c[1030]
B5=c[265]
B6=c[638]
B7=c[865]
B8=c[1039]
A2=c[1040]
Ac=c[1043]
A3=c[1041]
B9=c[1042]
Ad=c[219]
Ba=c[163]
Bb=c[1046]
Bc=c[173]
A.c_S.prototype={
p(){return new A.c0o()}}
A.c0o.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
m(){var x=this.gee(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
ciT(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jF(u.d).length===0)return E.a4H(C.aD,Ap.xc,v,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),v)
u=w.c
u.toString
x=E.d9(u)
if(x==null)x=$.d4()
u=w.a
return new O.qL(u.c.a.c,u.d,new A.iF_(x),new A.iF1(w),L.lu,v)},
ciU(){return new AR.t8(new A.iFB(this),new A.iFC(this),null)},
cf(){var x=0,w=B.ar(y.H),v=this
var $async$cf=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cI(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fg(null)
return B.ap(null,w)}})
return B.aq($async$cf,w)},
h(d){return new B.bx(new A.iKY(this,d),null,this.a.c.a.c,null)}}
A.aVc.prototype={
h(d){return new B.n(C.dD,this.c,null)}}
A.dmn.prototype={
h(d){var x,w,v=null,u=E.d9(d)
if(u==null)u=$.d4()
x=this.c
w=this.d
return F.D(B.a([F.R(new B.a6(!0,B.d(x,v,v,v,v,v,v,v,v,v,u.b.f.u(u.a.r),v,v,v,v,v),v),1),E.ncM(!0,v,v,new A.ihY(this),x,new R.ew(C.q.ct(w,60),C.q.a5(w,60),0))],y.p),C.h,v,C.b,C.j,12,v,v)}}
A.dxx.prototype={
aJ(d){var x=new A.ccE(0,null,null,new B.bc(),B.aR())
x.aI()
return x}}
A.V6.prototype={}
A.ccE.prototype={
ex(d){if(!(d.b instanceof A.V6))d.b=new A.V6(null,null,C.J)},
avJ(d){return C.d.aM(this.h3(),0,new A.k9X(d))},
b0(d){return C.d.aM(this.h3(),0,new A.ka1(d))},
aU(d){return C.d.aM(this.h3(),0,new A.ka_(d))},
aP(d){return this.avJ(new A.ka0(d))},
aW(d){return this.avJ(new A.k9Z(d))},
c9(d){var x=d.b
return d.aF(new B.E(x,this.avJ(new A.k9Y(B.dl(null,x)))))},
bA(){var x,w,v,u,t,s,r,q,p=this,o=y.g,n=o.a(B.O.prototype.ga6.call(p)).b,m=p.h3()
for(x=H.a_(m,0,y.x),w=J.P(x.a),x=x.b,v=new H.a0(w,x),u=y.L,t=0;v.B();){s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Y())
r=s.b
r.bl(new B.C(n,n,s.a===m.length-1?Math.max(0,o.a(B.O.prototype.ga6.call(p)).c-t):0,1/0),!0)
q=r.b
q.toString
u.a(q).a=new B.p(0,t)
q=r.fy
t+=(q==null?B.M(B.cD("RenderBox was not laid out: "+B.b0(r).N(0)+"#"+B.df(r))):q).b}p.fy=o.a(B.O.prototype.ga6.call(p)).aF(new B.E(n,t))},
cM(d,e){return this.hH(d,e)},
J(d,e){return this.hB(d,e)}}
A.aVt.prototype={
p(){return new A.c9q(this.$ti.l("c9q<1>"))}}
A.c9q.prototype={
h(d){var x,w,v,u,t,s,r=this,q=r.a.c,p=r.$ti,o=B.a([],p.l("o<Za<1>>"))
for(x=r.a.d,w=x.length,v=p.l("Za<1>"),u=0;u<w;++u){t=x[u]
o.push(new E.Za(t,r.a.e.$1(t),v))}s=r.d
if(s===$)s=r.d=r.a.f
return B.h(B.a([E.nAZ(s,new A.jGQ(r),o,q,p.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aU8.prototype={
p(){return new A.c0D()}}
A.c0D.prototype={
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
h(d){return new B.bx(new A.iNJ(this),null,this.gc3(),null)}}
A.Ht.prototype={
h(d){return B.b8(B.Q(B.bt(this.c,B8.Ld),null,null),24,null)}}
A.bmt.prototype={
h(d){var x,w,v,u,t=null,s=E.d9(d)
if(s==null)s=$.d4()
x=C.q.a5(C.d.ei(G.bh,new A.jNF(this)),3)
w=B.b3(x===0?999:1.5)
v=x===2
u=new B.ad(new B.ai(s.a.e,t,t,w,t,t,t,C.V),C.S,B.b8(t,v?7:8,t),t)
return B.b8(B.Q(v?A6.n3(0.785398,u):u,t,t),14,t)}}
A.dIm.prototype={
aJ(d){var x=new A.dYW(this.e,null,new B.bc(),B.aR())
x.aI()
x.sbq(null)
return x},
b_(d,e){var x=this.e
e.scEw(x)
return x}}
A.dYW.prototype={
scEw(d){if(d===this.A)return
this.A=d
this.af()},
hR(d){return this.gM().b/2+this.A},
fO(d,e){return this.a0(C.aC,d,this.gc1()).b/2+this.A}}
A.c5A.prototype={
h(d){var x,w,v,u,t=null,s=E.d9(d)
if(s==null)s=$.d4()
x=this.c
w=x?K.C7:K.r4
v=x?A1.fN:C.n
u=x?K.tx:t
x=x?K.tx:t
x=E.a4E(w,v,s.a,s.c,t,x).cuP(0,0)
return E.fX(t,!1,B.b8(t,this.d,t),t,w,x,999,!1,v,u)}}
A.ci1.prototype={
h(d){var x=null
return A.fvZ(x,x,x,this.c,this.e,x,this.d)}}
A.VS.prototype={
xg(d){var x=d?this.a:null
return new B.aI(new A.kua(this),x)},
xf(){return this.xg(!0)},
h(d){var x=null
return B.h(B.a([E.bFT(B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),this.xg(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.ep9.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.d9(a9)
if(a8==null)a8=$.d4()
x=a8.a
w=$.dp()
v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.lVx())
s=t<=0?60:C.i.a3(R.Tu(1,!0,t/60,0,0,2).d*60)
r=this.c
q=a8.b.z
p=x.w
o=B.d(r.aY(s),a7,a7,a7,a7,a7,a7,a7,a7,a7,q.cE(p,Z.a6),a7,a7,a7,a7,a7)
n=y.p
m=B.a([],n)
for(u=H.a_(u,0,y.bL),l=J.P(u.a),u=u.b,k=new H.a0(l,u),j=y.O,i=this.e,h=x.r,g=r.a===G.ao,f=w.a,e=w.b,w=w.c;k.B();){d=k.c
d=d>=0?new B.v(u+d,l.gF()):B.M(B.Y())
a0=d.a
a1=d.b
d=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
d=r.gcs()[B.b5(d)-1]
a2=r.aY(a1)
a3=""+a0
a4=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a5=(g?G.ce[B.b5(a5)-1]:r.gcs()[B.b5(a5)-1])[0]}else{a5=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a5=g?G.ce[B.b5(a5)-1]:r.gcs()[B.b5(a5)-1]}a6=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a3=B.h(B.a([new F.br(1,C.a9,new A.drN(a1/s,a4,new H.ay("today-day-slot-"+a3,j)),a7),new B.N(a5,a7,q.u(a6.a===f&&a6.b===e&&a6.c===w?h:p),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new H.ay("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new F.br(1,C.a9,new B.dj(new B.fZ(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.fth(B.h(B.a([o,F.R(F.D(m,C.k,A2.AK,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),L.iO)}}
A.drN.prototype={
h(d){var x=null
return B.Q(new B.u(14,x,new H.a5(new A.ixU(this),x),x),x,x)}}
A.bry.prototype={
gfh(){var x=this.d
return x===$?this.d=AA.zK(new A.m0v()):x},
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
return B.ae(E.exT(new A.m0a(r),p,!1,y.y),$async$cI)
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
bw(d){return this.bmA(d)},
bmA(d){var x=0,w=B.ar(y.H),v,u=this,t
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
du(d){return this.cHj(d)},
cHj(d){var x=0,w=B.ar(y.H),v=this,u,t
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
hl(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===G.d7){v=v.as
v=(v==null?w:v.ghY())===!0&&x.a.c.jy()}else v=u
else v=u
else v=u
if(v){AC.wr()
v=x.gfh()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.n2H(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
ed(){var x=0,w=B.ar(y.H),v=this,u
var $async$ed=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bw(G.bj),$async$ed)
case 2:if(v.c!=null&&v.a.c.r===G.bj){u=v.a.c
u.fc(G.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ed,w)},
i8(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.CW!=null)return
x=p.c
x.toString
n=n.b.b
w=new D.e(n).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
n=new D.e(n).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=B.a([],y.e)
for(u=0;u<4;++u){t=G.bJ[u]
s=new D.e(p.a.c.b.b)
r=t.a
v.push(new E.Oe([s.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),s.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),s.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),s.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][r],new A.m18(p,t),C.ap,o,new B.c4(A4.rq[r],o,o,o,o,o,o,o,o,o,o,o,o,o)))}v.push(new E.Oe(new D.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.ltB(p),C.ap,o,T.el))
v.push(new E.Oe(new D.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p.gip(),C.ap,o,B2.C8))
s=p.a.c
if(s.as!=null){s=new D.e(s.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
r=p.c
r.toString
q=P.et()
v.push(new E.Oe(s,p.gic(),C.ap,A_.ie(r,new B.cH(C.cT,!P.et(),!1,!1,q,C.aO),!0),I.dDD))}E.exS(x,v,n,w)},
giB(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.aa,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Zb(E.AI(B.b6(V.h4,t,t,t,t,t,t,t,t,t,t,t,t,t),x,!1,t,r),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.et()
v=r+"  "+A_.ie(w,new B.cH(C.fa,!P.et(),!1,!1,v,C.aO),!0)
v=E.Zb(E.AI(B.b6(AE.r6,t,t,t,t,t,t,t,t,t,t,t,t,t),x,!1,t,v),v)
r=v}return r},
jR(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.a4H(B.a([E.kP(B.d(R.T(v).ghV(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B1.v9,!1,t,s.gdV())],y.p),I.dDS,x,w,K.r5)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.cDy)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bx(new A.lZM(this),null,this.a.c,null)}}
A.HF.prototype={
p(){return new A.e4C(new B.fx(0,!0,null,null,null,B.a([],y.F),$.a4()))}}
A.e4C.prototype={
m(){this.d.m()
this.S()},
h(d){var x,w,v,u,t=this,s=null,r=B.a2(d,C.aa,y.w).w.a.a<600?16:24,q=new A.kt2(t),p=t.a,o=p.f
p=p.c
if(o){o=t.d
x=E.nB0(F.a3(q.$1(p),C.m,o,C.u,s,s,new B.K(r,r,r,96),s,s,s,!1,C.y),o)}else x=new B.n(new B.K(r,r,r,0),q.$1(p),s)
p=t.a.d
o=y.p
w=B.a([],o)
v=t.a.d
if(v!=null)w.push(v)
w.push(F.R(x,1))
u=t.a.e
if(u!=null)w.push(new R.os(s,B.h(B.a([I.aB2,new B.n(new B.K(r,12,r,12),q.$1(u),s)],o),C.k,s,C.b,C.j,0,C.c),s))
return H.er(!0,B.h(w,C.k,s,C.b,C.j,0,C.c),!0,!1,C.H,!0,p==null)}}
A.eei.prototype={
h(d){var x=null,w=E.d9(d)
if(w==null)w=$.d4()
return B.J(x,x,x,F.D(B.a([E.fX(x,!1,B.b8(B.Q(B.b6(AZ.r7,x,x,w.a.r,x,x,x,x,x,x,x,18,x,x),x,x),36,x),x,K.lk,x,999,!1,A1.fN,x),new F.at(1,C.R,B.d("Stint",x,x,x,x,x,x,x,x,x,w.b.d,x,x,x,x,x),x)],y.p),C.h,x,C.b,C.j,12,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,"Stint",x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)}}
A.aTl.prototype={
h(d){return new B.a6(!0,E.ncz(A.oL3(this.d),null,36,null),null)}}
A.bRy.prototype={
p(){return new A.ee9(new B.al(null,y.t))}}
A.ee9.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oK()
w=O.uz(x,v.a.c,$.obi())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bx(new A.kP2(this),null,this.gfw().b,null)}}
A.cmz.prototype={
p(){var x=null,w=y.D
return new A.bry(new F.cC(M.bw,$.a4()),new B.al(x,y.j),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.etg.prototype={
aS(d){var x,w,v
this.dI(d)
x=this.Z$
for(w=y.L;x!=null;){x.aS(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aw(){var x,w,v
this.dJ()
x=this.Z$
for(w=y.L;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.eth.prototype={}
var z=a.updateTypes(["~(k0)","Z7()","Z5(c)","r(r)","A(ha)","eC(c,C)","a5()","~(ew?)","~()","bX<~>()","kd<l>(c,C)","Z9<~>(b(c))","HF(c)","a5(c,b?)","b4Y()","cp(c,x)","a4F(c,W<x>)","Z6(c,cm)","zG<~>(fD)","au9(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","fg(c)","~(el)","~(ek)","hu(c,C)","hu(c)","hn(c,b?)","~(en)","aU8(c)","~(eT)","l(ef)","~(ef)","l(r,ff)","b9(c,cC,~()?)","VS(c,iF<aX>)","r1(c)","r1(c,C)","kc<a8?>(c,b?)","a4I(b)","au8(c,b?)","b50(c,cm)"])
A.iF_.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.z.u(w.a.w),C.a1,x,x,x,x)},
$S:59}
A.iF1.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?N.cg:N.f0
x=v.cZ(x)
v=t[0]
return E.olG(null,e.c,x,w,t[3],u,v)},
$S:z+19}
A.iFB.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mo(x.d,d)},
$S:1}
A.iFC.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a,s=t.a.c.a.c.b.b
return F.D(B.a([F.R(E.Oj(C.ap,!1,e,!0,x,x,x,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,x,x,!1,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x),1),E.AI(Aw.qd,f,!1,x,new D.e(t.a.c.a.c.b.b).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+32}
A.iKY.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.iKk(x,v,this.b),null,v,null)},
$S:12}
A.iKk.prototype={
$2(b1,b2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Task details",g="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",f="Estimate (minutes)",e="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",d="Sch\xe4tzung (Minuten)",a0="Priority",a1="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a2="Priorit\xe4t",a3=this.a,a4=this.b,a5=a3.a.c.a.c.jF(a4.b.a),a6=a3.a.c.a.c.x===G.h8,a7=B.a2(b1,C.aa,y.w).w,a8=a4.b,a9=a4.c?a4.jl(new D.e(a3.a.c.a.c.b.b)):C.dE,b0=B.d(new D.e(a3.a.c.a.c.b.b).j(h,g,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
b0=E.b4I(C.aD,E.AI(Aq.G1,a3.giv(),!1,i,R.T(b1).gdw()),b0)
if(a6)a7=a3.ciU()
else{a7=a7.a.a<600?1/0:i
x=a3.a.c.c
x.toString
w=P.et()
w=A_.ie(x,new B.cH(C.cT,!P.et(),!1,!1,w,C.aO),!0)
x=a4.ghY()?a3.a.c.gic():i
w=new B.a7(C.aK,i,i,new B.u(a7,i,E.Zb(E.BS(!1,B.d(new D.e(a3.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),As.pl,!1,i,x),w),i),i)
a7=w}x=new D.e(a3.a.c.a.c.b.b).j(h,g,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
w=B.S(this.c,C.z)
w=w==null?i:w.gR()
w=(w==null?C.x:w).a_(1)
v=a3.a.c.a.c
u=v.x
v=v.b.b
t=y.p
v=B.a([E.ncK(w>1.4,new A.iGI(a3),u.a,x,B.a([B.d(new D.e(v).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),B.d(new D.e(v).pL(a5.length),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)],t))],t)
if(a6)v.push(a3.ciT())
else{x=E.cL5(i,B.d(a8.a,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i)
w=new D.e(a3.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
w=E.Oj(C.ap,!1,a3.gee(),!0,a9.v(0,"title"),i,i,i,i,i,w,i,1,i,!1,new A.iGJ(a3,a4),i,i,i,!1,i,i,i,i,i)
u=new D.e(a3.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
u=E.Oj(C.ap,!1,a3.giP(),!0,i,i,i,i,i,i,u,i,7,3,!1,new A.iGK(a3,a4),i,i,i,!1,i,i,i,i,i)
s=new D.e(a3.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.U(2020,1,1,0,0,0,0)
q=B.U(2040,12,31,0,0,0,0)
q=E.nAG(a9.v(0,"due"),r,s,q,a4.gqJ(),a8.f)
s=new D.e(a3.a.c.a.c.b.b).j(f,e,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",d)
r=a9.v(0,"estimate")
p=C.q.G(a8.r,5,480)
o=a3.a.c.a.c.b.b
p=E.nAU(r,s,480,5,new A.iGM(a4,a8),new D.e(o).j(f,e,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",d),5,p)
s=new D.e(o).j(a0,a1,"\u512a\u5148\u5ea6",a2)
o=new D.e(o).j(a0,a1,"\u512a\u5148\u5ea6",a2)
r=B.a([],y.i)
for(n=y.W,m=0;m<3;++m){l=L.j5[m]
k=new D.e(a3.a.c.a.c.b.b)
r.push(new E.It(l,[k.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),k.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),k.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][l.a],i,n))}s=E.Ez(E.nB2(new A.iGN(a4,a8),r,o,a8.w,y.J),i,!0,i,i,i,s,!1,!1)
r=new D.e(a3.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
o=B.a([],t)
for(n=a8.x.a,m=0;m<3;++m){j=G.hR[m]
k=new D.e(a3.a.c.a.c.b.b)
o.push(new E.bFx(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][j.a],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,n.k(0,j),new A.iGO(a4,j),i,i))}r=E.Ez(new B.a7(C.F,i,i,Aa.hX(o,M.av,C.w,8,8),i),i,!0,i,i,i,r,!1,!1)
o=a3.a.c.a.c.b.b
n=a8.z
o=B.a([new A.aVc(E.nAB(!1,B.d(new D.e(o).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new A.iGP(a4,a8),a8.y),i),new A.aVc(E.nB5(B.d(new D.e(o).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new A.iGQ(a4,a8),n),i)],t)
if(n)o.push(new A.aVc(new A.dmn(new D.e(a3.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a8.Q,new A.iGR(a4),i),i))
C.d.D(v,B.a([new B.a7(C.F,i,i,x,i),w,u,new H.a5(new A.iGS(a3,a8,a9,a4),i),q,new B.a7(C.F,i,i,new B.u(220,i,p,i),i),s,r,E.b4O(o,i)],t))}return F.pM(!1,new A.HF(B.h(v,C.k,i,C.b,C.j,24,C.c),b0,a7,!0,720,i),new A.iGT(a3),y.X)},
$S:z+36}
A.iGT.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.iGI.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B4.lo[d]
x.W()
return null},
$S:2}
A.iGJ.prototype={
$1(d){return this.b.oX(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGK.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGS.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gR()
w=(x==null?C.x:x).a_(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new D.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=m.c
s=t.v(0,"project")
r=y.s
q=B.a([],r)
for(p=0;p<3;++p)q.push(G.bh[p].a)
o=m.d
n=y.N
q=E.ncC(x.a.c.a.c.gkX(),s,l,v,new A.iGb(o,u),q,u.d,n)
v=x.a.c.a.c.b.b
s=new D.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new D.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=t.v(0,"assignee")
r=B.a([],r)
for(p=0;p<5;++p)r.push(G.bS[p].a)
return F.bd(M.L,B.a([new B.u(k,l,q,l),new B.u(k,l,E.ncC(x.a.c.a.c.gkU(),t,v,s,new A.iGc(o,u),r,u.e,n),l)],y.p),M.av,C.w,M.L,24,16,l)},
$S:z+5}
A.iGb.prototype={
$1(d){var x=this.a
x.b=this.b.oH(d)
x.W()
return null},
$S:1}
A.iGc.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iGM.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oD(C.i.a3(d))
x.W()}},
$S:91}
A.iGN.prototype={
$1(d){var x=this.a
x.b=this.b.oG(d)
x.W()
return null},
$S:z+26}
A.iGO.prototype={
$1(d){return this.a.na(this.b)},
$S:3}
A.iGP.prototype={
$1(d){var x=this.a
x.b=this.b.n3(d===!0)
x.W()
return null},
$S:23}
A.iGQ.prototype={
$1(d){var x=this.a
x.b=this.b.ni(d)
x.W()
return null},
$S:3}
A.iGR.prototype={
$1(d){var x=this.a
x.b=x.b.oI(d)
x.W()
return null},
$S:2}
A.ihY.prototype={
$1(d){if(d!=null)this.a.e.$1(d.a*60+d.b)},
$S:z+7}
A.kgv.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:4}
A.k9X.prototype={
$2(d,e){return d+this.a.$1(e)},
$S:28}
A.ka1.prototype={
$2(d,e){return Math.max(d,e.a0(C.aU,this.a,e.gb2()))},
$S:28}
A.ka_.prototype={
$2(d,e){return Math.max(d,e.a0(C.at,this.a,e.gaB()))},
$S:28}
A.ka0.prototype={
$1(d){return d.a0(C.bd,this.a,d.gbf())},
$S:30}
A.k9Z.prototype={
$1(d){return d.a0(C.ba,this.a,d.gba())},
$S:30}
A.k9Y.prototype={
$1(d){return d.a0(C.aC,this.a,d.gc1()).b},
$S:30}
A.lmt.prototype={
$1(d){var x=this.a.f.gbd()
return x==null?null:x.iS()},
$S:96}
A.lms.prototype={
$1(d){return A6.zH(new A.lmi(this.a),C.ac,null,C.ac,y.H)},
$S:z+18}
A.lmi.prototype={
$3(d,e,f){var x=this.a
return new B.bx(new A.lm3(x),null,x.a.c,null)},
$S:252}
A.lm3.prototype={
$2(d,e){return new H.a5(new A.llP(this.a),null)},
$S:z+13}
A.llP.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vY(new A.lkX(w,x),new A.lkY(),new A.lkZ(w),new A.ll_(w,x),462,new A.ll0(w),v,null,y.N)},
$S:z+10}
A.ll0.prototype={
$1(d){if(d==null)this.a.a.c.fg(null)},
$S:63}
A.ll_.prototype={
$1(d){var x=this.a,w=x.gfh(),v=this.b
return w.rF(v?F.D(B.a([F.R(A.nR4(x),1),I.cDh],y.p),C.k,null,C.b,C.j,0,null,null):A.nR4(x),v)},
$S:7}
A.lkY.prototype={
$1(d){return E.ncE(d,null,y.H)},
$S:z+11}
A.lkX.prototype={
$2(d,e){var x=this.a
return x.gfh().rt(new H.a5(new A.lkp(e,x),null),this.b)},
$S:85}
A.lkp.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c_S(this.b,x,new H.ay(x,y.O))}return x},
$S:10}
A.lkZ.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.b4I(C.aD,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.eq&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return new A.HF(A.oH7(AS.oY(E.a4H(C.aD,Ae.Le,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x,w),!1,!1,!1,u)),t,w,!1,1136,w)},
$S:z+12}
A.lfL.prototype={
$0(){return A.nQV(this.a)},
$S:0}
A.lhd.prototype={
$1(d){return d.lm()},
$S:z+0}
A.liz.prototype={
$2(d,e){var x=null
return E.cL5(Al.aad,B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.liE(e),!0,x)},
$S:312}
A.liE.prototype={
$1(d){return this.a.$0()},
$S:3}
A.ljn.prototype={
$1(d){var x=this.a.a.c
new A.lhW(d).$1(x.c)
x.W()
return null},
$S:1}
A.lhW.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.ljo.prototype={
$0(){return this.a.a.c.p_()},
$S:0}
A.ljp.prototype={
$0(){var x=this.a.a.c
new A.lhV().$1(x.c)
x.W()
return null},
$S:0}
A.lhV.prototype={
$1(d){return d.a=L.fn},
$S:z+0}
A.ljr.prototype={
$0(){var x=this.a.a.c
new A.lhU(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lhU.prototype={
$1(d){return d.d=d.d.dX(B.cu([this.a],y.X))},
$S:z+0}
A.ljs.prototype={
$0(){var x=this.a.a.c
new A.lhT(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lhT.prototype={
$1(d){return d.e=d.e.dX(B.cu([this.a],y.X))},
$S:z+0}
A.ljt.prototype={
$0(){return this.a},
$S:z+14}
A.lju.prototype={
$2(d,e){var x=this.a,w=x[e]
return new H.cp(A.ozV(this.b,w,e<x.length-1),new H.ay("task-frame-row-"+w.a,y.O))},
$S:z+15}
A.l9A.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.a,o=new D.e(p.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),n=B.a([],y.r)
for(x=J.P(e),w=this.b,v=y.N,u=y.v;x.B();){t=x.gF()
s=p.a.c
r=B.mz(v)
r.D(0,s.d)
if(new S.lD(r,u).gag(0)===0){t=w[t]
n.push(new Y.cW(t.a,q,t.c,q,q,q,q,q,!1,!1))}else n.push(w[t])}return E.fuu(new A.l9w(p),n,o)},
$S:z+16}
A.l9w.prototype={
$2(d,e){return E.AI(A5.nT,e.e,!1,null,new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"))},
$S:z+17}
A.la6.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mC(v.a):x.du(v)},
$S:0}
A.la7.prototype={
$0(){var x=this.a,w=this.b
return A.bq3(x,w,new A.l9N(x,w,this.c))},
$S:0}
A.l9N.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.la8.prototype={
$0(){return A.nQJ(this.a,this.b)},
$S:0}
A.l8V.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+4}
A.l8W.prototype={
$1(d){return d.y},
$S:z+4}
A.l8X.prototype={
$0(){var x=this.a,w=this.b
return A.bq3(x,w,new A.l8J(x,w,this.c))},
$S:0}
A.l8J.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l8Y.prototype={
$0(){return A.ejG(this.a,this.b)},
$S:0}
A.l8Z.prototype={
$0(){return A.nQJ(this.a,this.b)},
$S:0}
A.laN.prototype={
$2(d,e){var x=this.a
return E.Zb(E.AI(A5.nT,e.e,!1,null,x),x)},
$S:z+39}
A.lgZ.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oL(this.b),u=w.gfh(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.n2H(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lgN(w,v))},
$S:0}
A.lgN.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oV(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.lgn.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bh[w]
t.push(new E.Z7(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.Ht(new A.bmt(v.a,u),u),u,new A.lge(d,v),!1,u))}return B.h(t,C.k,u,C.b,C.f,0,C.c)},
$S:181}
A.lge.prototype={
$0(){B.aB(this.a,!1).aR(this.b.a)
return null},
$S:0}
A.lgo.prototype={
$0(){return this.a.a.c.oA(this.b,this.c)},
$S:0}
A.lfr.prototype={
$0(){return A.lbj(this.a)},
$S:9}
A.ldP.prototype={
$1(d){return new AP.fg(new A.ldn(this.a,this.b),null)},
$S:z+20}
A.ldn.prototype={
$2(d,e){return B.h(B.a([new H.a5(new A.lcX(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:125}
A.lcX.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?k:x.gR()
w=e.b/(x==null?C.x:x).a_(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.Z)
for(q=y.Y,p=0;p<3;++p){o=L.iX[p]
n=new D.e(x.a.c.b.b)
r.push(new E.BT(o,[n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],q))}q=this.c
s=E.fvJ(r,u,new A.lce(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.Q)
for(m=y.V,p=0;p<3;++p){o=L.j0[p]
l=new D.e(x.a.c.b.b)
n.push(new E.BT(o,[l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],m))}u=E.fvJ(n,u,new A.lcf(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(G.bh[p].a)
r=A.nTs(x.a.c.gkX(),r,new A.lcg(t,q),m,t.c)
m=new D.e(x.a.c.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(G.bS[p].a)
return F.bd(M.L,B.a([new B.u(v,k,s,k),new B.u(v,k,u,k),new B.u(v,k,r,k),new B.u(v,k,A.nTs(x.a.c.gkU(),m,new A.lci(t,q),n,t.d),k)],y.p),M.av,C.w,M.L,16,24,k)},
$S:z+5}
A.lce.prototype={
$1(d){return this.b.$1(new A.lbv(this.a,d))},
$S:z+21}
A.lbv.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lcf.prototype={
$1(d){return this.b.$1(new A.lbu(this.a,d))},
$S:z+22}
A.lbu.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lcg.prototype={
$1(d){return this.b.$1(new A.lbt(this.a,d))},
$S:17}
A.lbt.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lci.prototype={
$1(d){return this.b.$1(new A.lbs(this.a,d))},
$S:17}
A.lbs.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.ldO.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.Sv(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.ldo(w,d)),E.BS(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ldp(this.a,w,d))],y.p)},
$S:187}
A.ldo.prototype={
$0(){A.nQV(this.a)
this.b.$0()},
$S:0}
A.ldp.prototype={
$0(){var x=this.b.a.c
new A.lcY(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lcY.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m4w.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.C(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+23}
A.mcy.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+24}
A.mcx.prototype={
$1(d){return this.a.aR(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mcz.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mc2(d,u.e))
if(r==null)r=C.aD
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a3(u.c.$1(d),C.m,t,C.u,t,t,t,t,t,t,!1,C.y)
w=B.a([],y.p)
v=J.cw(r)
if(v.gag(r)>1)C.d.D(w,v.qh(r,v.gag(r)-1))
w.push(E.Sv(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.mc3(d)))
if(v.gf8(r))w.push(v.gb6(r))
return E.cLb(w,x,s)},
$S:z+2}
A.mc2.prototype={
$1(d){B.aB(this.a,!1).aR(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mc3.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.m4W.prototype={
$1(d){var x=this.b,w=this.c
if(d===!0){x=B.aS(x,y.N)
x.E(0,w)}else x=x.dX(B.cu([w],y.X))
return this.a.$1(x)},
$S:23}
A.lyG.prototype={
$1(d){var x=this.a.a.c
x.w=A7.eL[d]
x.W()
return null},
$S:2}
A.lyH.prototype={
$0(){return new H.a5(new A.lyn(this.a,this.b,this.c),null)},
$S:z+6}
A.lyn.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(F.D(B.a([F.R(i,1),new B.u(280,n,A.nRm(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nRm(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.d9(m)
x=(m==null?$.d4():m).b
m=h.c
m.toString
m=E.d9(m)
if(m==null)m=$.d4()
i=h.a.c
w=i.jc(i.Q)
i=h.a.c
v=i.b.e
u=AW.vd(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
t=(i==null?C.x:i).a_(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gn7()
q=E.nAM(n,s,n,u.b,n,n,new D.e(i).pu(w,v),160,u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.x.u(m.a.w),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aY(v),n,n,n,n,n,n,n,n,n,x.e,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).oZ(w,v),n,n,n,n,n,n,n,n,n,x.w,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(F.D(B.a([q,F.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oCv(h,h.a.c.Q))
i=A.ltB(h)
m.push(E.BS(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),T.el,!1,n,i))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.oBJ(h,l)
m=l?F.D(B.a([F.R(m,2),F.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.oxP(h)
if(m==null){m=B.a([new A0.hI(A.nPj(h),150,8,n),A.nPe(h)],k)
if(o!=null)m.push(o)
m.push(A.nOF(h,220))}else{i=B.aL(A.nPj(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A0.hI(i,150,8,n),new A0.hI(B.a([A.nPe(h),A.nOF(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lsd.prototype={
$0(){return this.a.a.c.jV(-1)},
$S:0}
A.lse.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.d9(p)
x=(p==null?$.d4():p).b.x
p=this.b
w=B.bf(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gR()
t=AY.ks(r,w,v,u==null?C.x:u)
q=q.a.c
s=new D.e(q.b.b).p6(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:100}
A.lsf.prototype={
$0(){return this.a.a.c.jV(1)},
$S:0}
A.lrz.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:113}
A.lry.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:92}
A.ltN.prototype={
$0(){return A.lsQ(this.a)},
$S:9}
A.ltc.prototype={
$1(d){return new A.aU8(this.a.a.c,this.b)},
$S:z+27}
A.ltb.prototype={
$1(d){var x=null
return B.a([E.BS(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),T.el,!1,x,new A.lt1(this.a,d))],y.p)},
$S:192}
A.lt1.prototype={
$0(){var x=this.a.gbd()
x=x==null?null:x.a.c.oy(x.gc3())
if(x===!0)this.b.$1(!0)},
$S:0}
A.ltX.prototype={
$0(){return A.lxw(this.a)},
$S:9}
A.ly2.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cLb(B.a([E.Sv(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lxF(d)),E.BS(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lxG(d))],y.p),x,v)},
$S:z+2}
A.lxF.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.lxG.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.lrp.prototype={
$0(){return this.blV()},
blV(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.mbW(new A.lri(p,u,r),new A.lr8(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lr8.prototype={
$1(d){var x=this,w=x.f
return new A.aVt(x.b,x.c,x.d,x.e,new A.lqS(x.a,w),null,w.l("aVt<0>"))},
$S(){return this.f.l("aVt<0>(c)")}}
A.lqS.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lri.prototype={
$1(d){var x=null
return B.a([E.BS(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lqT(this.a,d))],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lqT.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lwG.prototype={
$1(d){var x=this.a
new A.lux(x,d).$0()
x.W()
return null},
$S:z+28}
A.lux.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lwH.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vr(d)},
$S:4}
A.lwI.prototype={
$1(d){var x=this.a
new A.luw(x,d).$0()
x.W()
return null},
$S:8}
A.luw.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lwJ.prototype={
$1(d){return d.c},
$S:z+29}
A.lwL.prototype={
$1(d){var x=this.a
new A.luv(x,d).$0()
x.W()
return null},
$S:z+30}
A.luv.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lwM.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:z+31}
A.lwN.prototype={
$1(d){var x=this.a
new A.luu(x,d).$0()
x.W()
return null},
$S:8}
A.luu.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.lxn.prototype={
$1(d){var x,w=this.a.c
w.toString
x=this.b
return E.nAN(w,new B.cH(d,!x,!1,!1,x,C.aO))},
$S:1543}
A.lwO.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.D(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.aa,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:50}
A.jGQ.prototype={
$1(d){var x=this.a
x.n(new A.jGH(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jGH.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iNJ.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc3(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qN(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.nAH(!0,u,p.v(0,"start"),m,u,o,l,q.gpE(),n)
l=r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
o=q.c
m=C.q.ct(o,60)
o=C.q.a5(o,60)
o=E.ncM(!0,p.v(0,"end"),l,new A.iNg(t),u,new R.ew(m,o,0))
m=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
l=B.a([],y.K)
for(x=y.z,w=0;w<3;++w){v=G.bh[w]
l.push(new E.BT(v.a,D.aW(v.b,s),x))}s=E.fvJ(l,m,new A.iNh(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
m=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,o,s,E.Oj(C.ap,!1,u,!0,p.v(0,"note"),u,u,m,u,u,q,u,5,2,!1,new A.iNi(t),u,u,u,!1,u,u,u,u,u)],y.p),C.k,u,C.b,C.f,16,C.c)},
$S:88}
A.iNg.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gc3()
new A.iMM(x,d).$0()
w.W()}},
$S:z+7}
A.iMM.prototype={
$0(){var x=this.b
return this.a.gc3().c=x.a*60+x.b},
$S:0}
A.iNh.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iML(x,d).$0()
w.W()
return null},
$S:1}
A.iML.prototype={
$0(){return this.a.gc3().d=this.b},
$S:0}
A.iNi.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iMK(x,d).$0()
w.W()
return null},
$S:1}
A.iMK.prototype={
$0(){return this.a.gc3().e=this.b},
$S:0}
A.lOF.prototype={
$0(){return new H.a5(new A.lNC(this.a),null)},
$S:z+6}
A.lNC.prototype={
$2(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=B.S(a4,C.z)
a3=a3==null?a2:a3.gR()
x=(a3==null?C.x:a3).a_(1)
w=a5.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===G.ao?"\u060c ":" \xb7 "
a3=this.a
t=a3.a.c.gnR()
s=new D.e(a3.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=y.T
q=B.a([],r)
if(t.length===0)q.push(new A.lMy(a3))
for(p=t.length,o=0;o<t.length;t.length===p||(0,B.H)(t),++o)q.push(new A.lMz(a3,t[o]))
q.push(new A.lMA(a3,t))
n=new A.VS(s,q,AN.il)
m=a3.a.c.go2()
s=new D.e(a3.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
q=B.a([],r)
if(m.length===0)q.push(new A.lMB(a3))
for(p=H.a_(m,0,y.m),l=J.P(p.a),p=p.b,k=new H.a0(l,p);k.B();){j={}
i=k.c
i=i>=0?new B.v(p+i,l.gF()):B.M(B.Y())
j.a=j.b=null
j.b=i.a
j.a=i.b
q.push(new A.lMC(j,a3))}q.push(new A.lMD(a3))
h=new A.VS(s,q,A3.ny)
g=a3.a.c.gmO()
s=new D.e(a3.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(g.length===0)q.push(new A.lME(a3))
for(p=g.length,o=0;o<g.length;g.length===p||(0,B.H)(g),++o)q.push(new A.lMF(g[o],a3))
f=new A.VS(s,q,A3.nA)
s=new D.e(a3.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=B.a([],r)
for(o=0;o<5;++o)r.push(new A.lMH(G.bS[o],a3))
e=new A.VS(s,r,A3.ma)
s=a3.a.c.jv(G.iS)
d=O.ll(new A.lMI(a3,u),a3.a.c.a.e.$0(),s,y.k)
s=new A.lO3()
a0=new H.cp(A.oEl(a3),a3.w)
a1=new H.cp(A.oEH(a3),a3.y)
r=a3.a.c.b.b
q=$.dp()
p=new D.e(r).gcs()[B.b5(q)-1]
l=r===G.ao?"\u060c ":" \xb7 "
q=new D.e(r).hK(q)
r=a3.c
r.toString
r=E.d9(r)
if(r==null)r=$.d4()
k=a3.c
k.toString
k=E.d9(k)
if(k==null)k=$.d4()
k=B.d(p+l+q,a2,a2,a2,a2,a2,a2,a2,a2,a2,r.b.x.u(k.a.w),a2,a2,a2,a2,a2)
r=new D.e(a3.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a3.c
q.toString
q=E.d9(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a2,a2,a2,B.d(r,a2,a2,a2,a2,a2,a2,a2,a2,a2,(q==null?$.d4():q).b.b,a2,a2,a2,a2,a2),!1,a2,a2,a2,a2,a2,!1,a2,!1,a2,a2,!0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2)],p),C.v,a2,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([X.lT(a2,B.a([new X.fu(a2,a2,B.a([a0,C.an,a1],p))],y.S),A2.nZ,U.dC,U.fE),A.oDB(a3,n,e,t.length!==0),F.D(B.a([F.R(s.$1(B.a([h,f],p)),1),F.R(d,1)],p),C.v,a2,C.b,C.j,24,a2,a2)],p))
else C.d.D(q,B.a([a0,a1,B.iy(n,a3.x,a2,a2),h,e,d,f],p))
return s.$1(q)},
$S:10}
A.lMy.prototype={
$0(){var x=null
return E.xF(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lMz.prototype={
$0(){return A.oE_(this.a,this.b)},
$S:43}
A.lMA.prototype={
$0(){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).o1(new B.aV(t,new A.lLB(),B.aN(t).l("aV<1>")).gag(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.xF(I.fqd,new A.lLC(w),!1,v,u,x)},
$S:z+1}
A.lLB.prototype={
$1(d){return d.y},
$S:z+4}
A.lLC.prototype={
$0(){return this.a.bw(G.d7)},
$S:0}
A.lMB.prototype={
$0(){var x=null
return E.xF(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lMC.prototype={
$0(){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aW(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.xF(new A.Ht(new A.bmt(w,t),new H.ay("today-blocks-lead-"+r,y.O)),t,!1,B.d(new D.e(v).nQ(q)+A.niT(s)+s.a.c.c7(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:43}
A.lMD.prototype={
$0(){var x=null,w=this.a
return E.xF(I.fqo,new A.lLA(w),!1,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+1}
A.lLA.prototype={
$0(){return this.a.bw(G.fb)},
$S:0}
A.lME.prototype={
$0(){var x=null
return E.xF(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lMF.prototype={
$0(){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aW(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.xF(new A.Ht(Ah.Cb,new H.ay("today-later-lead-"+w.a,y.O)),new A.lLz(v,w),!1,B.d(new D.e(u).gcs()[B.b5(w.f)-1]+A.niT(v)+v.a.c.c7(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+1}
A.lLz.prototype={
$0(){return this.a.du(this.b)},
$S:0}
A.lMH.prototype={
$0(){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aW(u,q)
q=B.d(D.aW(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jk(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aW(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.xF(new A.aTl(x,new H.ay("today-team-lead-"+t,y.O)),v,!1,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+1}
A.lMI.prototype={
$2(d,e){var x,w,v,u,t,s,r=this.a,q=new D.e(r.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p=B.a([],y.T)
if(J.fh(r.a.c.z.a[0]))p.push(new A.lLx(r))
for(x=H.a_(r.a.c.z.a[0],0,y.n),w=J.P(x.a),x=x.b,v=new H.a0(w,x),u=this.b;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Y())
t.a=t.b=null
t.b=s.a
t.a=s.b
p.push(new A.lLy(t,r,u,e))}return new A.VS(q,p,B9.pM)},
$S:z+33}
A.lLx.prototype={
$0(){var x=null
return E.xF(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lLy.prototype={
$0(){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=V.cW
break
case 1:x=AJ.lI
break
case 2:x=Ai.zg
break
case 3:x=B0.kD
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
return E.xF(new A.Ht(x,new H.ay("today-feed-lead-"+r,y.O)),t,!1,B.d(v+u.c+B.jG(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t)},
$S:z+1}
A.lO3.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lFO.prototype={
$3$level(d,e,f){var x=f?U.fE:U.m7
return X.lT(null,B.a([new X.fu(null,null,B.a([d,C.an,e],y.p))],y.S),A2.nZ,U.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:175}
A.lHJ.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+4}
A.lIe.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.exT(new A.lIQ(r,t,v.c,v.d),s,!1,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o3(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lIQ.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a,l=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),k=o.b,j=B.a([E.Sv(B.d(new D.e(k.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.lID(d))],y.p),i=o.c,h=C.i.G(i,1,1.6)
i=i>1.4?3:5
x=k.a.c.b.b
w=new D.e(x).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=B.a([],y.e)
for(u=o.d,t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.H)(u),++r){q=u[r]
p=k.a.c
v.push(new E.Oe(D.aW(q.b,p.b.b),new A.lIE(d,q),B.a([p.c7(q.d)],s),n,n))}return E.cLb(j,B.J(n,n,n,new B.t(new B.C(0,1/0,0,52*h*i+56),E.nAF(!0,v,x,w,n),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),l)},
$S:z+2}
A.lID.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lIE.prototype={
$0(){B.aB(this.a,!1).aR(this.b.a)
return null},
$S:0}
A.lHf.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dX(s.a)
x=new D.e(t).of(s)
u=new D.e(u.a.c.b.b).oO(x)
t=w.e
t=w.d?t.r:t.w
return new B.he(B.J(v,v,v,AD.cK(C.F,B.d(x,L.ji,v,v,v,v,v,v,v,v,w.c.Q.v9(t,Z.a6,44,1.1),v,C.U,v,v,v),Au.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lHK.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lHL.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.BS(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Am.G4,!1,A9.hI,s.gou())
s=u.b.length===0
x=s?t:u.c
w=E.kP(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),W.G0,!1,A9.i1,x)
if(u.d)v=A8.tr(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.BS(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),W.G_,!1,t,s)}s=e.d<1/0?C.a9:C.R
return B.h(B.a([new F.at(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lKy.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gR()
x=(o==null?C.x:o).a_(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dL(v.gj7().length)
t=new D.e(o.a.c.b.b).aY(this.b)
v=o.a.c.b.b
s=new A.ci1(new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lKo(o),Ac.w6)
r=new A.ci1(new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lKp(o),Ac.w7)
q=new A.ep9(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new AB.eb(F.D(B.a([F.R(s,1),F.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(F.R(q,1))
else o.push(new B.u(p,148*C.i.G(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lKo.prototype={
$0(){return this.a.bw(G.d7)},
$S:0}
A.lKp.prototype={
$0(){return this.a.bw(G.fb)},
$S:0}
A.lG8.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.jNF.prototype={
$1(d){return d.a===this.a.c},
$S:94}
A.kua.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=E.d9(d)
if(p==null)p=$.d4()
x=y.p
w=B.a([],x)
for(v=H.a_(this.a.d,0,y.cq),u=J.P(v.a),v=v.b,t=new H.a0(u,v);t.B();){s=t.c
s=s>=0?new B.v(v+s,u.gF()):B.M(B.Y())
r=B.a([],x)
if(s.a>0)r.push(I.cDi)
r.push(s.b.$0())
C.d.D(w,r)}return E.fX(q,!1,new B.n(AL.cR,B.h(w,C.k,q,C.b,C.f,0,C.c),q),q,K.mW,q,p.r,!1,C.n,q)},
$S:z+34}
A.lVx.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ixU.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.c
if(u<=0)v=B7.oe
else{v=v.d?A1.fN:C.n
x=e.d
v=E.fX(w,!1,new B.u(14,C.i.G(x*u,14,x),w,w),w,K.C7,w,7,!1,v,w)}return E.fX(w,!1,new B.a7(Ar.be,w,w,v,w),w,K.r4,w,7,!1,C.n,w)},
$S:z+35}
A.m0v.prototype={
$1(d){return new E.a4I(d,null)},
$S:z+37}
A.m0a.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cLb(B.a([E.Sv(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.m_A(d)),E.kP(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.m_B(d)),E.BS(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.m_C(d))],y.p),u,v)},
$S:z+2}
A.m_A.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.m_B.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.m_C.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.m18.prototype={
$0(){return this.a.bw(this.b)},
$S:0}
A.lZM.prototype={
$2(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Settings",e="Add entry",d="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",a0="\u8a18\u9332\u3092\u8ffd\u52a0",a1="Eintrag hinzuf\xfcgen",a2="maya",a3="Fieldwork Studio",a4=this.a,a5=a4.a.c
if(!a5.f){a5=a5.b.b
x=B.d(new D.e(a5).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
return new A.HF(E.a4H(B.a([E.BS(!1,B.d(new D.e(a5).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,!1,g,new A.lZ8(a4))],y.p),I.dEu,g,x,K.tx),g,g,!0,1136,g)}a5=B.a2(a6,C.aa,y.w).w.a.a
if(a5<600)a5=N.bl
else a5=a5<1024?N.cy:N.bM
w=a5===N.bl
a5=B.a([],y._)
for(x=H.a_(B.a([new B.v(a4.w,N.aG),new B.v(a4.x,N.bq),new B.v(a4.y,N.bq),new B.v(a4.z,N.aG)],y.U),0,y.b),v=J.P(x.a),x=x.b,u=new H.a0(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gF()):B.M(B.Y())
s=t.a
r=t.b
t=a4.a.c.b.b
a5.push(new E.a4J(r.a,new B.N(new D.e(t).gkh()[s].a,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),new B.N(new D.e(t).gkh()[s].b,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),r.b))}x=a4.a.c
v=x.CW
u=B.a([],y.a)
for(q=0;q<4;++q){p=G.bJ[q]
t=p.a
o=A4.rq[t]
A:{if(G.fb===p&&w){t=new D.e(a4.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Stunden")
break A}if(G.o4===p&&w){t=new D.e(a4.a.c.b.b).j(f,"\u0627\u0644\u0636\u0628\u0637","\u8a2d\u5b9a","Optionen")
break A}n=new D.e(a4.a.c.b.b)
t=[n.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),n.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),n.j(f,"\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t]
break A}u.push(new E.Is(new B.c4(o,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}t=a4.a.c
o=t.r
n=t.as==null
if(w)m=!n||o===G.fb||o===G.o4
else m=!1
if(m)m=g
else{m=t.b.b
l=new D.e(m).j(e,d,a0,a1)
m=new D.e(m).j(e,d,a0,a1)
l=E.Zb(E.nAL(T.el,A.ltB(a4),m),l)
m=l}l=A.ltB(a4)
k=t.b.b
l=E.BS(!1,B.d(new D.e(k).j(e,d,a0,a1),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),T.el,!1,g,l)
k=new D.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
t=t.cZ(a2)
j=a4.a.c.cZ(a2)
i=B.d(a4.a.c.cZ(a2),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
h=a4.a.c
t=B.J(g,!0,g,E.xF(new A.aTl(j,g),new A.lZ9(a4),!1,B.d(new D.e(h.b.b).j(a3,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a3),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),i,g),!1,g,g,g,g,g,!0,g,!1,g,g,g,g,g,g,g,g,g,g,g,g,g,k+", "+t,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,C.o,g)
switch(h.r.a){case 0:k=A.oEY(a4)
break
case 1:k=A.oBo(a4)
break
case 2:k=A.oCl(a4)
break
case 3:k=A.oC7(a4)
break
default:k=g}return E.nBc(new E.b4S(u,o.a,new A.lZa(a4),k,g,!1,I.fsN,m,l,t,n,g),x.gpH(),v,a5)},
$S:12}
A.lZ8.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fc(G.bj)
return null},
$S:0}
A.lZa.prototype={
$1(d){return this.a.bw(G.bJ[d])},
$S:2}
A.lZ9.prototype={
$0(){return this.a.bw(G.o4)},
$S:0}
A.kt2.prototype={
$1(d){var x=null
return new B.a7(C.aV,x,x,new B.t(new B.C(0,this.a.a.r,0,1/0),d,x),x)},
$S:25}
A.kP2.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw(),u=v.b,t=E.noE(u.r,u.f,C.af),s=E.noE(u.r,u.f,C.I),r=x
switch(u.a.a){case 0:break
case 1:r=C.af
break
case 2:r=C.I
break}return E.nAy(r,new A.kP1(w,u),s,!1,new A.cmz(v,w.e),new B.lN(u.b.b,x,x),x,L.ia,t,"Stint")},
$S:z+38}
A.kP1.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.x}else q=new B.c0(q)
q=r.oJ(!0,q)
r=this.a
x=B.az(y.u,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a2(0,new B.cH(C.cT,!u,!1,!1,u,C.aO),new A.kP_(r))}e.toString
return new O.hn(s,B.hx(Bc.Dq(new AG.hw(x,e,t),new A.kP0(r)),q),t)},
$S:z+25}
A.kP0.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.i8()},
$S:0}
A.kP_.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.hl()},
$S:0};(function installTearOffs(){var x=a._instance_0u,w=a._instance_1u
x(A.c0o.prototype,"giv","cf",9)
var v
w(v=A.ccE.prototype,"gb2","b0",3)
w(v,"gaB","aU",3)
w(v,"gbf","aP",3)
w(v,"gba","aW",3)
x(v=A.bry.prototype,"gic","hl",8)
x(v,"gip","ed",9)
x(v,"gkT","i8",8)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(B.k,[A.c_S,A.aVt,A.aU8,A.HF,A.bRy,A.cmz])
v(B.m,[A.c0o,A.c9q,A.c0D,A.bry,A.e4C,A.ee9])
v(B.dV,[A.iF_,A.iF1,A.iKY,A.iKk,A.iGT,A.iGS,A.k9X,A.ka1,A.ka_,A.lm3,A.llP,A.lkX,A.lkp,A.liz,A.lju,A.l9A,A.l9w,A.laN,A.ldn,A.lcX,A.m4w,A.lyn,A.lse,A.lwM,A.lwO,A.iNJ,A.lNC,A.lMI,A.lHK,A.lHL,A.lKy,A.lVx,A.ixU,A.lZM,A.kP2,A.kP1])
v(B.d8,[A.iFB,A.iFC,A.iGI,A.iGJ,A.iGK,A.iGb,A.iGc,A.iGM,A.iGN,A.iGO,A.iGP,A.iGQ,A.iGR,A.ihY,A.kgv,A.ka0,A.k9Z,A.k9Y,A.lmt,A.lms,A.lmi,A.ll0,A.ll_,A.lkY,A.lkZ,A.lhd,A.liE,A.ljn,A.lhW,A.lhV,A.lhU,A.lhT,A.l8V,A.l8W,A.lgn,A.ldP,A.lce,A.lcf,A.lcg,A.lci,A.ldO,A.lcY,A.mcy,A.mcx,A.mcz,A.mc2,A.m4W,A.lyG,A.lrz,A.lry,A.ltc,A.ltb,A.ly2,A.lr8,A.lqS,A.lri,A.lwG,A.lwH,A.lwI,A.lwJ,A.lwL,A.lwN,A.lxn,A.jGQ,A.iNg,A.iNh,A.iNi,A.lLB,A.lO3,A.lFO,A.lHJ,A.lIQ,A.lHf,A.jNF,A.kua,A.m0v,A.m0a,A.lZa,A.kt2])
v(B.i,[A.aVc,A.dmn,A.Ht,A.bmt,A.c5A,A.ci1,A.VS,A.ep9,A.drN,A.eei,A.aTl])
u(A.dxx,B.dg)
u(A.V6,B.dB)
u(A.etg,B.I)
u(A.eth,A.etg)
u(A.ccE,A.eth)
v(B.dR,[A.lfL,A.ljo,A.ljp,A.ljr,A.ljs,A.ljt,A.la6,A.la7,A.l9N,A.la8,A.l8X,A.l8J,A.l8Y,A.l8Z,A.lgZ,A.lgN,A.lge,A.lgo,A.lfr,A.lbv,A.lbu,A.lbt,A.lbs,A.ldo,A.ldp,A.mc3,A.lyH,A.lsd,A.lsf,A.ltN,A.lt1,A.ltX,A.lxF,A.lxG,A.lrp,A.lqT,A.lux,A.luw,A.luv,A.luu,A.jGH,A.iMM,A.iML,A.iMK,A.lOF,A.lMy,A.lMz,A.lMA,A.lLC,A.lMB,A.lMC,A.lMD,A.lLA,A.lME,A.lMF,A.lLz,A.lMH,A.lLx,A.lLy,A.lIe,A.lID,A.lIE,A.lKo,A.lKp,A.lG8,A.m_A,A.m_B,A.m_C,A.m18,A.lZ8,A.lZ9,A.kP0,A.kP_])
u(A.dIm,B.ba)
u(A.dYW,B.jU)
x(A.etg,B.ax)
w(A.eth,B.bh)})()
B.cz(b.typeUniverse,JSON.parse('{"c_S":{"k":[],"b":[]},"V6":{"dB":["I"],"e1":[],"f1":["I"],"eL":[]},"aVt":{"k":[],"b":[]},"aU8":{"k":[],"b":[]},"c0D":{"m":["aU8"]},"VS":{"i":[],"b":[]},"bry":{"m":["cmz"]},"HF":{"k":[],"b":[]},"bRy":{"k":[],"b":[]},"cmz":{"k":[],"b":[]},"c0o":{"m":["c_S"]},"aVc":{"i":[],"b":[]},"dmn":{"i":[],"b":[]},"dxx":{"dg":[],"aT":[],"b":[]},"ccE":{"bh":["I","V6"],"I":[],"ax":["I","V6"],"O":[],"aY":[],"ax.1":"V6","bh.1":"V6","bh.0":"I","ax.0":"I"},"c9q":{"m":["aVt<1>"]},"Ht":{"i":[],"b":[]},"bmt":{"i":[],"b":[]},"dIm":{"ba":[],"aT":[],"b":[]},"dYW":{"I":[],"bI":["I"],"O":[],"aY":[]},"c5A":{"i":[],"b":[]},"ci1":{"i":[],"b":[]},"ep9":{"i":[],"b":[]},"drN":{"i":[],"b":[]},"e4C":{"m":["HF"]},"eei":{"i":[],"b":[]},"aTl":{"i":[],"b":[]},"ee9":{"m":["bRy"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eT"),g:x("C"),k:x("aX"),I:x("e3"),z:x("BT<l>"),V:x("BT<ek>"),Y:x("BT<el>"),W:x("It<en>"),d:x("o<f>"),P:x("o<a4C>"),e:x("o<Oe>"),a:x("o<Is>"),q:x("o<aud>"),K:x("o<BT<l>>"),Q:x("o<BT<ek>>"),Z:x("o<BT<el>>"),o:x("o<Sx>"),i:x("o<It<en>>"),_:x("o<a4J>"),R:x("o<fM>"),r:x("o<cW>"),C:x("o<ej>"),U:x("o<+(dO<m<k>>,jv)>"),f:x("o<+(r,r)>"),F:x("o<ja>"),s:x("o<l>"),S:x("o<fu>"),p:x("o<b>"),c:x("o<r?>"),T:x("o<b()>"),j:x("al<fk>"),D:x("al<m<k>>"),E:x("al<c0D>"),t:x("al<bry>"),w:x("eU"),J:x("en"),b:x("+(dO<m<k>>,jv)"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),m:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),x:x("I"),u:x("h_"),G:x("ef"),N:x("l"),B:x("ek"),A:x("el"),v:x("lD<l>"),O:x("ay<l>"),l:x("b"),cq:x("b()"),L:x("V6"),y:x("A"),cb:x("r"),bL:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.cDh=new E.aua(C.y,1,0,0,null)
I.aB2=new E.aua(C.w,1,0,0,null)
I.cDi=new E.aua(C.w,1,12,12,null)
I.cDy=new E.aue(null,56,10,null)
I.dDv=new B.c4(W.FX,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dw_=new B.j(57677,"Lucide","lucide_icons_flutter",!1)
I.dDD=new B.c4(I.dw_,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dDS=new B.c4(Ak.FY,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dE2=new B.c4(B3.v5,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dh4=new B.j(57614,"Lucide","lucide_icons_flutter",!1)
I.dEu=new B.c4(I.dh4,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.eW4=new B.u(null,96,null,null)
I.eXU=new Ad.ob(I.eW4,null)
I.fq_=new A.c5A(!0,10,AK.kR)
I.fq5=new A.Ht(Ax.xb,null)
I.fqd=new A.Ht(Af.v8,AO.oT)
I.fqo=new A.Ht(Ag.rb,null)
I.fsN=new A.eei(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pi_","ocz",()=>{var w,v,u,t,s=B.a([],B.L("o<dX>"))
for(w=K.aRo.ghT(),w=w.gaN(w);w.B();){v=w.gF()
u=v.a
v=v.b
t=A.o4A(E.nni(u,C.af))
s.push(B5.aBX(A.o4A(E.nni(u,C.I)),u,v.a,t))}return s})
x($,"piJ","ocY",()=>$.ocz())
x($,"pg5","obi",()=>{var w,v,u,t,s=B.a([],B.L("o<oL>"))
for(w=$.ocY(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["SgEsW0Qx/CqJFIuUTU4aTw0acMw="]=a.current})($__dart_deferred_initializers__);