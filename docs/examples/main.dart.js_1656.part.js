((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ae,Af,Ag,Ah,Ai,Aj,Z,Ak,Al,V,H,A4,Am,W,An,Ao,Ap,Aq,Ar,A5,As,At,Au,S,Av,Aw,T,Ax,A={
nOv(d){var x,w,v,u,t=null,s=Q.wf(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=new D.e(s).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(s).aX(r)
w=q===0
v=w?t:new D.e(d.a.c.b.b).aX(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=N.dS
break A}u=N.eS
break A}s=A.fvz(v,w?t:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),t,x,t,u,s)
x=d.a.c.b.b
v=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aX(p)
return B.a([s,A.fvz(t,t,new D.e(d.a.c.b.b).q0(o),v,t,t,x)],y.o)},
ox0(d){var x,w,v,u=null,t=d.a.c.glj().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pk(x.gpB(),t)
x=A.fvz(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,u,x)
break A}return x},
nNK(d,e,f){var x=null
return new A.dxk(B.a([E.bFO(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),E.fsR(new B.a7(C.aU,x,x,f,x),x)],y.p),x)},
nOq(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wd(d.a.c),t=d.a.c,s=t.b.b
return A.nNK(d,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),new E.bFC(u.c,u.a,u.b,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new D.e(s).gla(),Q.we(t),null))},
nNR(a1,a2){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Estimate and actual time",k="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",j="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",i="Gesch\xe4tzte und tats\xe4chliche Zeit",h=new D.e(a1.a.c.b.b).j(l,k,j,i),g=y.p,f=B.a([],g),e=a1.a.c.glj().length,d=a1.a,a0=a1.c
if(e===0){g=new D.e(d.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
a0.toString
a0=E.d8(a0)
f.push(B.d(g,m,m,m,m,m,m,m,m,m,(a0==null?$.d4():a0).b.w,m,m,m,m,m))}else{e=new D.e(d.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
a0.toString
a0=E.d8(a0)
e=B.d(e,m,m,m,m,m,m,m,m,m,(a0==null?$.d4():a0).b.w,m,m,m,m,m)
d=new D.e(a1.a.c.b.b).j(l,k,j,i)
a0=B.a([],y.q)
for(x=Q.wb(a1.a.c),w=x.length,v=y.f,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=B.a([],v)
for(r=t.b,q=r.length,p=0;p<r.length;r.length===q||(0,B.H)(r),++p){o=r[p]
n=o.b
if(n!=null)s.push(new B.v(o.a/60,n/60))}a0.push(new E.au7(t.a,s))}x=a1.a.c
w=new D.e(x.b.b).gn6()
C.d.D(f,B.a([e,E.nAb(new A.kfN(a1),a2,d,Q.wc(x),a0,w)],g))}return A.nNK(a1,h,B.h(f,C.k,m,C.b,C.j,12,C.c))},
oAA(d){var x=null
return AT.vH(B.J(x,x,x,B.tT(C.m,x,d.f,C.dZ,B.uL(),new A.llK(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.llL(d),y.H)},
oA_(d){return new A.lf2(d)},
nQ6(d){var x
d.e.fJ(M.ds)
x=d.a.c
new A.lgv().$1(x.c)
x.W()},
nQg(d){var x,w,v,u,t,s,r,q,p=null,o=d.a.c,n=o.c,m=o.gjo(),l=J.hg(d.a.c.z.a[3])&&n.gng()
o=d.a.c
x=o.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b4A(B.a([E.Z1(E.AH(B.b6(AQ.qb,p,p,p,p,p,p,p,p,p,p,p,p,p),o.gdV(),!1,p,x),x),d.giB()],v),p,w)
t=new A.lhR()
w=d.a.c.b.b
x=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(p,p,p,E.nAd(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),p,new A.liF(d)),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,x,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
w=A.ozJ(d)
o=n.giZ()
s=d.a
if(o===0)o=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{o=s.c.b.b
o=new D.e(o).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(o).dJ(n.giZ())+")"}w=E.kP(B.d(o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),W.G4,!1,p,w)
o=d.a.c
s=o.e
r=B.b6(s?V.es:Ao.ty,p,p,p,p,p,p,p,p,p,p,p,p,p)
o=o.b.b
o=B.a([x,A8.tr(w,p,p,8,E.kP(B.d(s?new D.e(o).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(o).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),r,!1,p,new A.liG(d)),8)],v)
if(n.giZ()>0){x=B.a([],v)
w=n.a
if(w!==L.fm)x.push(t.$2(new D.e(d.a.c.b.b).tm(w),new A.liH(d)))
for(w=n.d,w=w.gaN(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.c5(s),new A.liJ(d,s)))}for(w=n.e,w=w.gaN(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.cX(s),new A.liK(d,s)))}o.push(Aa.i3(x,M.av,8,8))}if(d.a.c.e)o.push(A.oyS(d))
x=d.a
if(l){x=x.c.b.b
w=B.d(new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
s=B.d(new D.e(x).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
r=A.oA_(d)
q=E.a4A(B.a([E.kP(B.d(new D.e(x).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,r)],v),Az.aCO,s,w,p)}else{x=x.c.b.b
w=B.d(new D.e(x).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
q=E.a4A(C.aC,I.dDu,B.d(new D.e(x).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),w,K.tw)}x=d.a.c
if(x.y!==L.eq){o=B.aL(o,y.l)
o.push(d.jR(new A.liL(q)))
return E.nbV(new A.HD(B.h(o,C.k,p,C.b,C.j,16,C.c),u,p,!0,1136,p),x.gdV())}o=B.aL(o,y.l)
w=m.length
if(w===0)o.push(q)
else o.push(E.bFO(B.d(new D.e(d.a.c.b.b).oo(w),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!0))
return E.nbV(new A.HD(B_.t9(0,p,C.m,p,C.u,p,M.h6,p,p,p,!1,p,C.x,!1,B.a([new Ad.oc(B.h(o,C.k,p,C.b,C.j,16,C.c),p),Ba.Jk(new A.liM(m,d),m.length,p),I.eXT],v)),u,p,!1,1136,p),x.gdV())},
oyS(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nPA(d,S.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.cKY(p,B.d(new D.e(m.b.b).or(S.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,K.a9s),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bc(M.L,B.a([m,E.Sw(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x.goq())],w),M.ax,C.y,M.L,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mA(o)
q.D(0,r.d)
r=new S.lE(q,u).gaf(0)===0?p:s.d
v.push(new E.Ip(K.b5M,r,new B.N(s.a,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),s.c,s.x,!1,p))}return B.h(B.a([x,E.nAn(v,new A.l8S(d,n),m)],w),C.k,p,C.b,C.j,8,C.c)},
oz6(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cu([p],o),m=d.a.c
if(m.e)x=S.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.Hr(E.nbO(q,q,C.n,x),q):new A.aTe(o.cX(e.e),q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c5(e.d)
v=d.a.c.b.b
u=v===G.ao?"\u060c ":" \xb7 "
v=B.d(m+u+new D.e(v).hH(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=d.a.c
u=m.e
t=u?q:Ay.agg
s=E.xF(new B.a6(!0,o,q),new A.l9o(d,e),x,v,w,t)
if(u)s=new B.cV(B.J(q,q,x,s,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=m.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
o=B.a([new Ab.ej(m,q,new A.l9p(d,n,e),!1,q),new Ab.ej(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.l9q(d,n),!0,q)],y.C)
r=E.nAg(d.a.c.e?s:new B.ac(C.aK,q,C.a0,C.m,B.a([s,new B.n(Aj.z0,A.ozf(d,n,p),q)],y.p),q),o)
if(!f)return r
return B.h(B.a([r,I.aB1],y.p),C.k,q,C.b,C.j,0,C.c)},
nPA(d,e){var x,w,v,u,t=null,s=e.gf8(e)&&J.n9(d.a.c.z.a[3],new A.l8c(e)).cK(0,new A.l8d()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}u=B.b6(s?An.L6:V.cW,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new Y.cW(x,t,u,new A.l8e(d,e,s),t,t,t,t,!1,!1),new Y.cW(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,I.dE1,new A.l8f(d,e),t,t,t,t,!1,!1),new Y.cW(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,Av.TN,new A.l8g(d,e),t,t,t,t,!0,!1)],y.r)},
ozf(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===G.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.fu4(new A.la4(t+s+f),A.nPA(d,e),u)},
bpY(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpY=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cG(),$async$bpY)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpY,w)},
nPV(d,e){return A.bpY(d,e,new A.lgg(d,e))},
ejt(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ejt=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mbd(null,new A.lfF(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ejt)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpY(d,e,new A.lfG(d,e,u)),$async$ejt)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ejt,w)},
laB(d){return A.ozs(d)},
ozs(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$laB=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.mbd(new A.ld5(u,d),new A.ld6(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$laB)
case 2:return B.ap(null,w)}})
return B.aq($async$laB,w)},
ozJ(d){return new A.leJ(d)},
oGj(d){return new H.a5(new A.m3O(d),null)},
mbd(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mbP(x,i))
if(v==null)v=C.aC
return E.o4S(new A.mbQ(e),g,v,w,i)}return E.exr(new A.mbR(d,h,e,f,i),g,!1,i)},
nSE(d,e,f,g,h){var x,w,v,u=null,t=B.a([],y.p)
for(x=g.length,w=0;w<g.length;g.length===x||(0,B.H)(g),++w){v=g[w]
t.push(new E.b4C(h.k(0,v),new A.m4d(f,h,v),new B.N(d.$1(v),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,u))}return E.nzO(t,u,u,e)},
oBx(d){var x,w,v,u,t,s,r,q=null,p="Zeiterfassung",o=d.a.c,n=o.w
o=new D.e(o.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",p)
x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?q:x.gS()
x=(x==null?C.w:x).Z(1)
w=y.p
v=B.a([],w)
for(u=0;u<2;++u){t=A7.eM[u]
s=new D.e(d.a.c.b.b)
v.push(new B.N([s.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),s.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][t.a],q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q))}r=E.nbX(x>1.4,new A.lxY(d),n.a,o,v)
o=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",p),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
o=E.b4A(B.a([d.giB()],w),q,o)
return new A.HD(d.jR(new A.lxZ(r,d,n)),o,q,!0,1136,q)},
nQy(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qj(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Z1(E.AH(B.b6(AU.ra,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lrv(d),!1,v,x),x)
w=F.R(B.J(v,v,v,new B.a6(!0,new H.a5(new A.lrw(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.C(B.a([x,w,E.Z1(E.AH(B.b6(AV.r9,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lrx(d),!1,v,u),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
oAV(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
a5.toString
a5=E.d8(a5)
if(a5==null)a5=$.d4()
x=a6.c
x.toString
x=E.d8(x)
w=(x==null?$.d4():x).a
x=a6.a.c
v=x.Q
u=x.mo(v)
if(u.length===0)return E.a4A(C.aC,At.tz,a4,B.d(new D.e(a6.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4)
x=a6.a.c.pv(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nl(v),q=r.length,a5=a5.b.f,p=w.r,o=y.R,n=w.w,m=0;m<r.length;r.length===q||(0,B.H)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).nk(l)
j=a6.a.c
i=j.b.b
h=i===G.ao?"\u060c ":" \xb7 "
j=new D.e(i).aX(j.ho(v)[B.b5(l)-1])
j=B.a([new B.bQ(h+j,a4,a4,C.a2,a4,a4,a4,a4,a4,a4,new B.aD(!0,n,a4,a4,a4,a4,a4,C.aF,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaN(u),g=new B.mc(h,new A.lqQ(l));g.B();){f=h.gF().a
e=f[4]
d=a6.a.c.b.b
a0=D.aW(f[3],d)
d=new D.e(d).fN(f[5])
a1=new D.e(a6.a.c.b.b).fN(f[1])
a2=a6.a.c
a3=a2.b.b===G.ao?"\u060c ":" \xb7 "
i.push(new E.YY(new B.N(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.N(d+"\u2013"+a1+a3+a2.c5(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.Hr(new A.bmn(e,a4),a4),new B.N(new D.e(a6.a.c.b.b).aX(f[1]-f[5]),a4,a5.cD(p,Z.a5),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,a4))}s.push(E.nzV(B.h(i,C.k,a4,C.b,C.j,0,C.c),new B.N(a4,new B.bQ(k,j,a4,C.a2,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),l))}return E.nzJ(s,x,B6.dF,!0,new A.lqR(a6,v),y.k)},
oBH(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Hours logged",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",k="\u8a18\u9332\u3057\u305f\u6642\u9593",j="Erfasste Stunden",i=y.k,h=J.kz(7,i)
for(x=0;x<7;++x)h[x]=B.U(B.an(e),B.aw(e),B.aG(e)+x,0,0,0,0)
w=d.a.c.ho(e)
v=y.s
u=B.a([],v)
for(i=H.a_(h,0,i),t=J.P(i.a),i=i.b,s=new H.a0(t,i);s.B();){r=s.c
r=r>=0?new B.v(i+r,t.gF()):B.M(B.Z())
q=d.a.c.b.b
u.push(new D.e(q).gcs()[B.b5(r.b)-1]+" "+new D.e(q).aX(w[r.a]))}i=d.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
i=(i==null?C.w:i).Z(12)
t=d.a.c.b.b
s=new D.e(t).j(m,l,k,j)
t=C.d.aC(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=h[p]
u=d.a.c.b.b
v.push(u===G.ao?G.cd[B.b5(o)-1]:new D.e(u).gcs()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(m,l,k,j)
r=B.a([],y.c)
for(p=0;p<7;++p)r.push(w[p]/60)
u=B.a([new E.a4v(u,r)],y.P)
r=new D.e(d.a.c.b.b).j(m,l,k,j)
return B.J(n,n,n,new B.a6(!0,E.nzL(180*C.i.G(i/12,1,1.6),v,r,u),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,t)},
ls7(d){var x=0,w=B.ar(y.H),v,u,t
var $async$ls7=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.E)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mbd(new A.lst(u,d),new A.lsu(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$ls7)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n1V(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$ls7,w)},
lsT(d){return new A.lt4(d)},
oB4(d){return new A.lte(d)},
lwO(d){var x=0,w=B.ar(y.H),v
var $async$lwO=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.exr(new A.lxk(d),v,!0,y.y),$async$lwO)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fc(G.bj)}return B.ap(null,w)}})
return B.aq($async$lwO,w)},
nhV(d,e,f,g,h,i,j){var x=null,w=f.$1(i),v=B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=f.$1(i),t=d.c
t.toString
t=E.d8(t)
return B.J(x,!0,x,E.xF(x,new A.lqH(i,d,e,h,f,g,j),!1,x,v,B.d(u,x,x,x,x,x,x,x,x,x,(t==null?$.d4():t).b.w,x,x,x,x,x)),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,w)},
oBj(a0){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Fieldwork Studio",k="Sign out",j="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",i="Abmelden",h="Weekly target",g="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",f="Wochenziel",e=a0.a.c.b,d=a0.c
d.toString
d=E.d8(d)
x=(d==null?$.d4():d).a.at
d=a0.a.c
w=new D.e(d.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
d=d.cX("maya")
v=B.d(a0.a.c.cX("maya"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
u=a0.a.c.b.b
v=E.xF(new A.aTe(d,m),m,!1,B.d(new D.e(u).j(l,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",l),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v,m)
d=new D.e(u).j(k,j,"\u30ed\u30b0\u30a2\u30a6\u30c8",i)
t=B.b6(AX.rb,m,m,x,m,m,m,m,m,m,m,m,m,m)
u=B.d(new D.e(u).j(k,j,"\u30ed\u30b0\u30a2\u30a6\u30c8",i),m,m,m,m,m,m,m,m,m,B.dk(m,m,x,m,m,m,m,m,m,m,m,m,m,m,m,m,m,!0,m,m,m,m,m,m,m,m),m,m,m,m,m)
s=y.p
r=E.b4G(B.a([v,B.J(m,!0,m,E.xF(new A.Hr(t,m),A.oB4(a0),!1,m,u,m),!1,m,m,m,m,m,!0,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)],s),B.d(w,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
w=a0.a.c.b.b
d=new D.e(w).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
w=A.nhV(a0,new D.e(w).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(w).gCU(),new A.lvY(e),L.ix,e.a,y.h)
u=new D.e(a0.a.c.b.b).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=e.d
v=t==null?0:t
q=E.b4G(B.a([w,A.nhV(a0,u,new A.lvZ(a0),new A.lw_(e),Bb.xr,v,y.cb),A.nhV(a0,new D.e(a0.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lw0(),new A.lw2(e),G.i9,e.b,y.G)],s),B.d(d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
d=a0.a.c.b.b
v=B.d(new D.e(d).j(h,g,"\u9031\u306e\u76ee\u6a19\u6642\u9593",f),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
u=e.e
p=E.b4G(B.a([new A.aV4(B.Q(E.nzU(new A.lw3(a0),60,5,new A.lw4(e),new D.e(d).j(h,g,"\u9031\u306e\u76ee\u6a19\u6642\u9593",f),1,u/60),m,m),m)],s),v)
v=new A.lwF(a0,P.et())
u=a0.a.c.b.b
d=new D.e(u).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
o=E.b4G(B.a([E.xF(m,m,!1,m,B.d(new D.e(u).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v.$1(C.f9)),E.xF(m,m,!1,m,B.d(new D.e(a0.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v.$1(C.cT))],s),B.d(d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
d=a0.a.c.b.b
v=new D.e(d).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
n=E.b4G(B.a([E.xF(I.fq4,m,!1,m,B.d(new D.e(d).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),m,m,8,m,m,m,m,m,m,m,m,m,m,m,m),m)],s),B.d(v,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
v=B.d(new D.e(a0.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
return new A.HD(new H.a5(new A.lw5(r,p,n,q,o,a0),m),E.b4A(B.a([a0.giB()],s),m,v),m,!0,1136,m)},
ni5(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===G.ao?"\u060c ":" \xb7 "
return x},
oE9(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b4A(B.a([E.Z1(E.AH(B.b6(AM.ox,x,x,x,x,x,x,x,x,x,x,x,x,x),d.gip(),!1,x,w),w),new H.cp(d.giB(),d.z)],y.p),x,v)
return new A.HD(d.jR(new A.lNX(d)),v,x,!0,1136,x)},
oCN(d,e,f,g){var x=null,w=new A.lF5()
return B.h(B.a([w.$2(E.bFO(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),E.bFO(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1)),w.$3$level(B.iy(e.xf(),d.x,x,x),f.xf(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oDx(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj7()
v=B.aN(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lH0(j),v),v.l("b7.E"))
w=d.c
w.toString
w=E.d8(w)
t=(w==null?$.d4():w).a
w=d.c
w.toString
w=E.d8(w)
s=(w==null?$.d4():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gS()
q=(w==null?C.w:w).Z(1)
w=new A.lGx(d,j,s,x,t)
v=d.c
v.toString
v=B.S(v,C.z)
v=v==null?l:v.gS()
if(v==null)v=C.w
p=s.x
o=p.r
o.toString
o=v.Z(o)
v=C.i.G(q,1,1.35)
n=d.a
n=x?new D.e(n.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(n.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
m=y.p
p=F.C(B.a([new A.dI9(o*0.3,new A.c5w(x,10*v,AH.nz),l),new F.au(1,C.R,B.d(n,AI.m8,l,l,l,l,l,l,l,l,p.u(x?t.r:t.w),l,l,l,l,l),l)],m),C.di,l,C.b,C.j,8,C.aN,l)
v=d.a
if(x){v=v.c.b.b
v=D.aW(i.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
o=x?t.r:t.w
o=B.a([p,B.d(v,L.jh,l,l,l,l,l,l,l,l,s.e.u(o),l,l,l,l,l)],m)
if(x)o.push(B.d(d.a.c.c5(i.d)+A.ni5(d)+new D.e(d.a.c.b.b).os(j.a),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))
else{if(r!=null){v=r.a
v=v[1]===G.ld&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
o.push(B.d(new D.e(v.b.b).l4(r,v.cX(r.a[3])),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))}else if(u.length===0)o.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))}v=B.h(o,C.k,l,C.b,C.j,4,C.c)
p=d.a
if(k)k=w.$1(p.c.a.e.$0())
else{k=p.c.jv(C.eJ)
k=O.lm(new A.lH1(w),d.a.c.a.e.$0(),k,y.k)}return new H.a5(new A.lH2(d,u,new A.lHw(x,d,q,u),x,E.fsR(B.h(B.a([v,k],m),C.k,l,C.cU,C.j,8,C.c),AG.lc)),L.iN)},
oDT(d){var x=$.dn(),w=B.U(B.an(x),B.aw(x),B.aG(x)+(1-B.b5(x)),0,0,0,0)
return new H.a5(new A.lJQ(d,d.a.c.jc(w),d.a.c.ho(w)),null)},
oDb(d,e){var x,w,v,u,t,s,r,q=null,p=d.a.c,o=p.z.a[4]
o=o==null?q:o.b
x=e.a
w=p.c5(e.d)
v=D.aW(e.b,d.a.c.b.b)
p=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.d8(t)
t=B.dk(q,q,(t==null?$.d4():t).a.w,q,C.kj,q,q,q,q,q,q,q,q,q,q,q,q,!0,q,q,q,q,q,q,q,q)}else t=q
t=B.d(v,q,q,q,q,q,q,q,q,q,t,q,q,q,q,q)
s=B.d(w,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
r=E.nbO(q,q,C.n,u)
o=o===x?B.J(q,q,q,I.fpZ,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q):q
return new B.cV(B.J(q,q,u,E.xF(new B.a6(!0,new A.Hr(r,new H.ax("today-plan-lead-"+x,p)),q),new A.lFq(d,e),!1,s,t,o),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),new H.ax("plan-"+x,p))},
oKf(d){var x,w=C.A.lt(C.A.c8(d),B.f_("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.mj(new B.nW(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.mj(new B.nW(C.d.gb5(w)).gai(0))},
mZ3(d){var x=0,w=B.ar(y.l),v
var $async$mZ3=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o2Q(),$async$mZ3)
case 3:v=new A.bRt(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mZ3,w)},
c_N:function c_N(d,e,f){this.c=d
this.d=e
this.a=f},
c0j:function c0j(){var _=this
_.e=_.d=$
_.c=_.a=null},
iEv:function iEv(d){this.a=d},
iEx:function iEx(d){this.a=d},
iF6:function iF6(d){this.a=d},
iF7:function iF7(d){this.a=d},
iKt:function iKt(d,e){this.a=d
this.b=e},
iJQ:function iJQ(d,e,f){this.a=d
this.b=e
this.c=f},
iGo:function iGo(d){this.a=d},
iGd:function iGd(d){this.a=d},
iGe:function iGe(d,e){this.a=d
this.b=e},
iGf:function iGf(d,e){this.a=d
this.b=e},
iGn:function iGn(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iFH:function iFH(d,e){this.a=d
this.b=e},
iFI:function iFI(d,e){this.a=d
this.b=e},
iGh:function iGh(d,e){this.a=d
this.b=e},
iGi:function iGi(d,e){this.a=d
this.b=e},
iGj:function iGj(d,e){this.a=d
this.b=e},
iGk:function iGk(d,e){this.a=d
this.b=e},
iGl:function iGl(d,e){this.a=d
this.b=e},
iGm:function iGm(d){this.a=d},
aV4:function aV4(d,e){this.c=d
this.a=e},
dma:function dma(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ihu:function ihu(d){this.a=d},
kfN:function kfN(d){this.a=d},
dxk:function dxk(d,e){this.c=d
this.a=e},
V4:function V4(d,e,f){this.dw$=d
this.ae$=e
this.a=f},
ccA:function ccA(d,e,f,g,h){var _=this
_.cr$=d
_.a1$=e
_.bu$=f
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
k9p:function k9p(d){this.a=d},
k9u:function k9u(d){this.a=d},
k9s:function k9s(d){this.a=d},
k9t:function k9t(d){this.a=d},
k9r:function k9r(d){this.a=d},
k9q:function k9q(d){this.a=d},
llL:function llL(d){this.a=d},
llK:function llK(d){this.a=d},
llA:function llA(d){this.a=d},
lll:function lll(d){this.a=d},
ll6:function ll6(d){this.a=d},
lki:function lki(d){this.a=d},
lkh:function lkh(d,e){this.a=d
this.b=e},
lkf:function lkf(){},
lke:function lke(d,e){this.a=d
this.b=e},
ljH:function ljH(d,e){this.a=d
this.b=e},
lkg:function lkg(d){this.a=d},
lf2:function lf2(d){this.a=d},
lgv:function lgv(){},
lhR:function lhR(){},
lhW:function lhW(d){this.a=d},
liF:function liF(d){this.a=d},
lhd:function lhd(d){this.a=d},
liG:function liG(d){this.a=d},
liH:function liH(d){this.a=d},
lhc:function lhc(){},
liJ:function liJ(d,e){this.a=d
this.b=e},
lhb:function lhb(d){this.a=d},
liK:function liK(d,e){this.a=d
this.b=e},
lha:function lha(d){this.a=d},
liL:function liL(d){this.a=d},
liM:function liM(d,e){this.a=d
this.b=e},
l8S:function l8S(d,e){this.a=d
this.b=e},
l8O:function l8O(d){this.a=d},
l9o:function l9o(d,e){this.a=d
this.b=e},
l9p:function l9p(d,e,f){this.a=d
this.b=e
this.c=f},
l94:function l94(d,e,f){this.a=d
this.b=e
this.c=f},
l9q:function l9q(d,e){this.a=d
this.b=e},
l8c:function l8c(d){this.a=d},
l8d:function l8d(){},
l8e:function l8e(d,e,f){this.a=d
this.b=e
this.c=f},
l80:function l80(d,e,f){this.a=d
this.b=e
this.c=f},
l8f:function l8f(d,e){this.a=d
this.b=e},
l8g:function l8g(d,e){this.a=d
this.b=e},
la4:function la4(d){this.a=d},
lgg:function lgg(d,e){this.a=d
this.b=e},
lg4:function lg4(d,e){this.a=d
this.b=e},
lfF:function lfF(d){this.a=d},
lfw:function lfw(d,e){this.a=d
this.b=e},
lfG:function lfG(d,e,f){this.a=d
this.b=e
this.c=f},
leJ:function leJ(d){this.a=d},
ld6:function ld6(d,e){this.a=d
this.b=e},
lcF:function lcF(d,e){this.a=d
this.b=e},
lce:function lce(d,e,f){this.a=d
this.b=e
this.c=f},
lbw:function lbw(d,e){this.a=d
this.b=e},
laN:function laN(d,e){this.a=d
this.b=e},
lbx:function lbx(d,e){this.a=d
this.b=e},
laM:function laM(d,e){this.a=d
this.b=e},
lby:function lby(d,e){this.a=d
this.b=e},
laL:function laL(d,e){this.a=d
this.b=e},
lbA:function lbA(d,e){this.a=d
this.b=e},
laK:function laK(d,e){this.a=d
this.b=e},
ld5:function ld5(d,e){this.a=d
this.b=e},
lcG:function lcG(d,e){this.a=d
this.b=e},
lcH:function lcH(d,e,f){this.a=d
this.b=e
this.c=f},
lcf:function lcf(d){this.a=d},
m3O:function m3O(d){this.a=d},
mbQ:function mbQ(d){this.a=d},
mbP:function mbP(d,e){this.a=d
this.b=e},
mbR:function mbR(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mbk:function mbk(d,e){this.a=d
this.b=e},
mbl:function mbl(d){this.a=d},
m4d:function m4d(d,e,f){this.a=d
this.b=e
this.c=f},
lxY:function lxY(d){this.a=d},
lxZ:function lxZ(d,e,f){this.a=d
this.b=e
this.c=f},
lxF:function lxF(d,e,f){this.a=d
this.b=e
this.c=f},
lrv:function lrv(d){this.a=d},
lrw:function lrw(d,e){this.a=d
this.b=e},
lrx:function lrx(d){this.a=d},
lqR:function lqR(d,e){this.a=d
this.b=e},
lqQ:function lqQ(d){this.a=d},
lt4:function lt4(d){this.a=d},
lsu:function lsu(d,e){this.a=d
this.b=e},
lst:function lst(d,e){this.a=d
this.b=e},
lsj:function lsj(d,e){this.a=d
this.b=e},
lte:function lte(d){this.a=d},
lxk:function lxk(d){this.a=d},
lwX:function lwX(d){this.a=d},
lwY:function lwY(d){this.a=d},
lqH:function lqH(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lqq:function lqq(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lq9:function lq9(d,e){this.a=d
this.b=e},
lqA:function lqA(d,e,f){this.a=d
this.b=e
this.c=f},
lqa:function lqa(d,e){this.a=d
this.b=e},
lvY:function lvY(d){this.a=d},
ltP:function ltP(d,e){this.a=d
this.b=e},
lvZ:function lvZ(d){this.a=d},
lw_:function lw_(d){this.a=d},
ltO:function ltO(d,e){this.a=d
this.b=e},
lw0:function lw0(){},
lw2:function lw2(d){this.a=d},
ltN:function ltN(d,e){this.a=d
this.b=e},
lw3:function lw3(d){this.a=d},
lw4:function lw4(d){this.a=d},
ltM:function ltM(d,e){this.a=d
this.b=e},
lwF:function lwF(d,e){this.a=d
this.b=e},
lw5:function lw5(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aVl:function aVl(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c9m:function c9m(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jGl:function jGl(d){this.a=d},
jGc:function jGc(d,e){this.a=d
this.b=e},
aU1:function aU1(d,e){this.c=d
this.a=e},
c0y:function c0y(){this.d=$
this.c=this.a=null},
iNe:function iNe(d){this.a=d},
iMM:function iMM(d){this.a=d},
iMh:function iMh(d,e){this.a=d
this.b=e},
iMN:function iMN(d){this.a=d},
iMg:function iMg(d,e){this.a=d
this.b=e},
iMO:function iMO(d){this.a=d},
iMf:function iMf(d,e){this.a=d
this.b=e},
lNX:function lNX(d){this.a=d},
lMU:function lMU(d){this.a=d},
lLQ:function lLQ(d){this.a=d},
lLR:function lLR(d,e){this.a=d
this.b=e},
lLS:function lLS(d,e){this.a=d
this.b=e},
lKT:function lKT(){},
lKU:function lKU(d){this.a=d},
lLT:function lLT(d){this.a=d},
lLU:function lLU(d,e){this.a=d
this.b=e},
lLV:function lLV(d){this.a=d},
lKS:function lKS(d){this.a=d},
lLW:function lLW(d){this.a=d},
lLX:function lLX(d,e){this.a=d
this.b=e},
lKR:function lKR(d,e){this.a=d
this.b=e},
lLZ:function lLZ(d,e){this.a=d
this.b=e},
lM_:function lM_(d,e){this.a=d
this.b=e},
lKP:function lKP(d){this.a=d},
lKQ:function lKQ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lNl:function lNl(){},
lF5:function lF5(){},
lH0:function lH0(d){this.a=d},
lHw:function lHw(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lI7:function lI7(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHV:function lHV(d){this.a=d},
lHW:function lHW(d,e){this.a=d
this.b=e},
lGx:function lGx(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lH1:function lH1(d){this.a=d},
lH2:function lH2(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJQ:function lJQ(d,e,f){this.a=d
this.b=e
this.c=f},
lJG:function lJG(d){this.a=d},
lJH:function lJH(d){this.a=d},
lFq:function lFq(d,e){this.a=d
this.b=e},
Hr:function Hr(d,e){this.c=d
this.a=e},
bmn:function bmn(d,e){this.c=d
this.a=e},
jN9:function jN9(d){this.a=d},
dI9:function dI9(d,e,f){this.e=d
this.c=e
this.a=f},
dYJ:function dYJ(d,e,f,g){var _=this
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
c5w:function c5w(d,e,f){this.c=d
this.d=e
this.a=f},
chT:function chT(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
VO:function VO(d,e,f){this.c=d
this.d=e
this.a=f},
kts:function kts(d){this.a=d},
eoT:function eoT(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lUP:function lUP(){},
drA:function drA(d,e,f){this.c=d
this.d=e
this.a=f},
ixq:function ixq(d){this.a=d},
brs:function brs(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m_N:function m_N(){},
m_s:function m_s(d){this.a=d},
lZS:function lZS(d){this.a=d},
lZT:function lZT(d){this.a=d},
lZU:function lZU(d){this.a=d},
m0q:function m0q(d,e){this.a=d
this.b=e},
lZ3:function lZ3(d){this.a=d},
lYq:function lYq(d){this.a=d},
lYs:function lYs(d){this.a=d},
lYr:function lYr(d){this.a=d},
HD:function HD(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
e4p:function e4p(d){this.d=d
this.c=this.a=null},
ksk:function ksk(d){this.a=d},
ee5:function ee5(d){this.a=d},
aTe:function aTe(d,e){this.d=d
this.a=e},
bRt:function bRt(d,e){this.c=d
this.a=e},
edX:function edX(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kOk:function kOk(d){this.a=d},
kOj:function kOj(d,e){this.a=d
this.b=e},
kOi:function kOi(d){this.a=d},
kOh:function kOh(d){this.a=d},
cmq:function cmq(d,e){this.c=d
this.a=e},
esZ:function esZ(){},
et_:function et_(){},
fvz(d,e,f,g,h,i,j){return new E.Sy(g,j,d,i,!0,e,f,null,null,h,null)},
o3N(d){return B.a([d.e,d.f,d.c],y.d)}},I,E,K,Ay,Az,A6,D,O,AA,L,AB,P,A_,AC,G,AD,Q,A7,AE,A8,A0,AF,AG,AH,AI,A9,AJ,R,AK,X,U,AL,AM,AN,AO,AP,Y,Aa,AQ,AR,N,F,M,AS,AT,AU,AV,AW,AX,AY,AZ,B_,B0,B1,B2,B3,Ab,A1,B4,B5,B6,B7,B8,A2,Ac,A3,B9,Ad,Ba,Bb,Bc
J=c[1]
B=c[0]
C=c[2]
Ae=c[1050]
Af=c[1052]
Ag=c[1053]
Ah=c[1054]
Ai=c[1055]
Aj=c[557]
Z=c[371]
Ak=c[1116]
Al=c[1064]
V=c[614]
H=c[361]
A4=c[1063]
Am=c[1071]
W=c[1068]
An=c[1074]
Ao=c[1069]
Ap=c[1060]
Aq=c[1075]
Ar=c[408]
A5=c[792]
As=c[1066]
At=c[1077]
Au=c[456]
S=c[360]
Av=c[1085]
Aw=c[1025]
T=c[419]
Ax=c[738]
A=a.updateHolder(c[42],A)
I=c[1115]
E=c[69]
K=c[783]
Ay=c[916]
Az=c[1117]
A6=c[354]
D=c[245]
O=c[240]
AA=c[185]
L=c[989]
AB=c[325]
P=c[192]
A_=c[279]
AC=c[221]
G=c[986]
AD=c[352]
Q=c[220]
A7=c[992]
AE=c[991]
A8=c[178]
A0=c[210]
AF=c[355]
AG=c[1021]
AH=c[1018]
AI=c[1019]
A9=c[1020]
AJ=c[749]
R=c[347]
AK=c[997]
X=c[329]
U=c[372]
AL=c[455]
AM=c[1017]
AN=c[995]
AO=c[1042]
AP=c[254]
Y=c[263]
Aa=c[308]
AQ=c[1009]
AR=c[209]
N=c[364]
F=c[359]
M=c[381]
AS=c[275]
AT=c[236]
AU=c[1013]
AV=c[1014]
AW=c[228]
AX=c[1086]
AY=c[201]
AZ=c[1006]
B_=c[319]
B0=c[1030]
B1=c[1022]
B2=c[1023]
B3=c[1035]
Ab=c[272]
A1=c[608]
B4=c[1028]
B5=c[264]
B6=c[637]
B7=c[864]
B8=c[1037]
A2=c[1038]
Ac=c[1041]
A3=c[1039]
B9=c[1040]
Ad=c[218]
Ba=c[163]
Bb=c[1044]
Bc=c[173]
A.c_N.prototype={
p(){return new A.c0j()}}
A.c0j.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cD(new B.dE(w,C.cK,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cD(new B.dE(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.gee(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.R()},
ciC(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jF(u.d).length===0)return E.a4A(C.aC,Ap.xd,v,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),v)
u=w.c
u.toString
x=E.d8(u)
if(x==null)x=$.d4()
u=w.a
return new O.qK(u.c.a.c,u.d,new A.iEv(x),new A.iEx(w),L.lu,v)},
ciD(){return new AR.t8(new A.iF6(this),new A.iF7(this),null)},
ce(){var x=0,w=B.ar(y.H),v=this
var $async$ce=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cG(),$async$ce)
case 2:if(e&&v.c!=null)v.a.c.a.c.fg(null)
return B.ap(null,w)}})
return B.aq($async$ce,w)},
h(d){return new B.bw(new A.iKt(this,d),null,this.a.c.a.c,null)}}
A.aV4.prototype={
h(d){return new B.n(C.dD,this.c,null)}}
A.dma.prototype={
h(d){var x,w,v=null,u=E.d8(d)
if(u==null)u=$.d4()
x=this.c
w=this.d
return F.C(B.a([F.R(new B.a6(!0,B.d(x,v,v,v,v,v,v,v,v,v,u.b.f.u(u.a.r),v,v,v,v,v),v),1),E.nbZ(!0,v,v,new A.ihu(this),x,new R.ew(C.q.ct(w,60),C.q.a5(w,60),0))],y.p),C.h,v,C.b,C.j,12,v,v)}}
A.dxk.prototype={
aK(d){var x=new A.ccA(0,null,null,new B.be(),B.aT())
x.aI()
return x}}
A.V4.prototype={}
A.ccA.prototype={
eR(d){if(!(d.b instanceof A.V4))d.b=new A.V4(null,null,C.J)},
avz(d){return C.d.aM(this.h2(),0,new A.k9p(d))},
b1(d){return C.d.aM(this.h2(),0,new A.k9u(d))},
aV(d){return C.d.aM(this.h2(),0,new A.k9s(d))},
aT(d){return this.avz(new A.k9t(d))},
aZ(d){return this.avz(new A.k9r(d))},
cf(d){var x=d.b
return d.aG(new B.E(x,this.avz(new A.k9q(B.dp(null,x)))))},
bB(){var x,w,v,u,t,s,r,q,p=this,o=y.g,n=o.a(B.O.prototype.ga6.call(p)).b,m=p.h2()
for(x=H.a_(m,0,y.x),w=J.P(x.a),x=x.b,v=new H.a0(w,x),u=y.L,t=0;v.B();){s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
r=s.b
r.bo(new B.D(n,n,s.a===m.length-1?Math.max(0,o.a(B.O.prototype.ga6.call(p)).c-t):0,1/0),!0)
q=r.b
q.toString
u.a(q).a=new B.p(0,t)
q=r.fy
t+=(q==null?B.M(B.cC("RenderBox was not laid out: "+B.b_(r).N(0)+"#"+B.dc(r))):q).b}p.fy=o.a(B.O.prototype.ga6.call(p)).aG(new B.E(n,t))},
cM(d,e){return this.i0(d,e)},
J(d,e){return this.hO(d,e)}}
A.aVl.prototype={
p(){return new A.c9m(this.$ti.l("c9m<1>"))}}
A.c9m.prototype={
h(d){var x,w,v,u,t,s,r=this,q=r.a.c,p=r.$ti,o=B.a([],p.l("o<Z0<1>>"))
for(x=r.a.d,w=x.length,v=p.l("Z0<1>"),u=0;u<w;++u){t=x[u]
o.push(new E.Z0(t,r.a.e.$1(t),v))}s=r.d
if(s===$)s=r.d=r.a.f
return B.h(B.a([E.nAa(s,new A.jGl(r),o,q,p.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aU1.prototype={
p(){return new A.c0y()}}
A.c0y.prototype={
gc1(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dn()
v=O.uj(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc1()
x.k1$=$.a4()
x.id$=0
this.R()},
h(d){return new B.bw(new A.iNe(this),null,this.gc1(),null)}}
A.Hr.prototype={
h(d){return B.b9(B.Q(B.bs(this.c,B8.Le),null,null),24,null)}}
A.bmn.prototype={
h(d){var x,w,v,u,t=null,s=E.d8(d)
if(s==null)s=$.d4()
x=C.q.a5(C.d.ei(G.bh,new A.jN9(this)),3)
w=B.b3(x===0?999:1.5)
v=x===2
u=new B.ad(new B.ai(s.a.e,t,t,w,t,t,t,C.V),C.S,B.b9(t,v?7:8,t),t)
return B.b9(B.Q(v?A6.n4(0.785398,u):u,t,t),14,t)}}
A.dI9.prototype={
aK(d){var x=new A.dYJ(this.e,null,new B.be(),B.aT())
x.aI()
x.sbp(null)
return x},
b_(d,e){var x=this.e
e.scEe(x)
return x}}
A.dYJ.prototype={
scEe(d){if(d===this.A)return
this.A=d
this.ag()},
ib(d){return this.gL().b/2+this.A},
hn(d,e){return this.a3(C.aE,d,this.gc6()).b/2+this.A}}
A.c5w.prototype={
h(d){var x,w,v,u,t=null,s=E.d8(d)
if(s==null)s=$.d4()
x=this.c
w=x?K.C8:K.r5
v=x?A1.fN:C.n
u=x?K.tw:t
x=x?K.tw:t
x=E.a4x(w,v,s.a,s.c,t,x).cux(0,0)
return E.fX(t,!1,B.b9(t,this.d,t),t,w,x,999,!1,v,u)}}
A.chT.prototype={
h(d){var x=null
return A.fvz(x,x,x,this.c,this.e,x,this.d)}}
A.VO.prototype={
xg(d){var x=d?this.a:null
return new B.aI(new A.kts(this),x)},
xf(){return this.xg(!0)},
h(d){var x=null
return B.h(B.a([E.bFO(B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),this.xg(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.eoT.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.d8(a9)
if(a8==null)a8=$.d4()
x=a8.a
w=$.dn()
v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.lUP())
s=t<=0?60:C.i.a2(R.Tu(1,!0,t/60,0,0,2).d*60)
r=this.c
q=a8.b.z
p=x.w
o=B.d(r.aX(s),a7,a7,a7,a7,a7,a7,a7,a7,a7,q.cD(p,Z.a5),a7,a7,a7,a7,a7)
n=y.p
m=B.a([],n)
for(u=H.a_(u,0,y.bL),l=J.P(u.a),u=u.b,k=new H.a0(l,u),j=y.O,i=this.e,h=x.r,g=r.a===G.ao,f=w.a,e=w.b,w=w.c;k.B();){d=k.c
d=d>=0?new B.v(u+d,l.gF()):B.M(B.Z())
a0=d.a
a1=d.b
d=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
d=r.gcs()[B.b5(d)-1]
a2=r.aX(a1)
a3=""+a0
a4=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a5=(g?G.cd[B.b5(a5)-1]:r.gcs()[B.b5(a5)-1])[0]}else{a5=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a5=g?G.cd[B.b5(a5)-1]:r.gcs()[B.b5(a5)-1]}a6=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a3=B.h(B.a([new F.bn(1,C.a8,new A.drA(a1/s,a4,new H.ax("today-day-slot-"+a3,j)),a7),new B.N(a5,a7,q.u(a6.a===f&&a6.b===e&&a6.c===w?h:p),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new H.ax("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new F.bn(1,C.a8,new B.di(new B.fZ(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.fsR(B.h(B.a([o,F.R(F.C(m,C.k,A2.AJ,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),L.iO)}}
A.drA.prototype={
h(d){var x=null
return B.Q(new B.u(14,x,new H.a5(new A.ixq(this),x),x),x,x)}}
A.brs.prototype={
gfh(){var x=this.d
return x===$?this.d=AA.zK(new A.m_N()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.R()},
cG(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cG=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghU())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.exr(new A.m_s(r),p,!1,y.y),$async$cG)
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
return B.aq($async$cG,w)},
bw(d){return this.bmm(d)},
bmm(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bw=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cG(),$async$bw)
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
dt(d){return this.cH1(d)},
cH1(d){var x=0,w=B.ar(y.H),v=this,u,t
var $async$dt=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cG(),$async$dt)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fg(d)
return B.ap(null,w)}})
return B.aq($async$dt,w)},
hj(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===G.d7){v=v.as
v=(v==null?w:v.ghU())===!0&&x.a.c.jy()}else v=u
else v=u
else v=u
if(v){AC.wr()
v=x.gfh()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.n1V(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
ed(){var x=0,w=B.ar(y.H),v=this,u
var $async$ed=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bw(G.bj),$async$ed)
case 2:if(v.c!=null&&v.a.c.r===G.bj){u=v.a.c
u.fc(G.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ed,w)},
i6(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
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
v.push(new E.Of([s.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),s.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),s.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),s.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][r],new A.m0q(p,t),C.ap,o,new B.c4(A4.rr[r],o,o,o,o,o,o,o,o,o,o,o,o,o)))}v.push(new E.Of(new D.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.lsT(p),C.ap,o,T.el))
v.push(new E.Of(new D.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p.gip(),C.ap,o,B2.C9))
s=p.a.c
if(s.as!=null){s=new D.e(s.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
r=p.c
r.toString
q=P.et()
v.push(new E.Of(s,p.gia(),C.ap,A_.ie(r,new B.cH(C.cT,!P.et(),!1,!1,q,C.aO),!0),I.dDC))}E.exq(x,v,n,w)},
giB(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.aa,y.w).w
x=u.gkS()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Z1(E.AH(B.b6(V.h4,t,t,t,t,t,t,t,t,t,t,t,t,t),x,!1,t,r),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.et()
v=r+"  "+A_.ie(w,new B.cH(C.f9,!P.et(),!1,!1,v,C.aO),!0)
v=E.Z1(E.AH(B.b6(AE.r7,t,t,t,t,t,t,t,t,t,t,t,t,t),x,!1,t,v),v)
r=v}return r},
jR(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.a4A(B.a([E.kP(B.d(R.T(v).ghR(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B1.v9,!1,t,s.gdV())],y.p),I.dDR,x,w,K.r6)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.cDx)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bw(new A.lZ3(this),null,this.a.c,null)}}
A.HD.prototype={
p(){return new A.e4p(new B.fx(0,!0,null,null,null,B.a([],y.F),$.a4()))}}
A.e4p.prototype={
m(){this.d.m()
this.R()},
h(d){var x,w,v,u,t=this,s=null,r=B.a2(d,C.aa,y.w).w.a.a<600?16:24,q=new A.ksk(t),p=t.a,o=p.f
p=p.c
if(o){o=t.d
x=E.nAc(F.a3(q.$1(p),C.m,o,C.u,s,s,new B.K(r,r,r,96),s,s,s,!1,C.x),o)}else x=new B.n(new B.K(r,r,r,0),q.$1(p),s)
p=t.a.d
o=y.p
w=B.a([],o)
v=t.a.d
if(v!=null)w.push(v)
w.push(F.R(x,1))
u=t.a.e
if(u!=null)w.push(new R.ot(s,B.h(B.a([I.aB1,new B.n(new B.K(r,12,r,12),q.$1(u),s)],o),C.k,s,C.b,C.j,0,C.c),s))
return H.eq(!0,B.h(w,C.k,s,C.b,C.j,0,C.c),!0,!1,C.H,!0,p==null)}}
A.ee5.prototype={
h(d){var x=null,w=E.d8(d)
if(w==null)w=$.d4()
return B.J(x,x,x,F.C(B.a([E.fX(x,!1,B.b9(B.Q(B.b6(AZ.r8,x,x,w.a.r,x,x,x,x,x,x,x,18,x,x),x,x),36,x),x,K.lk,x,999,!1,A1.fN,x),new F.au(1,C.R,B.d("Stint",x,x,x,x,x,x,x,x,x,w.b.d,x,x,x,x,x),x)],y.p),C.h,x,C.b,C.j,12,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,"Stint",x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)}}
A.aTe.prototype={
h(d){return new B.a6(!0,E.nbN(A.oKf(this.d),null,36,null),null)}}
A.bRt.prototype={
p(){return new A.edX(new B.al(null,y.t))}}
A.edX.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oK()
w=O.uz(x,v.a.c,$.oav())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.R()},
h(d){return new B.bw(new A.kOk(this),null,this.gfw().b,null)}}
A.cmq.prototype={
p(){var x=null,w=y.D
return new A.brs(new F.cD(M.bw,$.a4()),new B.al(x,y.j),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.esZ.prototype={
aU(d){var x,w,v
this.dN(d)
x=this.a1$
for(w=y.L;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ae$}},
aw(){var x,w,v
this.dO()
x=this.a1$
for(w=y.L;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.et_.prototype={}
var z=a.updateTypes(["~(k0)","YY()","YW(c)","r(r)","A(ha)","eI(c,D)","a5()","~(ew?)","~()","bX<~>()","kb<l>(c,D)","Z_<~>(b(c))","HD(c)","a5(c,b?)","b4Q()","cp(c,x)","a4y(c,W<x>)","YX(c,cm)","zG<~>(fD)","au3(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","fg(c)","~(el)","~(ek)","hv(c,D)","hv(c)","ho(c,b?)","~(en)","aU1(c)","~(eS)","l(ef)","~(ef)","l(r,ff)","b8(c,cD,~()?)","VO(c,iF<aX>)","r0(c)","r0(c,D)","ka<a8?>(c,b?)","a4B(b)","au2(c,b?)","b4T(c,cm)"])
A.iEv.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.z.u(w.a.w),C.a1,x,x,x,x)},
$S:59}
A.iEx.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?N.cf:N.f_
x=v.cX(x)
v=t[0]
return E.okT(null,e.c,x,w,t[3],u,v)},
$S:z+19}
A.iF6.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mn(x.d,d)},
$S:1}
A.iF7.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a,s=t.a.c.a.c.b.b
return F.C(B.a([F.R(E.Ok(C.ap,!1,e,!0,x,x,x,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,x,x,!1,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x),1),E.AH(Aw.qc,f,!1,x,new D.e(t.a.c.a.c.b.b).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+32}
A.iKt.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bw(new A.iJQ(x,v,this.b),null,v,null)},
$S:12}
A.iJQ.prototype={
$2(b1,b2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Task details",g="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",f="Estimate (minutes)",e="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",d="Sch\xe4tzung (Minuten)",a0="Priority",a1="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a2="Priorit\xe4t",a3=this.a,a4=this.b,a5=a3.a.c.a.c.jF(a4.b.a),a6=a3.a.c.a.c.x===G.h8,a7=B.a2(b1,C.aa,y.w).w,a8=a4.b,a9=a4.c?a4.jl(new D.e(a3.a.c.a.c.b.b)):C.dE,b0=B.d(new D.e(a3.a.c.a.c.b.b).j(h,g,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
b0=E.b4A(C.aC,E.AH(Aq.G2,a3.giv(),!1,i,R.T(b1).gdv()),b0)
if(a6)a7=a3.ciD()
else{a7=a7.a.a<600?1/0:i
x=a3.a.c.c
x.toString
w=P.et()
w=A_.ie(x,new B.cH(C.cT,!P.et(),!1,!1,w,C.aO),!0)
x=a4.ghU()?a3.a.c.gia():i
w=new B.a7(C.aK,i,i,new B.u(a7,i,E.Z1(E.BR(!1,B.d(new D.e(a3.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),As.pk,!1,i,x),w),i),i)
a7=w}x=new D.e(a3.a.c.a.c.b.b).j(h,g,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
w=B.S(this.c,C.z)
w=w==null?i:w.gS()
w=(w==null?C.w:w).Z(1)
v=a3.a.c.a.c
u=v.x
v=v.b.b
t=y.p
v=B.a([E.nbX(w>1.4,new A.iGd(a3),u.a,x,B.a([B.d(new D.e(v).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),B.d(new D.e(v).pL(a5.length),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)],t))],t)
if(a6)v.push(a3.ciC())
else{x=E.cKY(i,B.d(a8.a,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i)
w=new D.e(a3.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
w=E.Ok(C.ap,!1,a3.gee(),!0,a9.v(0,"title"),i,i,i,i,i,w,i,1,i,!1,new A.iGe(a3,a4),i,i,i,!1,i,i,i,i,i)
u=new D.e(a3.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
u=E.Ok(C.ap,!1,a3.giP(),!0,i,i,i,i,i,i,u,i,7,3,!1,new A.iGf(a3,a4),i,i,i,!1,i,i,i,i,i)
s=new D.e(a3.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.U(2020,1,1,0,0,0,0)
q=B.U(2040,12,31,0,0,0,0)
q=E.nzS(a9.v(0,"due"),r,s,q,a4.gqJ(),a8.f)
s=new D.e(a3.a.c.a.c.b.b).j(f,e,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",d)
r=a9.v(0,"estimate")
p=C.q.G(a8.r,5,480)
o=a3.a.c.a.c.b.b
p=E.nA5(r,s,480,5,new A.iGh(a4,a8),new D.e(o).j(f,e,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",d),5,p)
s=new D.e(o).j(a0,a1,"\u512a\u5148\u5ea6",a2)
o=new D.e(o).j(a0,a1,"\u512a\u5148\u5ea6",a2)
r=B.a([],y.i)
for(n=y.W,m=0;m<3;++m){l=L.j5[m]
k=new D.e(a3.a.c.a.c.b.b)
r.push(new E.Ir(l,[k.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),k.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),k.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][l.a],i,n))}s=E.EA(E.nAe(new A.iGi(a4,a8),r,o,a8.w,y.J),i,!0,i,i,i,s,!1,!1)
r=new D.e(a3.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
o=B.a([],t)
for(n=a8.x.a,m=0;m<3;++m){j=G.hR[m]
k=new D.e(a3.a.c.a.c.b.b)
o.push(new E.bFr(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][j.a],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,n.k(0,j),new A.iGj(a4,j),i,i))}r=E.EA(new B.a7(C.F,i,i,Aa.i3(o,M.av,8,8),i),i,!0,i,i,i,r,!1,!1)
o=a3.a.c.a.c.b.b
n=a8.z
o=B.a([new A.aV4(E.nzN(!1,B.d(new D.e(o).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new A.iGk(a4,a8),a8.y),i),new A.aV4(E.nAh(B.d(new D.e(o).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new A.iGl(a4,a8),n),i)],t)
if(n)o.push(new A.aV4(new A.dma(new D.e(a3.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a8.Q,new A.iGm(a4),i),i))
C.d.D(v,B.a([new B.a7(C.F,i,i,x,i),w,u,new H.a5(new A.iGn(a3,a8,a9,a4),i),q,new B.a7(C.F,i,i,new B.u(220,i,p,i),i),s,r,E.b4G(o,i)],t))}return F.pL(!1,new A.HD(B.h(v,C.k,i,C.b,C.j,24,C.c),b0,a7,!0,720,i),new A.iGo(a3),y.X)},
$S:z+36}
A.iGo.prototype={
$2(d,e){if(!d)this.a.ce()},
$S:86}
A.iGd.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B4.lo[d]
x.W()
return null},
$S:2}
A.iGe.prototype={
$1(d){return this.b.oX(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGf.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGn.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gS()
w=(x==null?C.w:x).Z(1)<1.5}else w=!1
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
q=E.nbP(x.a.c.a.c.gkW(),s,l,v,new A.iFH(o,u),q,u.d,n)
v=x.a.c.a.c.b.b
s=new D.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new D.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=t.v(0,"assignee")
r=B.a([],r)
for(p=0;p<5;++p)r.push(G.bS[p].a)
return F.bc(M.L,B.a([new B.u(k,l,q,l),new B.u(k,l,E.nbP(x.a.c.a.c.gkT(),t,v,s,new A.iFI(o,u),r,u.e,n),l)],y.p),M.av,C.y,M.L,24,16,l)},
$S:z+5}
A.iFH.prototype={
$1(d){var x=this.a
x.b=this.b.oH(d)
x.W()
return null},
$S:1}
A.iFI.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iGh.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oD(C.i.a2(d))
x.W()}},
$S:91}
A.iGi.prototype={
$1(d){var x=this.a
x.b=this.b.oG(d)
x.W()
return null},
$S:z+26}
A.iGj.prototype={
$1(d){return this.a.na(this.b)},
$S:3}
A.iGk.prototype={
$1(d){var x=this.a
x.b=this.b.n2(d===!0)
x.W()
return null},
$S:23}
A.iGl.prototype={
$1(d){var x=this.a
x.b=this.b.ni(d)
x.W()
return null},
$S:3}
A.iGm.prototype={
$1(d){var x=this.a
x.b=x.b.oI(d)
x.W()
return null},
$S:2}
A.ihu.prototype={
$1(d){if(d!=null)this.a.e.$1(d.a*60+d.b)},
$S:z+7}
A.kfN.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a2(d*60))},
$S:4}
A.k9p.prototype={
$2(d,e){return d+this.a.$1(e)},
$S:28}
A.k9u.prototype={
$2(d,e){return Math.max(d,e.a3(C.aZ,this.a,e.gb8()))},
$S:28}
A.k9s.prototype={
$2(d,e){return Math.max(d,e.a3(C.aw,this.a,e.gaF()))},
$S:28}
A.k9t.prototype={
$1(d){return d.a3(C.bc,this.a,d.gbf())},
$S:30}
A.k9r.prototype={
$1(d){return d.a3(C.ba,this.a,d.gbb())},
$S:30}
A.k9q.prototype={
$1(d){return d.a3(C.aE,this.a,d.gc6()).b},
$S:30}
A.llL.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iS()},
$S:96}
A.llK.prototype={
$1(d){return A6.zH(new A.llA(this.a),C.ac,null,C.ac,y.H)},
$S:z+18}
A.llA.prototype={
$3(d,e,f){var x=this.a
return new B.bw(new A.lll(x),null,x.a.c,null)},
$S:254}
A.lll.prototype={
$2(d,e){return new H.a5(new A.ll6(this.a),null)},
$S:z+13}
A.ll6.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vY(new A.lke(w,x),new A.lkf(),new A.lkg(w),new A.lkh(w,x),462,new A.lki(w),v,null,y.N)},
$S:z+10}
A.lki.prototype={
$1(d){if(d==null)this.a.a.c.fg(null)},
$S:61}
A.lkh.prototype={
$1(d){var x=this.a,w=x.gfh(),v=this.b
return w.rB(v?F.C(B.a([F.R(A.nQg(x),1),I.cDg],y.p),C.k,null,C.b,C.j,0,null,null):A.nQg(x),v)},
$S:7}
A.lkf.prototype={
$1(d){return E.nbR(d,null,y.H)},
$S:z+11}
A.lke.prototype={
$2(d,e){var x=this.a
return x.gfh().rp(new H.a5(new A.ljH(e,x),null),this.b)},
$S:89}
A.ljH.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c_N(this.b,x,new H.ax(x,y.O))}return x},
$S:10}
A.lkg.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.b4A(C.aC,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.eq&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return new A.HD(A.oGj(AS.oY(E.a4A(C.aC,Ae.Lf,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x,w),!1,!1,!1,u)),t,w,!1,1136,w)},
$S:z+12}
A.lf2.prototype={
$0(){return A.nQ6(this.a)},
$S:0}
A.lgv.prototype={
$1(d){return d.ll()},
$S:z+0}
A.lhR.prototype={
$2(d,e){var x=null
return E.cKY(Ak.aab,B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lhW(e),!0,x)},
$S:303}
A.lhW.prototype={
$1(d){return this.a.$0()},
$S:3}
A.liF.prototype={
$1(d){var x=this.a.a.c
new A.lhd(d).$1(x.c)
x.W()
return null},
$S:1}
A.lhd.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.liG.prototype={
$0(){return this.a.a.c.p_()},
$S:0}
A.liH.prototype={
$0(){var x=this.a.a.c
new A.lhc().$1(x.c)
x.W()
return null},
$S:0}
A.lhc.prototype={
$1(d){return d.a=L.fm},
$S:z+0}
A.liJ.prototype={
$0(){var x=this.a.a.c
new A.lhb(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lhb.prototype={
$1(d){return d.d=d.d.dX(B.cu([this.a],y.X))},
$S:z+0}
A.liK.prototype={
$0(){var x=this.a.a.c
new A.lha(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lha.prototype={
$1(d){return d.e=d.e.dX(B.cu([this.a],y.X))},
$S:z+0}
A.liL.prototype={
$0(){return this.a},
$S:z+14}
A.liM.prototype={
$2(d,e){var x=this.a,w=x[e]
return new H.cp(A.oz6(this.b,w,e<x.length-1),new H.ax("task-frame-row-"+w.a,y.O))},
$S:z+15}
A.l8S.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.a,o=new D.e(p.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),n=B.a([],y.r)
for(x=J.P(e),w=this.b,v=y.N,u=y.v;x.B();){t=x.gF()
s=p.a.c
r=B.mA(v)
r.D(0,s.d)
if(new S.lE(r,u).gaf(0)===0){t=w[t]
n.push(new Y.cW(t.a,q,t.c,q,q,q,q,q,!1,!1))}else n.push(w[t])}return E.fu4(new A.l8O(p),n,o)},
$S:z+16}
A.l8O.prototype={
$2(d,e){return E.AH(A5.nT,e.e,!1,null,new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"))},
$S:z+17}
A.l9o.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mC(v.a):x.dt(v)},
$S:0}
A.l9p.prototype={
$0(){var x=this.a,w=this.b
return A.bpY(x,w,new A.l94(x,w,this.c))},
$S:0}
A.l94.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.l9q.prototype={
$0(){return A.nPV(this.a,this.b)},
$S:0}
A.l8c.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+4}
A.l8d.prototype={
$1(d){return d.y},
$S:z+4}
A.l8e.prototype={
$0(){var x=this.a,w=this.b
return A.bpY(x,w,new A.l80(x,w,this.c))},
$S:0}
A.l80.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l8f.prototype={
$0(){return A.ejt(this.a,this.b)},
$S:0}
A.l8g.prototype={
$0(){return A.nPV(this.a,this.b)},
$S:0}
A.la4.prototype={
$2(d,e){var x=this.a
return E.Z1(E.AH(A5.nT,e.e,!1,null,x),x)},
$S:z+39}
A.lgg.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oL(this.b),u=w.gfh(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.n1V(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lg4(w,v))},
$S:0}
A.lg4.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oV(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.lfF.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bh[w]
t.push(new E.YY(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.Hr(new A.bmn(v.a,u),u),u,new A.lfw(d,v),!1,u))}return B.h(t,C.k,u,C.b,C.f,0,C.c)},
$S:182}
A.lfw.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lfG.prototype={
$0(){return this.a.a.c.oA(this.b,this.c)},
$S:0}
A.leJ.prototype={
$0(){return A.laB(this.a)},
$S:9}
A.ld6.prototype={
$1(d){return new AP.fg(new A.lcF(this.a,this.b),null)},
$S:z+20}
A.lcF.prototype={
$2(d,e){return B.h(B.a([new H.a5(new A.lce(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:126}
A.lce.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?k:x.gS()
w=e.b/(x==null?C.w:x).Z(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.Z)
for(q=y.Y,p=0;p<3;++p){o=L.iX[p]
n=new D.e(x.a.c.b.b)
r.push(new E.BS(o,[n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],q))}q=this.c
s=E.fvj(r,u,new A.lbw(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.Q)
for(m=y.V,p=0;p<3;++p){o=L.j0[p]
l=new D.e(x.a.c.b.b)
n.push(new E.BS(o,[l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],m))}u=E.fvj(n,u,new A.lbx(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(G.bh[p].a)
r=A.nSE(x.a.c.gkW(),r,new A.lby(t,q),m,t.c)
m=new D.e(x.a.c.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(G.bS[p].a)
return F.bc(M.L,B.a([new B.u(v,k,s,k),new B.u(v,k,u,k),new B.u(v,k,r,k),new B.u(v,k,A.nSE(x.a.c.gkT(),m,new A.lbA(t,q),n,t.d),k)],y.p),M.av,C.y,M.L,16,24,k)},
$S:z+5}
A.lbw.prototype={
$1(d){return this.b.$1(new A.laN(this.a,d))},
$S:z+21}
A.laN.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lbx.prototype={
$1(d){return this.b.$1(new A.laM(this.a,d))},
$S:z+22}
A.laM.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lby.prototype={
$1(d){return this.b.$1(new A.laL(this.a,d))},
$S:17}
A.laL.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lbA.prototype={
$1(d){return this.b.$1(new A.laK(this.a,d))},
$S:17}
A.laK.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.ld5.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.Sw(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lcG(w,d)),E.BR(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lcH(this.a,w,d))],y.p)},
$S:195}
A.lcG.prototype={
$0(){A.nQ6(this.a)
this.b.$0()},
$S:0}
A.lcH.prototype={
$0(){var x=this.b.a.c
new A.lcf(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lcf.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m3O.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+23}
A.mbQ.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+24}
A.mbP.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mbR.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mbk(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a3(u.c.$1(d),C.m,t,C.u,t,t,t,t,t,t,!1,C.x)
w=B.a([],y.p)
v=J.cw(r)
if(v.gaf(r)>1)C.d.D(w,v.qh(r,v.gaf(r)-1))
w.push(E.Sw(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.mbl(d)))
if(v.gf8(r))w.push(v.gb5(r))
return E.cL2(w,x,s)},
$S:z+2}
A.mbk.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mbl.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.m4d.prototype={
$1(d){var x=this.b,w=this.c
if(d===!0){x=B.aR(x,y.N)
x.E(0,w)}else x=x.dX(B.cu([w],y.X))
return this.a.$1(x)},
$S:23}
A.lxY.prototype={
$1(d){var x=this.a.a.c
x.w=A7.eM[d]
x.W()
return null},
$S:2}
A.lxZ.prototype={
$0(){return new H.a5(new A.lxF(this.a,this.b,this.c),null)},
$S:z+6}
A.lxF.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(F.C(B.a([F.R(i,1),new B.u(280,n,A.nQy(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nQy(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.d8(m)
x=(m==null?$.d4():m).b
m=h.c
m.toString
m=E.d8(m)
if(m==null)m=$.d4()
i=h.a.c
w=i.jc(i.Q)
i=h.a.c
v=i.b.e
u=AW.vd(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
t=(i==null?C.w:i).Z(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gn6()
q=E.nzY(n,s,n,u.b,n,n,new D.e(i).pu(w,v),160,u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.x.u(m.a.w),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aX(v),n,n,n,n,n,n,n,n,n,x.e,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).oZ(w,v),n,n,n,n,n,n,n,n,n,x.w,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(F.C(B.a([q,F.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oBH(h,h.a.c.Q))
i=A.lsT(h)
m.push(E.BR(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),T.el,!1,n,i))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.oAV(h,l)
m=l?F.C(B.a([F.R(m,2),F.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.ox0(h)
if(m==null){m=B.a([new A0.hI(A.nOv(h),150,8,n),A.nOq(h)],k)
if(o!=null)m.push(o)
m.push(A.nNR(h,220))}else{i=B.aL(A.nOv(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A0.hI(i,150,8,n),new A0.hI(B.a([A.nOq(h),A.nNR(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lrv.prototype={
$0(){return this.a.a.c.jV(-1)},
$S:0}
A.lrw.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.d8(p)
x=(p==null?$.d4():p).b.x
p=this.b
w=B.bd(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gS()
t=AY.ks(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).p6(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:98}
A.lrx.prototype={
$0(){return this.a.a.c.jV(1)},
$S:0}
A.lqR.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:113}
A.lqQ.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:90}
A.lt4.prototype={
$0(){return A.ls7(this.a)},
$S:9}
A.lsu.prototype={
$1(d){return new A.aU1(this.a.a.c,this.b)},
$S:z+27}
A.lst.prototype={
$1(d){var x=null
return B.a([E.BR(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),T.el,!1,x,new A.lsj(this.a,d))],y.p)},
$S:200}
A.lsj.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.oy(x.gc1())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lte.prototype={
$0(){return A.lwO(this.a)},
$S:9}
A.lxk.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cL2(B.a([E.Sw(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lwX(d)),E.BR(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lwY(d))],y.p),x,v)},
$S:z+2}
A.lwX.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lwY.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lqH.prototype={
$0(){return this.blH()},
blH(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.mbd(new A.lqA(p,u,r),new A.lqq(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lqq.prototype={
$1(d){var x=this,w=x.f
return new A.aVl(x.b,x.c,x.d,x.e,new A.lq9(x.a,w),null,w.l("aVl<0>"))},
$S(){return this.f.l("aVl<0>(c)")}}
A.lq9.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lqA.prototype={
$1(d){var x=null
return B.a([E.BR(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lqa(this.a,d))],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lqa.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lvY.prototype={
$1(d){var x=this.a
new A.ltP(x,d).$0()
x.W()
return null},
$S:z+28}
A.ltP.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lvZ.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vq(d)},
$S:4}
A.lw_.prototype={
$1(d){var x=this.a
new A.ltO(x,d).$0()
x.W()
return null},
$S:8}
A.ltO.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lw0.prototype={
$1(d){return d.c},
$S:z+29}
A.lw2.prototype={
$1(d){var x=this.a
new A.ltN(x,d).$0()
x.W()
return null},
$S:z+30}
A.ltN.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lw3.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aX(C.i.a2(d*60))},
$S:z+31}
A.lw4.prototype={
$1(d){var x=this.a
new A.ltM(x,d).$0()
x.W()
return null},
$S:8}
A.ltM.prototype={
$0(){return this.a.e=C.i.a2(this.b*60)},
$S:0}
A.lwF.prototype={
$1(d){var x,w=this.a.c
w.toString
x=this.b
return E.nzZ(w,new B.cH(d,!x,!1,!1,x,C.aO))},
$S:1542}
A.lw5.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.C(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.aa,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:47}
A.jGl.prototype={
$1(d){var x=this.a
x.n(new A.jGc(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jGc.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iNe.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc1(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qM(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.nzT(!0,u,p.v(0,"start"),m,u,o,l,q.gpE(),n)
l=r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
o=q.c
m=C.q.ct(o,60)
o=C.q.a5(o,60)
o=E.nbZ(!0,p.v(0,"end"),l,new A.iMM(t),u,new R.ew(m,o,0))
m=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
l=B.a([],y.K)
for(x=y.z,w=0;w<3;++w){v=G.bh[w]
l.push(new E.BS(v.a,D.aW(v.b,s),x))}s=E.fvj(l,m,new A.iMN(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
m=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,o,s,E.Ok(C.ap,!1,u,!0,p.v(0,"note"),u,u,m,u,u,q,u,5,2,!1,new A.iMO(t),u,u,u,!1,u,u,u,u,u)],y.p),C.k,u,C.b,C.f,16,C.c)},
$S:85}
A.iMM.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gc1()
new A.iMh(x,d).$0()
w.W()}},
$S:z+7}
A.iMh.prototype={
$0(){var x=this.b
return this.a.gc1().c=x.a*60+x.b},
$S:0}
A.iMN.prototype={
$1(d){var x=this.a,w=x.gc1()
new A.iMg(x,d).$0()
w.W()
return null},
$S:1}
A.iMg.prototype={
$0(){return this.a.gc1().d=this.b},
$S:0}
A.iMO.prototype={
$1(d){var x=this.a,w=x.gc1()
new A.iMf(x,d).$0()
w.W()
return null},
$S:1}
A.iMf.prototype={
$0(){return this.a.gc1().e=this.b},
$S:0}
A.lNX.prototype={
$0(){return new H.a5(new A.lMU(this.a),null)},
$S:z+6}
A.lMU.prototype={
$2(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=B.S(a4,C.z)
a3=a3==null?a2:a3.gS()
x=(a3==null?C.w:a3).Z(1)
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
if(t.length===0)q.push(new A.lLQ(a3))
for(p=t.length,o=0;o<t.length;t.length===p||(0,B.H)(t),++o)q.push(new A.lLR(a3,t[o]))
q.push(new A.lLS(a3,t))
n=new A.VO(s,q,AN.il)
m=a3.a.c.go2()
s=new D.e(a3.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
q=B.a([],r)
if(m.length===0)q.push(new A.lLT(a3))
for(p=H.a_(m,0,y.m),l=J.P(p.a),p=p.b,k=new H.a0(l,p);k.B();){j={}
i=k.c
i=i>=0?new B.v(p+i,l.gF()):B.M(B.Z())
j.a=j.b=null
j.b=i.a
j.a=i.b
q.push(new A.lLU(j,a3))}q.push(new A.lLV(a3))
h=new A.VO(s,q,A3.ny)
g=a3.a.c.gmM()
s=new D.e(a3.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(g.length===0)q.push(new A.lLW(a3))
for(p=g.length,o=0;o<g.length;g.length===p||(0,B.H)(g),++o)q.push(new A.lLX(g[o],a3))
f=new A.VO(s,q,A3.nA)
s=new D.e(a3.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=B.a([],r)
for(o=0;o<5;++o)r.push(new A.lLZ(G.bS[o],a3))
e=new A.VO(s,r,A3.m9)
s=a3.a.c.jv(G.iS)
d=O.lm(new A.lM_(a3,u),a3.a.c.a.e.$0(),s,y.k)
s=new A.lNl()
a0=new H.cp(A.oDx(a3),a3.w)
a1=new H.cp(A.oDT(a3),a3.y)
r=a3.a.c.b.b
q=$.dn()
p=new D.e(r).gcs()[B.b5(q)-1]
l=r===G.ao?"\u060c ":" \xb7 "
q=new D.e(r).hH(q)
r=a3.c
r.toString
r=E.d8(r)
if(r==null)r=$.d4()
k=a3.c
k.toString
k=E.d8(k)
if(k==null)k=$.d4()
k=B.d(p+l+q,a2,a2,a2,a2,a2,a2,a2,a2,a2,r.b.x.u(k.a.w),a2,a2,a2,a2,a2)
r=new D.e(a3.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a3.c
q.toString
q=E.d8(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a2,a2,a2,B.d(r,a2,a2,a2,a2,a2,a2,a2,a2,a2,(q==null?$.d4():q).b.b,a2,a2,a2,a2,a2),!1,a2,a2,a2,a2,a2,!1,a2,!1,a2,a2,!0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2)],p),C.v,a2,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([X.lT(a2,B.a([new X.fu(a2,a2,B.a([a0,C.an,a1],p))],y.S),A2.nY,U.dC,U.fE),A.oCN(a3,n,e,t.length!==0),F.C(B.a([F.R(s.$1(B.a([h,f],p)),1),F.R(d,1)],p),C.v,a2,C.b,C.j,24,a2,a2)],p))
else C.d.D(q,B.a([a0,a1,B.iy(n,a3.x,a2,a2),h,e,d,f],p))
return s.$1(q)},
$S:10}
A.lLQ.prototype={
$0(){var x=null
return E.xF(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lLR.prototype={
$0(){return A.oDb(this.a,this.b)},
$S:43}
A.lLS.prototype={
$0(){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).o1(new B.aV(t,new A.lKT(),B.aN(t).l("aV<1>")).gaf(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.xF(I.fqc,new A.lKU(w),!1,v,u,x)},
$S:z+1}
A.lKT.prototype={
$1(d){return d.y},
$S:z+4}
A.lKU.prototype={
$0(){return this.a.bw(G.d7)},
$S:0}
A.lLT.prototype={
$0(){var x=null
return E.xF(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lLU.prototype={
$0(){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aW(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.xF(new A.Hr(new A.bmn(w,t),new H.ax("today-blocks-lead-"+r,y.O)),t,!1,B.d(new D.e(v).nQ(q)+A.ni5(s)+s.a.c.c5(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:43}
A.lLV.prototype={
$0(){var x=null,w=this.a
return E.xF(I.fqn,new A.lKS(w),!1,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+1}
A.lKS.prototype={
$0(){return this.a.bw(G.fa)},
$S:0}
A.lLW.prototype={
$0(){var x=null
return E.xF(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lLX.prototype={
$0(){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aW(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.xF(new A.Hr(Ah.Cc,new H.ax("today-later-lead-"+w.a,y.O)),new A.lKR(v,w),!1,B.d(new D.e(u).gcs()[B.b5(w.f)-1]+A.ni5(v)+v.a.c.c5(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+1}
A.lKR.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lLZ.prototype={
$0(){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aW(u,q)
q=B.d(D.aW(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jk(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aW(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.xF(new A.aTe(x,new H.ax("today-team-lead-"+t,y.O)),v,!1,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+1}
A.lM_.prototype={
$2(d,e){var x,w,v,u,t,s,r=this.a,q=new D.e(r.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p=B.a([],y.T)
if(J.fh(r.a.c.z.a[0]))p.push(new A.lKP(r))
for(x=H.a_(r.a.c.z.a[0],0,y.n),w=J.P(x.a),x=x.b,v=new H.a0(w,x),u=this.b;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
t.a=t.b=null
t.b=s.a
t.a=s.b
p.push(new A.lKQ(t,r,u,e))}return new A.VO(q,p,B9.pL)},
$S:z+33}
A.lKP.prototype={
$0(){var x=null
return E.xF(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lKQ.prototype={
$0(){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=V.cW
break
case 1:x=AJ.lH
break
case 2:x=Ai.zf
break
case 3:x=B0.kD
break
default:x=t}x=B.b6(x,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=u.b
v=w.a.c
p=B.d(new D.e(v.b.b).l4(q,v.cX(p[3])),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=w.a.c.b.b
s=s.a.a
v=D.aW(s[4],w)
s=s[0]
q=u.d.b
q.toString
q=new D.e(w).oW(s,q)
return E.xF(new A.Hr(x,new H.ax("today-feed-lead-"+r,y.O)),t,!1,B.d(v+u.c+B.jG(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t)},
$S:z+1}
A.lNl.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lF5.prototype={
$3$level(d,e,f){var x=f?U.fE:U.m6
return X.lT(null,B.a([new X.fu(null,null,B.a([d,C.an,e],y.p))],y.S),A2.nY,U.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:170}
A.lH0.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+4}
A.lHw.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.exr(new A.lI7(r,t,v.c,v.d),s,!1,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o3(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lI7.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a,l=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),k=o.b,j=B.a([E.Sw(B.d(new D.e(k.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.lHV(d))],y.p),i=o.c,h=C.i.G(i,1,1.6)
i=i>1.4?3:5
x=k.a.c.b.b
w=new D.e(x).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=B.a([],y.e)
for(u=o.d,t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.H)(u),++r){q=u[r]
p=k.a.c
v.push(new E.Of(D.aW(q.b,p.b.b),new A.lHW(d,q),B.a([p.c5(q.d)],s),n,n))}return E.cL2(j,B.J(n,n,n,new B.t(new B.D(0,1/0,0,52*h*i+56),E.nzR(!0,v,x,w,n),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),l)},
$S:z+2}
A.lHV.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lHW.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lGx.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dX(s.a)
x=new D.e(t).of(s)
u=new D.e(u.a.c.b.b).oO(x)
t=w.e
t=w.d?t.r:t.w
return new B.hf(B.J(v,v,v,AD.cK(C.F,B.d(x,L.ji,v,v,v,v,v,v,v,v,w.c.Q.v7(t,Z.a5,44,1.1),v,C.U,v,v,v),Au.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lH1.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:76}
A.lH2.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.BR(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Am.G5,!1,A9.hI,s.gou())
s=u.b.length===0
x=s?t:u.c
w=E.kP(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),W.G1,!1,A9.i1,x)
if(u.d)v=A8.tr(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.BR(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),W.G0,!1,t,s)}s=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lJQ.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gS()
x=(o==null?C.w:o).Z(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dJ(v.gj7().length)
t=new D.e(o.a.c.b.b).aX(this.b)
v=o.a.c.b.b
s=new A.chT(new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lJG(o),Ac.w6)
r=new A.chT(new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lJH(o),Ac.w7)
q=new A.eoT(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new AB.eb(F.C(B.a([F.R(s,1),F.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(F.R(q,1))
else o.push(new B.u(p,148*C.i.G(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lJG.prototype={
$0(){return this.a.bw(G.d7)},
$S:0}
A.lJH.prototype={
$0(){return this.a.bw(G.fa)},
$S:0}
A.lFq.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.jN9.prototype={
$1(d){return d.a===this.a.c},
$S:93}
A.kts.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=E.d8(d)
if(p==null)p=$.d4()
x=y.p
w=B.a([],x)
for(v=H.a_(this.a.d,0,y.cq),u=J.P(v.a),v=v.b,t=new H.a0(u,v);t.B();){s=t.c
s=s>=0?new B.v(v+s,u.gF()):B.M(B.Z())
r=B.a([],x)
if(s.a>0)r.push(I.cDh)
r.push(s.b.$0())
C.d.D(w,r)}return E.fX(q,!1,new B.n(AL.cR,B.h(w,C.k,q,C.b,C.f,0,C.c),q),q,K.mW,q,p.r,!1,C.n,q)},
$S:z+34}
A.lUP.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ixq.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.c
if(u<=0)v=B7.of
else{v=v.d?A1.fN:C.n
x=e.d
v=E.fX(w,!1,new B.u(14,C.i.G(x*u,14,x),w,w),w,K.C8,w,7,!1,v,w)}return E.fX(w,!1,new B.a7(Ar.be,w,w,v,w),w,K.r5,w,7,!1,C.n,w)},
$S:z+35}
A.m_N.prototype={
$1(d){return new E.a4B(d,null)},
$S:z+37}
A.m_s.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cL2(B.a([E.Sw(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lZS(d)),E.kP(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lZT(d)),E.BR(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lZU(d))],y.p),u,v)},
$S:z+2}
A.lZS.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZT.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZU.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m0q.prototype={
$0(){return this.a.bw(this.b)},
$S:0}
A.lZ3.prototype={
$2(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Settings",e="Add entry",d="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",a0="\u8a18\u9332\u3092\u8ffd\u52a0",a1="Eintrag hinzuf\xfcgen",a2="maya",a3="Fieldwork Studio",a4=this.a,a5=a4.a.c
if(!a5.f){a5=a5.b.b
x=B.d(new D.e(a5).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
return new A.HD(E.a4A(B.a([E.BR(!1,B.d(new D.e(a5).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,!1,g,new A.lYq(a4))],y.p),I.dEt,g,x,K.tw),g,g,!0,1136,g)}a5=B.a2(a6,C.aa,y.w).w.a.a
if(a5<600)a5=N.bl
else a5=a5<1024?N.cx:N.bM
w=a5===N.bl
a5=B.a([],y._)
for(x=H.a_(B.a([new B.v(a4.w,N.aG),new B.v(a4.x,N.bq),new B.v(a4.y,N.bq),new B.v(a4.z,N.aG)],y.U),0,y.b),v=J.P(x.a),x=x.b,u=new H.a0(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gF()):B.M(B.Z())
s=t.a
r=t.b
t=a4.a.c.b.b
a5.push(new E.a4C(r.a,new B.N(new D.e(t).gkh()[s].a,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),new B.N(new D.e(t).gkh()[s].b,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),r.b))}x=a4.a.c
v=x.CW
u=B.a([],y.a)
for(q=0;q<4;++q){p=G.bJ[q]
t=p.a
o=A4.rr[t]
A:{if(G.fa===p&&w){t=new D.e(a4.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Stunden")
break A}if(G.o5===p&&w){t=new D.e(a4.a.c.b.b).j(f,"\u0627\u0644\u0636\u0628\u0637","\u8a2d\u5b9a","Optionen")
break A}n=new D.e(a4.a.c.b.b)
t=[n.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),n.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),n.j(f,"\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t]
break A}u.push(new E.Iq(new B.c4(o,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}t=a4.a.c
o=t.r
n=t.as==null
if(w)m=!n||o===G.fa||o===G.o5
else m=!1
if(m)m=g
else{m=t.b.b
l=new D.e(m).j(e,d,a0,a1)
m=new D.e(m).j(e,d,a0,a1)
l=E.Z1(E.nzX(T.el,A.lsT(a4),m),l)
m=l}l=A.lsT(a4)
k=t.b.b
l=E.BR(!1,B.d(new D.e(k).j(e,d,a0,a1),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),T.el,!1,g,l)
k=new D.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
t=t.cX(a2)
j=a4.a.c.cX(a2)
i=B.d(a4.a.c.cX(a2),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
h=a4.a.c
t=B.J(g,!0,g,E.xF(new A.aTe(j,g),new A.lYr(a4),!1,B.d(new D.e(h.b.b).j(a3,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a3),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),i,g),!1,g,g,g,g,g,!0,g,!1,g,g,g,g,g,g,g,g,g,g,g,g,g,k+", "+t,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,C.o,g)
switch(h.r.a){case 0:k=A.oE9(a4)
break
case 1:k=A.oAA(a4)
break
case 2:k=A.oBx(a4)
break
case 3:k=A.oBj(a4)
break
default:k=g}return E.nAo(new E.b4K(u,o.a,new A.lYs(a4),k,g,!1,I.fsM,m,l,t,n,g),x.gpH(),v,a5)},
$S:12}
A.lYq.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fc(G.bj)
return null},
$S:0}
A.lYs.prototype={
$1(d){return this.a.bw(G.bJ[d])},
$S:2}
A.lYr.prototype={
$0(){return this.a.bw(G.o5)},
$S:0}
A.ksk.prototype={
$1(d){var x=null
return new B.a7(C.aU,x,x,new B.t(new B.D(0,this.a.a.r,0,1/0),d,x),x)},
$S:25}
A.kOk.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw(),u=v.b,t=E.nnQ(u.r,u.f,C.ae),s=E.nnQ(u.r,u.f,C.I),r=x
switch(u.a.a){case 0:break
case 1:r=C.ae
break
case 2:r=C.I
break}return E.nzK(r,new A.kOj(w,u),s,!1,new A.cmq(v,w.e),new B.lN(u.b.b,x,x),x,L.ia,t,"Stint")},
$S:z+38}
A.kOj.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oJ(!0,q)
r=this.a
x=B.az(y.u,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cH(C.cT,!u,!1,!1,u,C.aO),new A.kOh(r))}e.toString
return new O.ho(s,B.hy(Bc.Dr(new AF.hx(x,e,t),new A.kOi(r)),q),t)},
$S:z+25}
A.kOi.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i6()},
$S:0}
A.kOh.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hj()},
$S:0};(function installTearOffs(){var x=a._instance_0u,w=a._instance_1u
x(A.c0j.prototype,"giv","ce",9)
var v
w(v=A.ccA.prototype,"gb8","b1",3)
w(v,"gaF","aV",3)
w(v,"gbf","aT",3)
w(v,"gbb","aZ",3)
x(v=A.brs.prototype,"gia","hj",8)
x(v,"gip","ed",9)
x(v,"gkS","i6",8)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(B.k,[A.c_N,A.aVl,A.aU1,A.HD,A.bRt,A.cmq])
v(B.m,[A.c0j,A.c9m,A.c0y,A.brs,A.e4p,A.edX])
v(B.dV,[A.iEv,A.iEx,A.iKt,A.iJQ,A.iGo,A.iGn,A.k9p,A.k9u,A.k9s,A.lll,A.ll6,A.lke,A.ljH,A.lhR,A.liM,A.l8S,A.l8O,A.la4,A.lcF,A.lce,A.m3O,A.lxF,A.lrw,A.lw3,A.lw5,A.iNe,A.lMU,A.lM_,A.lH1,A.lH2,A.lJQ,A.lUP,A.ixq,A.lZ3,A.kOk,A.kOj])
v(B.d7,[A.iF6,A.iF7,A.iGd,A.iGe,A.iGf,A.iFH,A.iFI,A.iGh,A.iGi,A.iGj,A.iGk,A.iGl,A.iGm,A.ihu,A.kfN,A.k9t,A.k9r,A.k9q,A.llL,A.llK,A.llA,A.lki,A.lkh,A.lkf,A.lkg,A.lgv,A.lhW,A.liF,A.lhd,A.lhc,A.lhb,A.lha,A.l8c,A.l8d,A.lfF,A.ld6,A.lbw,A.lbx,A.lby,A.lbA,A.ld5,A.lcf,A.mbQ,A.mbP,A.mbR,A.mbk,A.m4d,A.lxY,A.lqR,A.lqQ,A.lsu,A.lst,A.lxk,A.lqq,A.lq9,A.lqA,A.lvY,A.lvZ,A.lw_,A.lw0,A.lw2,A.lw4,A.lwF,A.jGl,A.iMM,A.iMN,A.iMO,A.lKT,A.lNl,A.lF5,A.lH0,A.lI7,A.lGx,A.jN9,A.kts,A.m_N,A.m_s,A.lYs,A.ksk])
v(B.i,[A.aV4,A.dma,A.Hr,A.bmn,A.c5w,A.chT,A.VO,A.eoT,A.drA,A.ee5,A.aTe])
u(A.dxk,B.dj)
u(A.V4,B.dO)
u(A.esZ,B.I)
u(A.et_,A.esZ)
u(A.ccA,A.et_)
v(B.dR,[A.lf2,A.liG,A.liH,A.liJ,A.liK,A.liL,A.l9o,A.l9p,A.l94,A.l9q,A.l8e,A.l80,A.l8f,A.l8g,A.lgg,A.lg4,A.lfw,A.lfG,A.leJ,A.laN,A.laM,A.laL,A.laK,A.lcG,A.lcH,A.mbl,A.lxZ,A.lrv,A.lrx,A.lt4,A.lsj,A.lte,A.lwX,A.lwY,A.lqH,A.lqa,A.ltP,A.ltO,A.ltN,A.ltM,A.jGc,A.iMh,A.iMg,A.iMf,A.lNX,A.lLQ,A.lLR,A.lLS,A.lKU,A.lLT,A.lLU,A.lLV,A.lKS,A.lLW,A.lLX,A.lKR,A.lLZ,A.lKP,A.lKQ,A.lHw,A.lHV,A.lHW,A.lJG,A.lJH,A.lFq,A.lZS,A.lZT,A.lZU,A.m0q,A.lYq,A.lYr,A.kOi,A.kOh])
u(A.dI9,B.ba)
u(A.dYJ,B.jU)
x(A.esZ,B.ay)
w(A.et_,B.bj)})()
B.cz(b.typeUniverse,JSON.parse('{"c_N":{"k":[],"b":[]},"V4":{"dO":["I"],"e9":[],"fc":["I"],"eU":[]},"aVl":{"k":[],"b":[]},"aU1":{"k":[],"b":[]},"c0y":{"m":["aU1"]},"VO":{"i":[],"b":[]},"brs":{"m":["cmq"]},"HD":{"k":[],"b":[]},"bRt":{"k":[],"b":[]},"cmq":{"k":[],"b":[]},"c0j":{"m":["c_N"]},"aV4":{"i":[],"b":[]},"dma":{"i":[],"b":[]},"dxk":{"dj":[],"aU":[],"b":[]},"ccA":{"bj":["I","V4"],"I":[],"ay":["I","V4"],"O":[],"aY":[],"ay.1":"V4","bj.1":"V4","bj.0":"I","ay.0":"I"},"c9m":{"m":["aVl<1>"]},"Hr":{"i":[],"b":[]},"bmn":{"i":[],"b":[]},"dI9":{"ba":[],"aU":[],"b":[]},"dYJ":{"I":[],"bI":["I"],"O":[],"aY":[]},"c5w":{"i":[],"b":[]},"chT":{"i":[],"b":[]},"eoT":{"i":[],"b":[]},"drA":{"i":[],"b":[]},"e4p":{"m":["HD"]},"ee5":{"i":[],"b":[]},"aTe":{"i":[],"b":[]},"edX":{"m":["bRt"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eS"),g:x("D"),k:x("aX"),I:x("e2"),z:x("BS<l>"),V:x("BS<ek>"),Y:x("BS<el>"),W:x("Ir<en>"),d:x("o<f>"),P:x("o<a4v>"),e:x("o<Of>"),a:x("o<Iq>"),q:x("o<au7>"),K:x("o<BS<l>>"),Q:x("o<BS<ek>>"),Z:x("o<BS<el>>"),o:x("o<Sy>"),i:x("o<Ir<en>>"),_:x("o<a4C>"),R:x("o<fM>"),r:x("o<cW>"),C:x("o<ej>"),U:x("o<+(dN<m<k>>,jv)>"),f:x("o<+(r,r)>"),F:x("o<ja>"),s:x("o<l>"),S:x("o<fu>"),p:x("o<b>"),c:x("o<r?>"),T:x("o<b()>"),j:x("al<fk>"),D:x("al<m<k>>"),E:x("al<c0y>"),t:x("al<brs>"),w:x("eT"),J:x("en"),b:x("+(dN<m<k>>,jv)"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),m:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),x:x("I"),u:x("h_"),G:x("ef"),N:x("l"),B:x("ek"),A:x("el"),v:x("lE<l>"),O:x("ax<l>"),l:x("b"),cq:x("b()"),L:x("V4"),y:x("A"),cb:x("r"),bL:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.cDg=new E.au4(C.x,1,0,0,null)
I.aB1=new E.au4(C.y,1,0,0,null)
I.cDh=new E.au4(C.y,1,12,12,null)
I.cDx=new E.au8(null,56,10,null)
I.dDu=new B.c4(W.FY,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dvZ=new B.j(57677,"Lucide","lucide_icons_flutter",!1)
I.dDC=new B.c4(I.dvZ,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dDR=new B.c4(Al.FZ,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dE1=new B.c4(B3.v5,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dh3=new B.j(57614,"Lucide","lucide_icons_flutter",!1)
I.dEt=new B.c4(I.dh3,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.eW3=new B.u(null,96,null,null)
I.eXT=new Ad.oc(I.eW3,null)
I.fpZ=new A.c5w(!0,10,AK.kR)
I.fq4=new A.Hr(Ax.xc,null)
I.fqc=new A.Hr(Af.v8,AO.oS)
I.fqn=new A.Hr(Ag.rc,null)
I.fsM=new A.ee5(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pha","obM",()=>{var w,v,u,t,s=B.a([],B.L("o<dX>"))
for(w=K.aS6.ghP(),w=w.gaN(w);w.B();){v=w.gF()
u=v.a
t=v.b.a[0]
v=A.o3N(E.nmu(u,C.ae))
s.push(B5.aBR(A.o3N(E.nmu(u,C.I)),u,t,v))}return s})
x($,"phU","oca",()=>$.obM())
x($,"pfg","oav",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.oca(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["5re8WSZQFxkXSKXgX6iO6CFv21w="]=a.current})($__dart_deferred_initializers__);