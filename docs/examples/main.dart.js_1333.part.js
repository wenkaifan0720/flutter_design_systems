((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Z,Ae,Af,Ag,Ah,A4,G,U,Ai,Aj,V,Ak,Al,Am,An,Ao,Ap,Aq,Ar,W,As,At,A={
nRh(d,e,f,g,h,i,j){return new A.bqE(g,j,i,f,d,e,h,null)},
cDF:function cDF(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
f0r:function f0r(d,e){this.a=d
this.b=e},
f0q:function f0q(d){this.a=d},
cCP:function cCP(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
eZ0:function eZ0(d,e){this.a=d
this.b=e},
eZ_:function eZ_(d){this.a=d},
bqE:function bqE(d,e,f,g,h,i,j,k){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.a=k},
nOy(d){var x,w,v,u,t,s=null,r=Q.wf(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aX(q)
w=new D.e(d.a.c.b.b).mF(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aX(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=L.dS
break A}t=L.eS
break A}r=A.n9j(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aX(o)
u=new D.e(d.a.c.b.b).mF(o)
return B.a([r,A.n9j(s,s,new D.e(d.a.c.b.b).pZ(n),w,s,x,u)],y.V)},
ox3(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpz(),t)
x=A.n9j(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nOd(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wd(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glb()
s=Q.we(s)
return B.h(B.a([E.a3o(x,B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.b0B(new E.bzP(t.c,t.a,t.b,p,0,60,r,s,x),!1,x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nNU(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.ds(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dq():m).b.y,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.ds(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dq():m).b.y,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wb(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bzX(n,m,new A.kfQ(d),new D.e(x.b.b).glb(),Q.wc(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.a3o(w,B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),E.b0B(p,!1,w,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
oAp(d){var x=null
return AU.vH(B.J(x,x,x,B.tT(C.m,x,d.f,C.dZ,B.uL(),new A.llP(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.llR(d),y.H)},
oA0(d){return new A.lf3(d)},
nQ7(d){var x
d.e.fK(M.ds)
x=d.a.c
new A.lgw().$1(x.c)
x.W()},
oAl(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.c,j=l.gjo(),i=J.hg(d.a.c.z.a[3])&&k.gne()
l=d.a.c
x=l.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b0y(B.a([E.Y9(E.ta(B.b6(AR.qb,m,m,m,m,m,m,m,m,m,m,m,m,m),m,l.gdU(),!1,x,m),x),d.giC()],v),m,m,w)
t=new A.lhR()
w=d.a.c.b.b
x=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(m,m,m,E.nvt(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),m,new A.liY(d)),!1,m,m,m,m,m,!1,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,x,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)
w=A.ozK(d)
l=k.gj_()
s=d.a
if(l===0)l=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{l=s.c.b.b
l=new D.e(l).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(l).dI(k.gj_())+")"}w=E.k3(B.d(l,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),V.G4,!1,m,w,m)
l=d.a.c
s=l.e
r=B.b6(s?U.es:Al.ty,m,m,m,m,m,m,m,m,m,m,m,m,m)
l=l.b.b
l=B.a([x,A7.tr(w,m,m,8,E.k3(B.d(s?new D.e(l).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(l).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),r,!1,m,new A.liZ(d),m),8)],v)
if(k.gj_()>0){x=B.a([],v)
w=k.a
if(w!==K.fm)x.push(t.$2(new D.e(d.a.c.b.b).tk(w),new A.lj_(d)))
for(w=k.d,w=w.gaN(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.c4(s),new A.lj0(d,s)))}for(w=k.e,w=w.gaN(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.cX(s),new A.lj1(d,s)))}l.push(Aa.i3(x,M.av,8,8))}if(d.a.c.e)l.push(A.oyU(d))
x=d.a
if(i){w=B.b6(Am.zh,m,m,m,m,m,m,m,m,m,m,m,m,m)
s=x.c
r=s.b.b
q=B.d(new D.e(r).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
p=B.d(new D.e(r).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
o=A.oA0(d)
n=E.bzN(E.k3(B.d(new D.e(r).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),m,!1,m,o,m),w,p,q)
w=s}else{w=B.b6(V.FY,m,m,m,m,m,m,m,m,m,m,m,m,m)
s=x.c
r=s.b.b
q=B.d(new D.e(r).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
n=E.bzN(m,w,B.d(new D.e(r).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),q)
w=s}x.toString
if(w.y!==K.eq){l=B.aL(l,y.l)
l.push(d.jS(new A.lj3(n)))
return E.n9h(A.aom(B.h(l,C.k,m,C.b,C.j,16,C.c),m,1040,!0,u),w.gdU())}l=B.aL(l,y.l)
x=j.length
if(x===0)l.push(n)
else l.push(E.a3o(m,B.d(new D.e(d.a.c.b.b).oj(x),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)))
return E.n9h(A.aom(B1.t9(0,m,C.m,m,C.u,m,M.h6,m,m,m,!1,m,C.x,!1,B.a([new B9.oc(B.h(l,C.k,m,C.b,C.j,16,C.c),m),Ba.Jk(new A.lj4(j,d),j.length,m),Bb.a0q],v)),m,1040,!1,u),w.gdU())},
oyU(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nPC(d,W.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.f0v(B.d(new D.e(m.b.b).on(W.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),R.awE),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bc(M.L,B.a([m,E.RF(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.gom())],w),M.ax,C.y,M.L,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mA(o)
q.D(0,r.d)
r=new W.lE(q,u).gaf(0)===0?p:s.c
v.push(new E.CY(R.a1w,r,s.a,s.d,s.f,p,!1,p))}return B.h(B.a([x,E.n9c(v,!1,m)],w),C.k,p,C.b,C.j,8,C.c)},
oz7(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cu([p],o),m=d.a.c
if(m.e)x=W.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.Hs(new E.Y5(x,C.n,q,q),q):new A.aTf(o.cX(e.e),q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c4(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
v=B.d(m+u+new D.e(v).hI(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=f&&d.a.c.e
t=E.uU(new B.a6(!0,o,q),new A.l9t(d,e),x,m,v,w,q)
o=d.a.c
if(o.e)t=new B.cV(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=o.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=E.nvx(t,B.a([new Ac.ej(m,q,new A.l9u(d,n,e),!1,q),new Ac.ej(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.l9v(d,n),!0,q)],y.C))
if(d.a.c.e)return s
r=F.C(B.a([F.R(s,1),new B.n(AQ.mi,A.ozh(d,n,p),q)],y.p),C.h,q,C.b,C.j,0,q,q)
if(!f)return r
p=d.c
p.toString
p=E.ds(p)
return new B.ad(new B.ai(q,q,new B.c7(C.p,C.p,new B.at((p==null?$.dq():p).a.f,1,C.O,-1),C.p),q,q,q,q,C.V),C.cM,r,q)},
nPC(d,e){var x,w,v,u,t=null,s=e.gf9(e)&&J.n9(d.a.c.z.a[3],new A.l8m(e)).cK(0,new A.l8n()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
u=B.b6(s?Ak.L6:U.cW,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new E.a3m(x,new A.l8o(d,e,s),u,!1),new E.a3m(B.d(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.l8p(d,e),B.b6(B3.v5,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.a3m(B.d(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.l8q(d,e),B.b6(AP.nk,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.o)},
ozh(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===H.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.nvn(new A.l9T(t+s+f),A.nPC(d,e),u)},
bq_(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bq_=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cG(),$async$bq_)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bq_,w)},
nPW(d,e){return A.bq_(d,e,new A.lgh(d,e))},
eju(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$eju=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mb4(null,new A.lfI(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$eju)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bq_(d,e,new A.lfJ(d,e,u)),$async$eju)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$eju,w)},
laC(d){return A.ozt(d)},
ozt(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$laC=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.mb4(new A.ld8(u,d),new A.ld9(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$laC)
case 2:return B.ap(null,w)}})
return B.aq($async$laC,w)},
ozK(d){return new A.leK(d)},
oGm(d){return new G.a5(new A.m3R(d),null)},
mb4(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mbV(x,i))
if(v==null)v=C.aC
return E.n0K(new A.mbW(e),g,v,u,w,i)}return E.aXw(u,new A.mbX(d,h,e,f,i),g,i)},
lrf(d,e,f){var x,w,v,u,t=null,s=E.a3o(t,B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=G.a_(f,0,y.h),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
q.push(u.b.$1(u.a<f.length-1))}return B.h(B.a([s,E.bzL(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
oBz(d){var x,w,v,u,t,s,r=null,q="Zeiterfassung",p=d.a.c,o=p.w
p=new D.e(p.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q)
x=y.p
w=B.a([],x)
for(v=0;v<2;++v){u=A6.eM[v]
t=new D.e(d.a.c.b.b)
w.push(new B.N([t.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),t.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][u.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}s=E.n9l(new A.lxL(d),o.a,p,w)
p=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=E.b0y(B.a([d.giC()],x),r,r,p)
return A.aom(d.jS(new A.lxM(s,d,o)),r,1136,!0,p)},
nQA(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qg(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Y9(E.ta(B.b6(AV.ra,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lrE(d),!1,x,v),x)
w=F.R(B.J(v,v,v,new B.a6(!0,new G.a5(new A.lrF(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.C(B.a([x,w,E.Y9(E.ta(B.b6(AW.r9,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lrG(d),!1,u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
oAX(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
a5.toString
a5=E.ds(a5)
if(a5==null)a5=$.dq()
x=a6.c
x.toString
x=E.ds(x)
w=(x==null?$.dq():x).a
x=a6.a.c
v=x.Q
u=x.ml(v)
if(u.length===0)return E.bzN(a4,Ar.tz,a4,B.d(new D.e(a6.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))
x=a6.a.c.pt(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nj(v),q=r.length,a5=a5.b.ch,p=w.w,o=y.R,n=w.x,m=0;m<r.length;r.length===q||(0,B.H)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).ni(l)
j=a6.a.c
i=j.b.b
h=i===H.ao?"\u060c ":" \xb7 "
j=new D.e(i).aX(j.hq(v)[B.b5(l)-1])
j=B.a([new B.bQ(h+j,a4,a4,C.a2,a4,a4,a4,a4,a4,a4,new B.aD(!0,n,a4,a4,a4,a4,a4,C.aF,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaN(u),g=new B.mc(h,new A.lqV(l));g.B();){f=h.gF().a
e=f[4]
d=a6.a.c.b.b
a0=D.aW(f[3],d)
d=new D.e(d).fO(f[5])
a1=new D.e(a6.a.c.b.b).fO(f[1])
a2=a6.a.c
a3=a2.b.b===H.ao?"\u060c ":" \xb7 "
i.push(new E.a3l(new B.N(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.N(d+"\u2013"+a1+a3+a2.c4(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.Hs(new A.bmo(e,a4),a4),new B.N(new D.e(a6.a.c.b.b).aX(f[1]-f[5]),a4,a5.u(p),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,!1,a4))}s.push(new E.a3i(new B.N(a4,new B.bQ(k,j,a4,C.a2,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),B.h(i,C.k,a4,C.b,C.j,0,C.c),!1,l,a4))}return E.nv9(s,x,B5.dF,!0,new A.lqX(a6,v),y.k)},
oBH(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kz(7,f)
for(x=0;x<7;++x)e[x]=B.U(B.an(a0),B.aw(a0),B.aG(a0)+x,0,0,0,0)
w=d.a.c.hq(a0)
v=y.s
u=B.a([],v)
for(f=G.a_(e,0,f),t=J.P(f.a),f=f.b,s=new G.a0(t,f);s.B();){r=s.c
r=r>=0?new B.v(f+r,t.gF()):B.M(B.Z())
q=d.a.c.b.b
u.push(new D.e(q).gcr()[B.b5(r.b)-1]+" "+new D.e(q).aX(w[r.a]))}f=d.c
f.toString
f=B.S(f,C.z)
f=f==null?k:f.gS()
f=(f==null?C.w:f).Z(12)
t=d.a.c.b.b
s=new D.e(t).j(j,i,h,g)
t=C.d.aC(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===H.ao?H.cd[B.b5(o)-1]:new D.e(u).gcr()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=G.a_(w,0,y.S),n=J.P(q.a),q=q.b,m=new G.a0(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gF()):B.M(B.Z())
r.push(new N.cG(l.a,l.b/60))}u=B.a([new N.de(u,r)],y.E)
r=new D.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a6(!0,E.nvb(v,180*C.i.G(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
ls9(d){var x=0,w=B.ar(y.H),v,u,t
var $async$ls9=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.F)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mb4(new A.lsx(u,d),new A.lsy(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$ls9)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n0S(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$ls9,w)},
lsT(d){return new A.lt6(d)},
oB5(d){return new A.ltf(d)},
lwP(d){var x=0,w=B.ar(y.H),v
var $async$lwP=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.aXw(null,new A.lxl(d),v,y.y),$async$lwP)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fe(H.bj)}return B.ap(null,w)}})
return B.aq($async$lwP,w)},
lpV(d,e,f,g,h,i,j){return new A.lqH(e,f,i,d,h,g,j)},
oBl(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.ds(i)
if(i==null)i=$.dq()
x=y.Y
w=A.lrf(d,new D.e(d.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.lwl(d),new A.lwn(d,i.a.fy)],x))
i=d.a.c.b.b
v=new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.lpV(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gD5(),new A.lwo(j),K.ix,j.a,y.Q)
t=new D.e(i).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.lrf(d,v,B.a([u,A.lpV(d,t,new A.lwp(d),new A.lwq(j),Bc.xr,s,y.i),A.lpV(d,new D.e(i).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lwr(),new A.lws(j),H.i9,j.b,y.aa),A.lpV(d,new D.e(i).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.lwt(d),new A.lwu(j),Bd.GU,j.c,y.y)],x))
i=d.a.c.b.b
s=E.a3o(n,B.d(new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=y.p
q=B.h(B.a([s,B.Q(E.nvk(new A.lwv(d),n,60,5,new A.lww(j),new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),1,t/60),n,n)],u),C.k,n,C.b,C.j,0,C.c)
t=new A.lwF(P.et())
p=A.lrf(d,new D.e(d.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.lut(d,t),new A.luu(d,t)],x))
o=A.lrf(d,new D.e(d.a.c.b.b).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.luv(d)],x))
x=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.aom(new G.a5(new A.luw(w,q,o,r,p,d),n),n,1136,!0,E.b0y(B.a([d.giC()],u),n,n,x))},
ni5(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
elk(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).dI(0)+new D.e(d.a.c.b.b).dI(e):new D.e(x.c.b.b).dI(e)},
oEc(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b0y(B.a([E.Y9(E.ta(B.b6(AL.ox,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.giq(),!1,w,x),w),new G.cp(d.giC(),d.z)],y.p),x,x,v)
return A.aom(d.jS(new A.lO_(d)),x,1136,!0,v)},
oCN(d,e,f,g){var x,w=null,v=new A.lF5(),u=B.d(e.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
u=E.a3o(B.d(e.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),u)
x=B.d(f.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return B.h(B.a([v.$2(u,E.a3o(B.d(f.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x)),v.$3$level(B.iy(e.xl(),d.x,w,w),f.xl(),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
oDy(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jk("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj7()
v=B.aN(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lH6(k),v),v.l("b7.E"))
w=d.c
w.toString
w=E.ds(w)
t=(w==null?$.dq():w).a
w=d.c
w.toString
w=E.ds(w)
s=(w==null?$.dq():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?m:w.gS()
q=(w==null?C.w:w).Z(1)
w=new A.lGy(d,k,s,x,t)
v=C.i.G(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.w:t.x
n=y.p
o=F.C(B.a([new A.c5x(x,10*v,AG.nz),new F.au(1,C.R,B.d(p.toUpperCase(),AH.m8,m,m,m,m,m,m,m,m,s.at.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=d.a
if(x){v=v.c.b.b
v=D.aW(j.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
p=x?t.w:t.x
p=B.a([o,B.d(v,K.jh,m,m,m,m,m,m,m,m,s.r.u(p),m,m,m,m,m)],n)
if(x)p.push(B.d(d.a.c.c4(j.d)+A.ni5(d)+new D.e(d.a.c.b.b).oo(k.a),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))
else{if(r!=null){v=r.a
v=v[1]===H.ld&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
p.push(B.d(new D.e(v.b.b).l5(r,v.cX(r.a[3])),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}v=B.h(p,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.e.$0())
else{l=p.c.jw(C.eJ)
l=O.lm(new A.lH7(w),d.a.c.a.e.$0(),l,y.k)}return new G.a5(new A.lH8(d,u,new A.lHx(x,d,q,u),x,E.b0B(B.h(B.a([v,l],n),C.k,m,C.cU,C.j,8,C.c),!0,AF.lc,m,m,m)),K.iN)},
oDU(d){var x=$.dn(),w=B.U(B.an(x),B.aw(x),B.aG(x)+(1-B.b5(x)),0,0,0,0)
return new G.a5(new A.lJR(d,d.a.c.jc(w),d.a.c.hq(w)),null)},
oD0(d,e,f){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.z.a[4]
p=p==null?r:p.b
x=e.a
w=q.c4(e.d)
v=D.aW(e.b,d.a.c.b.b)
q=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.ds(t)
t=B.dl(r,r,(t==null?$.dq():t).a.x,r,C.kj,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r)}else t=r
t=B.d(v,r,r,r,r,r,r,r,r,r,t,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=p===x?B.J(r,r,r,I.fpX,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cV(B.J(r,r,u,E.uU(new B.a6(!0,new A.Hs(new E.Y5(u,C.n,r,r),new G.ax("today-plan-lead-"+x,q)),r),new A.lFs(d,e),!1,f,s,t,p),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new G.ax("plan-"+x,q))},
oKf(d){var x,w=C.A.lu(C.A.c7(d),B.f_("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.mj(new B.nW(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.mj(new B.nW(C.d.gb5(w)).gai(0))},
mYZ(d){var x=0,w=B.ar(y.l),v
var $async$mYZ=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o0k(),$async$mYZ)
case 3:v=new A.bRp(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mYZ,w)},
nkz(d){return Aw.zH(new A.mcC(d),C.ac,null,C.ac,y.H)},
c_Q:function c_Q(d,e,f){this.c=d
this.d=e
this.a=f},
c06:function c06(){var _=this
_.e=_.d=$
_.c=_.a=null},
iED:function iED(d){this.a=d},
iEE:function iEE(d){this.a=d},
iFc:function iFc(d){this.a=d},
iFd:function iFd(d){this.a=d},
iKf:function iKf(d){this.a=d},
iJT:function iJT(d,e){this.a=d
this.b=e},
iK7:function iK7(){},
iHc:function iHc(d){this.a=d},
iH1:function iH1(d){this.a=d},
iH2:function iH2(d,e){this.a=d
this.b=e},
iH3:function iH3(d,e){this.a=d
this.b=e},
iHb:function iHb(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iJA:function iJA(){},
iFN:function iFN(d,e){this.a=d
this.b=e},
iFO:function iFO(d,e){this.a=d
this.b=e},
iH4:function iH4(d,e){this.a=d
this.b=e},
iH5:function iH5(d,e){this.a=d
this.b=e},
iH6:function iH6(d,e){this.a=d
this.b=e},
iH8:function iH8(d,e){this.a=d
this.b=e},
iH9:function iH9(d,e){this.a=d
this.b=e},
iHa:function iHa(d){this.a=d},
bYk:function bYk(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
iit:function iit(d,e){this.a=d
this.b=e},
iiy:function iiy(d,e){this.a=d
this.b=e},
iil:function iil(d,e){this.a=d
this.b=e},
iih:function iih(d,e){this.a=d
this.b=e},
iid:function iid(d,e){this.a=d
this.b=e},
ii6:function ii6(d,e){this.a=d
this.b=e},
ihO:function ihO(d,e){this.a=d
this.b=e},
ii7:function ii7(d,e,f){this.a=d
this.b=e
this.c=f},
ihZ:function ihZ(d){this.a=d},
ihN:function ihN(d,e){this.a=d
this.b=e},
kfQ:function kfQ(d){this.a=d},
llR:function llR(d){this.a=d},
llP:function llP(d){this.a=d},
llC:function llC(d){this.a=d},
lln:function lln(d){this.a=d},
lkT:function lkT(d){this.a=d},
lks:function lks(d){this.a=d},
lkr:function lkr(d,e){this.a=d
this.b=e},
lkp:function lkp(){},
lko:function lko(d,e){this.a=d
this.b=e},
ljI:function ljI(d,e){this.a=d
this.b=e},
lkq:function lkq(d){this.a=d},
lf3:function lf3(d){this.a=d},
lgw:function lgw(){},
lhR:function lhR(){},
lhW:function lhW(d){this.a=d},
liY:function liY(d){this.a=d},
lhs:function lhs(d){this.a=d},
liZ:function liZ(d){this.a=d},
lj_:function lj_(d){this.a=d},
lhr:function lhr(){},
lj0:function lj0(d,e){this.a=d
this.b=e},
lhp:function lhp(d){this.a=d},
lj1:function lj1(d,e){this.a=d
this.b=e},
lho:function lho(d){this.a=d},
lj3:function lj3(d){this.a=d},
lj4:function lj4(d,e){this.a=d
this.b=e},
l9t:function l9t(d,e){this.a=d
this.b=e},
l9u:function l9u(d,e,f){this.a=d
this.b=e
this.c=f},
l95:function l95(d,e,f){this.a=d
this.b=e
this.c=f},
l9v:function l9v(d,e){this.a=d
this.b=e},
l8m:function l8m(d){this.a=d},
l8n:function l8n(){},
l8o:function l8o(d,e,f){this.a=d
this.b=e
this.c=f},
l81:function l81(d,e,f){this.a=d
this.b=e
this.c=f},
l8p:function l8p(d,e){this.a=d
this.b=e},
l8q:function l8q(d,e){this.a=d
this.b=e},
l9T:function l9T(d){this.a=d},
lgh:function lgh(d,e){this.a=d
this.b=e},
lg5:function lg5(d,e){this.a=d
this.b=e},
lfI:function lfI(d){this.a=d},
lfx:function lfx(d,e){this.a=d
this.b=e},
lfJ:function lfJ(d,e,f){this.a=d
this.b=e
this.c=f},
leK:function leK(d){this.a=d},
ld9:function ld9(d,e){this.a=d
this.b=e},
lcL:function lcL(d,e){this.a=d
this.b=e},
lch:function lch(d,e,f){this.a=d
this.b=e
this.c=f},
lbE:function lbE(d,e){this.a=d
this.b=e},
laV:function laV(d,e){this.a=d
this.b=e},
lbF:function lbF(d,e){this.a=d
this.b=e},
laU:function laU(d,e){this.a=d
this.b=e},
lbG:function lbG(d,e){this.a=d
this.b=e},
laT:function laT(d,e){this.a=d
this.b=e},
lbH:function lbH(d,e){this.a=d
this.b=e},
laR:function laR(d,e){this.a=d
this.b=e},
ld8:function ld8(d,e){this.a=d
this.b=e},
lcM:function lcM(d,e){this.a=d
this.b=e},
lcN:function lcN(d,e,f){this.a=d
this.b=e
this.c=f},
lci:function lci(d){this.a=d},
m3R:function m3R(d){this.a=d},
bjA:function bjA(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
mbW:function mbW(d){this.a=d},
mbV:function mbV(d,e){this.a=d
this.b=e},
mbX:function mbX(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mbo:function mbo(d,e){this.a=d
this.b=e},
mbp:function mbp(d){this.a=d},
lxL:function lxL(d){this.a=d},
lxM:function lxM(d,e,f){this.a=d
this.b=e
this.c=f},
lxt:function lxt(d,e,f){this.a=d
this.b=e
this.c=f},
lrE:function lrE(d){this.a=d},
lrF:function lrF(d,e){this.a=d
this.b=e},
lrG:function lrG(d){this.a=d},
lqX:function lqX(d,e){this.a=d
this.b=e},
lqV:function lqV(d){this.a=d},
lt6:function lt6(d){this.a=d},
lsy:function lsy(d,e){this.a=d
this.b=e},
lsx:function lsx(d,e){this.a=d
this.b=e},
lsk:function lsk(d,e){this.a=d
this.b=e},
ltf:function ltf(d){this.a=d},
lxl:function lxl(d){this.a=d},
lx_:function lx_(d){this.a=d},
lx0:function lx0(d){this.a=d},
lqH:function lqH(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lqq:function lqq(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lqb:function lqb(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lq0:function lq0(d,e){this.a=d
this.b=e},
lqa:function lqa(d,e,f){this.a=d
this.b=e
this.c=f},
lq1:function lq1(d,e){this.a=d
this.b=e},
lwl:function lwl(d){this.a=d},
lwn:function lwn(d,e){this.a=d
this.b=e},
lwo:function lwo(d){this.a=d},
lu4:function lu4(d,e){this.a=d
this.b=e},
lwp:function lwp(d){this.a=d},
lwq:function lwq(d){this.a=d},
lu2:function lu2(d,e){this.a=d
this.b=e},
lwr:function lwr(){},
lws:function lws(d){this.a=d},
lu1:function lu1(d,e){this.a=d
this.b=e},
lwt:function lwt(d){this.a=d},
lwu:function lwu(d){this.a=d},
lu0:function lu0(d,e){this.a=d
this.b=e},
lwv:function lwv(d){this.a=d},
lww:function lww(d){this.a=d},
lu_:function lu_(d,e){this.a=d
this.b=e},
lwF:function lwF(d){this.a=d},
lut:function lut(d,e){this.a=d
this.b=e},
luu:function luu(d,e){this.a=d
this.b=e},
luv:function luv(d){this.a=d},
luw:function luw(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aVm:function aVm(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c9n:function c9n(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jGl:function jGl(d){this.a=d},
jGc:function jGc(d,e){this.a=d
this.b=e},
aU3:function aU3(d,e){this.c=d
this.a=e},
c0A:function c0A(){this.d=$
this.c=this.a=null},
iNf:function iNf(d){this.a=d},
iMS:function iMS(d){this.a=d},
iMn:function iMn(d,e){this.a=d
this.b=e},
iMT:function iMT(d){this.a=d},
iMm:function iMm(d,e){this.a=d
this.b=e},
iMU:function iMU(d){this.a=d},
iMl:function iMl(d,e){this.a=d
this.b=e},
lO_:function lO_(d){this.a=d},
lMX:function lMX(d){this.a=d},
lMe:function lMe(d){this.a=d},
lMf:function lMf(d,e){this.a=d
this.b=e},
lMg:function lMg(d,e){this.a=d
this.b=e},
lKZ:function lKZ(){},
lL_:function lL_(d){this.a=d},
lMh:function lMh(d){this.a=d},
lMj:function lMj(d,e){this.a=d
this.b=e},
lMk:function lMk(d){this.a=d},
lKY:function lKY(d){this.a=d},
lMl:function lMl(d){this.a=d},
lMm:function lMm(d,e){this.a=d
this.b=e},
lKW:function lKW(d,e){this.a=d
this.b=e},
lMn:function lMn(d,e){this.a=d
this.b=e},
lMo:function lMo(d,e,f){this.a=d
this.b=e
this.c=f},
lKU:function lKU(d){this.a=d},
lKV:function lKV(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lNm:function lNm(){},
lF5:function lF5(){},
lH6:function lH6(d){this.a=d},
lHx:function lHx(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lI8:function lI8(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHH:function lHH(d){this.a=d},
lHI:function lHI(d){this.a=d},
lGy:function lGy(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lH7:function lH7(d){this.a=d},
lH8:function lH8(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJR:function lJR(d,e,f){this.a=d
this.b=e
this.c=f},
lJH:function lJH(d){this.a=d},
lJI:function lJI(d){this.a=d},
lFs:function lFs(d,e){this.a=d
this.b=e},
Hs:function Hs(d,e){this.c=d
this.a=e},
bmo:function bmo(d,e){this.c=d
this.a=e},
jN9:function jN9(d){this.a=d},
c5x:function c5x(d,e,f){this.c=d
this.d=e
this.a=f},
chU:function chU(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
VO:function VO(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
drM:function drM(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
iy9:function iy9(){},
drA:function drA(d,e,f){this.c=d
this.d=e
this.a=f},
ixq:function ixq(d,e,f){this.a=d
this.b=e
this.c=f},
brw:function brw(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m_O:function m_O(){},
m_v:function m_v(d){this.a=d},
m_3:function m_3(d){this.a=d},
m_4:function m_4(d){this.a=d},
m_6:function m_6(d){this.a=d},
m0t:function m0t(d,e){this.a=d
this.b=e},
lZ6:function lZ6(d){this.a=d},
lYF:function lYF(d){this.a=d},
lYI:function lYI(d){this.a=d},
lYH:function lYH(d){this.a=d},
lYG:function lYG(d){this.a=d},
ee_:function ee_(d){this.a=d},
aTf:function aTf(d,e){this.d=d
this.a=e},
bRp:function bRp(d,e){this.c=d
this.a=e},
edT:function edT(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kNZ:function kNZ(d){this.a=d},
kO_:function kO_(d){this.a=d},
kO0:function kO0(d){this.a=d},
kNX:function kNX(d){this.a=d},
kNY:function kNY(d){this.a=d},
kNW:function kNW(d,e){this.a=d
this.b=e},
kNV:function kNV(d){this.a=d},
kNU:function kNU(d){this.a=d},
mcC:function mcC(d){this.a=d},
cmt:function cmt(d,e){this.c=d
this.a=e},
aom(d,e,f,g,h){return new E.NE(d,h,e,g,f,null)},
n9j(d,e,f,g,h,i,j){return new E.RI(g,i,j,d,h,!0,e,null,null,f,null)}},I,E,R,A5,X,Au,Av,Aw,D,O,Ax,K,Ay,Az,AA,P,A_,AB,S,H,AC,Q,A6,A0,AD,AE,A7,A1,AF,AG,AH,A8,N,AI,AJ,AK,Y,T,AL,AM,AN,AO,A9,AP,AQ,Aa,AR,L,F,AS,M,AT,AU,AV,AW,AX,AY,AZ,B_,B0,B1,Ab,B2,B3,Ac,B4,B5,B6,B7,A2,Ad,A3,B8,B9,Ba,Bb,Bc,Bd,Be,Bf
J=c[1]
B=c[0]
C=c[2]
Z=c[133]
Ae=c[1052]
Af=c[1053]
Ag=c[1054]
Ah=c[1055]
A4=c[371]
G=c[361]
U=c[614]
Ai=c[1063]
Aj=c[1071]
V=c[1068]
Ak=c[1074]
Al=c[1069]
Am=c[1073]
An=c[1060]
Ao=c[408]
Ap=c[792]
Aq=c[1066]
Ar=c[1077]
W=c[360]
As=c[456]
At=c[1025]
A=a.updateHolder(c[38],A)
I=c[1098]
E=c[64]
R=c[691]
A5=c[184]
X=c[419]
Au=c[738]
Av=c[598]
Aw=c[354]
D=c[245]
O=c[240]
Ax=c[185]
K=c[989]
Ay=c[306]
Az=c[325]
AA=c[382]
P=c[192]
A_=c[279]
AB=c[221]
S=c[330]
H=c[986]
AC=c[352]
Q=c[220]
A6=c[992]
A0=c[284]
AD=c[991]
AE=c[355]
A7=c[178]
A1=c[210]
AF=c[1021]
AG=c[1018]
AH=c[1019]
A8=c[1020]
N=c[347]
AI=c[749]
AJ=c[997]
AK=c[171]
Y=c[329]
T=c[372]
AL=c[1017]
AM=c[995]
AN=c[1048]
AO=c[1042]
A9=c[254]
AP=c[894]
AQ=c[624]
Aa=c[308]
AR=c[1009]
L=c[364]
F=c[359]
AS=c[209]
M=c[381]
AT=c[275]
AU=c[236]
AV=c[1013]
AW=c[1014]
AX=c[228]
AY=c[1086]
AZ=c[201]
B_=c[1005]
B0=c[1006]
B1=c[319]
Ab=c[1030]
B2=c[1022]
B3=c[1035]
Ac=c[272]
B4=c[1028]
B5=c[637]
B6=c[864]
B7=c[1037]
A2=c[1038]
Ad=c[1041]
A3=c[1039]
B8=c[1040]
B9=c[218]
Ba=c[163]
Bb=c[1043]
Bc=c[1044]
Bd=c[1045]
Be=c[173]
Bf=c[1000]
A.cDF.prototype={
h(d){var x,w=this,v=null,u=E.ds(d)
u=E.zb(B.a([null,(u==null?$.dq():u).x2],y.L))
x=w.w
return N.bB(v,!1,new A.f0q(w),x,v,!0,v,!1,v,v,!1,v,!0,C.r,!1,u,v,v,new A.f0r(w,w.x),v,L.hG,x,v,v,v,v,v,v)}}
A.cCP.prototype={
h(d){var x=this,w=null,v=E.ds(d)
v=E.zb(B.a([null,(v==null?$.dq():v).x2],y.L))
return N.bB(w,!1,new A.eZ_(x),x.w,w,!0,w,!1,w,w,!1,w,!0,C.r,!1,v,w,w,new A.eZ0(x,x.x),w,L.ad,!1,w,w,w,w,w,w)}}
A.bqE.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.ds(d)
if(h==null)h=$.dq()
x=h.a
w=j.c
v=new Ay.w(B.a([j.x,h.x2],y.L),w)
u=w.k(0,C.G)
t=w.k(0,C.T)
s=v.gO()
if(s==null)s=x.w.C(0)
r=N.j8(E.mX(d,v.gie()).a,!1,L.ab)
q=N.mm(E.mX(d,v.gie()).a,!1,L.ab)
p=E.HL(v,1/0,1/0,56)
w=E.uJ(v,w,s,t?B.dH(x.w.C(0.05),s):s)
o=v.V(d.q(y.I).w)
if(o==null){o=d.q(y.u)==null?0:16
o=new B.K(o,8,o,8)}n=y.p
m=B.a([],n)
if(u)l=x.y
else{l=v.gP()
if(l==null)l=x.w}l=h.b.x.u(l)
k=v.gH()
l=k==null?l:l.I(k)
n=B.a([F.bo(j.d,i,i,i,i,l,i,i,i)],n)
m.push(F.R(B.h(n,C.v,i,C.b,C.f,0,C.c),1))
m.push(AA.aW)
m.push(j.w)
return A5.ls(i,F.C(m,C.h,i,C.b,C.j,0,i,i),w,p,q,i,r,i,i,i,i,o,i,i,i)}}
A.c_Q.prototype={
p(){return new A.c06()}}
A.c06.prototype={
ged(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cD(new B.dE(w,C.cK,C.bF),$.a4())}return v},
giQ(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cD(new B.dE(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.ged(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giQ()
x.k1$=w
x.id$=0
this.R()},
ciA(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return E.bzN(v,An.xd,v,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.ds(u)
if(x==null)x=$.dq()
u=w.a
return new O.qK(u.c.a.c,u.d,new A.iED(x),new A.iEE(w),K.lu,v)},
ciB(){return new AS.t8(new A.iFc(this),new A.iFd(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cG(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bw(new A.iKf(this),null,this.a.c.a.c,null)}}
A.bYk.prototype={
h(d){var x,w,v=this,u=null,t=E.ds(d)
if(t==null)t=$.dq()
x=v.c.fO(v.e)
w=v.d
return B.J(u,!0,u,E.uU(u,new A.iit(v,d),!1,!1,u,B.d(w,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(x,u,u,u,u,u,u,u,u,u,t.b.ch.u(t.a.w),u,u,u,u,u)),!1,u,u,u,u,u,!0,u,!1,u,u,u,u,u,u,u,u,u,u,u,u,u,w,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.o,x)}}
A.bjA.prototype={
h(d){var x,w,v,u,t,s,r,q,p=null,o=E.ds(d)
if(o==null)o=$.dq()
x=o.a
w=o.d
v=w.a.hH(Av.aq)
u=this.c
t=u?0:-48
s=this.d
r=s?0:-48
q=x.r.C(0.7)
w=w.b
if(w==null)w=1
t=B.dI(r,new B.ad(new F.bl(x.c,p,p,p,new Z.pE(B.fo(new B.aj(v,v)),new B.at(q,w,C.O,-1))),C.S,p,p),p,p,0,0,t,p)
w=u?4:0
return B.ea(new B.ac(C.N,p,C.a0,C.C,B.a([t,new B.n(new B.K(0,w,0,s?4:0),this.e,p)],y.p),p),C.m,p)}}
A.aVm.prototype={
p(){return new A.c9n(this.$ti.l("c9n<1>"))}}
A.c9n.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nvs(t,w.e,new A.jGl(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aU3.prototype={
p(){return new A.c0A()}}
A.c0A.prototype={
gc0(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dn()
v=O.uj(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc0()
x.k1$=$.a4()
x.id$=0
this.R()},
h(d){return new B.bw(new A.iNf(this),null,this.gc0(),null)}}
A.Hs.prototype={
h(d){return B.b9(B.Q(B.bs(this.c,B7.Le),null,null),24,null)}}
A.bmo.prototype={
h(d){var x=null,w=E.ds(d),v=(w==null?$.dq():w).a,u=C.q.a5(C.d.ei(H.bh,new A.jN9(this)),3)
A:{if(0===u){w=v.as
break A}if(1===u){w=v.ay
break A}w=v.CW
break A}return B.b9(new B.ad(new F.bl(w,x,x,x,new Z.pE(C.nE,new B.at(v.r,1,C.O,-1))),C.S,x,x),14,x)}}
A.c5x.prototype={
h(d){var x,w,v,u=null,t=E.ds(d),s=(t==null?$.dq():t).a
if(N.bS(d)!==L.ab)t=C.ac
else{t=E.ds(d)
t=N.j8((t==null?$.dq():t).Q.b,!1,L.ab)}x=this.d
w=this.c
v=w?s.as:s.e
return A5.ls(u,u,u,u,C.aJ,new B.ai(v,u,A0.e3(w?s.ax:s.r,-1,C.O,1),u,u,u,u,C.V),t,u,x,u,u,u,u,u,x)}}
A.chU.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.ds(d)
if(q==null)q=$.dq()
x=q.b
w=s.d
v=s.e
u=q.a.x
t=y.p
return E.b0B(B.h(B.a([F.C(B.a([B.b6(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new F.au(1,C.R,B.d(w.toUpperCase(),r,r,r,r,r,r,r,r,r,x.at.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.d.d5(A4.a5),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),!1,r,s.f,w+", "+v,r)}}
A.VO.prototype={
xm(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=G.a_(x,0,y.h),v=J.P(w.a),w=w.b,u=new G.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.Z())
r.push(t.b.$1(t.a<x.length-1))}return E.bzL(r,null,s)},
xl(){return this.xm(!0)},
h(d){var x=null,w=B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return B.h(B.a([E.a3o(B.d(this.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),w),this.xm(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.drM.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.ds(a9)
if(a8==null)a8=$.dq()
x=a8.a
w=$.dn()
v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.iy9())
s=t<=0?60:C.i.a1(N.Tu(1,!0,t/60,0,0,2).d*60)
r=this.c
q=a8.b
p=x.x
o=B.d(r.aX(s),a7,a7,a7,a7,a7,a7,a7,a7,a7,q.ch.u(p),a7,a7,a7,a7,a7)
n=y.p
m=B.a([],n)
for(u=G.a_(u,0,y.S),l=J.P(u.a),u=u.b,k=new G.a0(l,u),j=y.O,q=q.at,i=this.e,h=x.w,g=r.a===H.ao,f=w.a,e=w.b,w=w.c;k.B();){d=k.c
d=d>=0?new B.v(u+d,l.gF()):B.M(B.Z())
a0=d.a
a1=d.b
d=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
d=r.gcr()[B.b5(d)-1]
a2=r.aX(a1)
a3=""+a0
a4=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a5=(g?H.cd[B.b5(a5)-1]:r.gcr()[B.b5(a5)-1])[0]}else{a5=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a5=g?H.cd[B.b5(a5)-1]:r.gcr()[B.b5(a5)-1]}a6=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a3=B.h(B.a([new F.bn(1,C.a8,new A.drA(a1/s,a4,new G.ax("today-day-slot-"+a3,j)),a7),new B.N(a5,a7,q.yz(a6.a===f&&a6.b===e&&a6.c===w?h:p,0),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new G.ax("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new F.bn(1,C.a8,new B.di(new B.fZ(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.b0B(B.h(B.a([o,F.R(F.C(m,C.k,A2.AJ,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),!1,K.iO,a7,a7,a7)}}
A.drA.prototype={
h(d){var x=null,w=E.ds(d),v=(w==null?$.dq():w).a
return B.Q(new B.u(14,x,new G.a5(new A.ixq(this,v,this.d?AK.rL(v.cx,B.a([v.e],y.Z),3.1):v.as),x),x),x,x)}}
A.brw.prototype={
gfi(){var x=this.d
return x===$?this.d=Ax.zK(new A.m_O()):x},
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
return B.ae(E.aXw(null,new A.m_v(r),p,y.y),$async$cG)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jz()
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
bv(d){return this.bmu(d)},
bmu(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bv=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cG(),$async$bv)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fh(null)
x=6
return B.ae($.aE.gpl(),$async$bv)
case 6:case 5:if(u.c!=null)u.a.c.fe(d)
case 1:return B.ap(v,w)}})
return B.aq($async$bv,w)},
dt(d){return this.cH6(d)},
cH6(d){var x=0,w=B.ar(y.H),v=this,u,t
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
case 3:if(f)v.a.c.fh(d)
return B.ap(null,w)}})
return B.aq($async$dt,w)},
hl(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===H.d7){v=v.as
v=(v==null?w:v.ghU())===!0&&x.a.c.jz()}else v=u
else v=u
else v=u
if(v){AB.wr()
v=x.gfi()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.n0S(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
ec(){var x=0,w=B.ar(y.H),v=this,u
var $async$ec=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(H.bj),$async$ec)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fe(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ec,w)},
i6(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.CW!=null)return
x=q.c
x.toString
o=new D.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.c)
for(v=0;v<4;++v){u=H.bJ[v]
t=new D.e(q.a.c.b.b)
w.push(new S.bV([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],p,p,new A.m0t(q,u),p,C.ap,p,!0,p))}w.push(new S.bV(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,A.lsT(q),p,C.ap,p,!0,p))
w.push(new S.bV(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,q.giq(),p,C.ap,p,!0,p))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.et()
w.push(new S.bV(t,p,p,q.gia(),p,C.ap,A_.ie(s,new B.cH(C.cT,!P.et(),!1,!1,r,C.aO),!0),!0,p))}E.o4M(w,x,o)},
giC(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.aa,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Y9(E.ta(B.b6(U.h4,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.et()
v=r+"  "+A_.ie(w,new B.cH(C.f9,!P.et(),!1,!1,v,C.aO),!0)
v=E.Y9(E.ta(B.b6(AD.r7,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,v,t),v)
r=v}return r},
jS(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.n9k(E.k3(B.d(N.T(v).ghR(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B2.v9,!1,t,s.gdU(),t),R.awC,x,w)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.cjd)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bw(new A.lZ6(this),null,this.a.c,null)}}
A.ee_.prototype={
h(d){var x,w=null,v=E.ds(d)
if(v==null)v=$.dq()
x=v.a
return B.J(w,w,w,F.C(B.a([B.b9(new B.ad(new F.bl(x.as,w,w,w,I.bal),C.S,B.Q(B.b6(B0.r8,w,w,x.at,w,w,w,w,w,w,w,18,w,w),w,w),w),36,w),new F.au(1,C.R,B.d("STINT",w,w,w,w,w,w,w,w,w,v.b.d,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,12,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aTf.prototype={
h(d){return new B.a6(!0,E.n9b(A.oKf(this.d),null,36,null),null)}}
A.bRp.prototype={
p(){return new A.edT(new B.al(null,y.t))}}
A.edT.prototype={
gfz(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oG()
w=O.uz(x,v.a.c,$.oay())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfz().m()
this.R()},
h(d){return new B.bw(new A.kNZ(this),null,this.gfz().b,null)}}
A.cmt.prototype={
p(){var x=null,w=y.z
return new A.brw(new F.cD(M.bw,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["a3l(A)","~(k0)","RG(c)","A(ha)","~()","bX<~>()","eI(c,D)","bqE(c,Y<V>,b?)","a5()","Y7<~>(b(c))","b8(c,cD,~()?)","a5(c,b?)","kb<l>(c,D)","ka<a8?>(c,b?)","NE(c)","aok(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","b0G()","bjA(c,x)","~(en)","b0R(c,cm)","b0C(c)","fg(c)","~(el)","~(ek)","hv(c,D)","ho(c,b?)","b0P(c,~(~()))","aU3(c)","~(ew?)","~(eS)","l(ef)","~(ef)","l(r,ff)","VO(c,iF<aX>)","~(bV)","CY(c)","a3p(b)","aoc(c,b?)","Y8(dC)","hv(c)"])
A.f0r.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.f0q.prototype={
$3(d,e,f){var x=null
return A.nRh(x,new E.bA6(e,x,x),x,e,x,x,this.a.d)},
$S:z+7}
A.eZ0.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.eZ_.prototype={
$3(d,e,f){var x=null,w=this.a
return A.nRh(x,new E.Y5(w.w,e,x,x),x,e,x,x,w.d)},
$S:z+7}
A.iED.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,w.b.at.u(w.a.x),C.a1,x,x,x,x)},
$S:59}
A.iEE.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?L.cf:L.f_
x=v.cX(x)
v=t[0]
return E.ogA(null,e.c,x,w,t[3],u,v)},
$S:z+15}
A.iFc.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iFd.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.R(E.NH(!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.ta(At.qc,x,f,!1,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+10}
A.iKf.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bw(new A.iJT(x,v),null,v,null)},
$S:12}
A.iJT.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Task details",f="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",e="Estimate (minutes)",d="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a0="Sch\xe4tzung (Minuten)",a1="Priority",a2="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a3="Priorit\xe4t",a4=this.a,a5=this.b,a6=a4.a.c.a.c.jG(a5.b.a),a7=a4.a.c.a.c,a8=a7.x===H.h8,a9=a5.b,b0=a5.c?a5.jl(new D.e(a7.b.b)):C.dE,b1=new A.iK7()
a7=B.d(new D.e(a4.a.c.a.c.b.b).j(g,f,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
a7=E.b0y(C.aC,N.T(b2).gdv(),a4.giw(),a7)
if(a8)x=a4.ciB()
else{x=a4.a.c.c
x.toString
w=P.et()
w=A_.ie(x,new B.cH(C.cT,!P.et(),!1,!1,w,C.aO),!0)
x=a5.ghU()?a4.a.c.gia():h
w=E.Y9(E.Ay(!1,B.d(new D.e(a4.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),Aq.pk,!1,h,x),w)
x=w}w=a4.a.c.a.c
v=w.b.b
u=new D.e(v).j(g,f,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
t=y.p
v=B.a([E.n9l(new A.iH1(a4),w.x.a,u,B.a([B.d(new D.e(v).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new D.e(v).pJ(a6.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],t))],t)
if(a8)v.push(a4.ciA())
else{w=E.f0v(B.d(a9.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),R.a6J)
u=new D.e(a4.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.NH(!1,a4.ged(),!0,h,b0.v(0,"title"),h,h,h,h,h,h,u,h,1,h,!1,new A.iH2(a4,a5),h,h,h,h,h)
s=new D.e(a4.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
s=E.NH(!1,a4.giQ(),!0,h,h,h,h,h,h,h,h,s,h,7,3,!1,new A.iH3(a4,a5),h,h,h,h,h)
r=new D.e(a4.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
q=B.U(2020,1,1,0,0,0,0)
p=B.U(2040,12,31,0,0,0,0)
p=E.nvi(b0.v(0,"due"),q,r,p,a5.gqG(),a9.f)
r=new D.e(a4.a.c.a.c.b.b).j(e,d,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a0)
q=b0.v(0,"estimate")
o=C.q.G(a9.r,5,480)
q=b1.$3$error(r,new B.a7(C.F,h,h,new B.u(220,h,E.nvo(480,5,new A.iH4(a5,a9),new D.e(a4.a.c.a.c.b.b).j(e,d,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a0),5,o),h),h),q)
o=a4.a.c.a.c.b.b
r=new D.e(o).j(a1,a2,"\u512a\u5148\u5ea6",a3)
o=new D.e(o).j(a1,a2,"\u512a\u5148\u5ea6",a3)
n=B.a([],y.K)
for(m=y.q,l=0;l<3;++l){k=K.j5[l]
j=new D.e(a4.a.c.a.c.b.b)
n.push(new E.NF(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=b1.$2(r,E.nvu(new A.iH5(a5,a9),n,o,a9.w,y.j))
o=new D.e(a4.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
n=B.a([],t)
for(m=a9.x.a,l=0;l<3;++l){i=H.hR[l]
j=new D.e(a4.a.c.a.c.b.b)
n.push(new E.bzJ(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iH6(a5,i),h))}o=b1.$2(o,new B.a7(C.F,h,h,Aa.i3(n,M.av,8,8),h))
n=a4.a.c.a.c.b.b
m=a9.z
n=B.a([new A.cCP(B.d(new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),a9.y,new A.iH8(a5,a9),h),new A.cDF(B.d(new D.e(n).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m,new A.iH9(a5,a9),h)],t)
if(m){m=a4.a.c.a.c.b.b
n.push(new A.bYk(new D.e(m),new D.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a9.Q,!1,new A.iHa(a5),h))}C.d.D(v,B.a([new B.a7(C.F,h,h,w,h),u,s,new G.a5(new A.iHb(a4,b0,a9,a5),h),p,q,r,o,E.bzL(n,h,h)],t))}return F.pL(!1,A.aom(B.h(v,C.k,h,C.b,C.j,24,C.c),x,720,!0,a7),new A.iHc(a4),y.X)},
$S:z+13}
A.iK7.prototype={
$3$error(d,e,f){var x=null,w=f!=null,v=B.a([new B.a6(!0,new E.Ek(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!0,w,x),x),e],y.p)
if(w)v.push(new E.I8(x,f,x,x,x))
return B.h(v,C.k,x,C.b,C.j,0,C.c)},
$2(d,e){return this.$3$error(d,e,null)},
$S:349}
A.iHc.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iH1.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B4.lo[d]
x.W()
return null},
$S:2}
A.iH2.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iH3.prototype={
$1(d){return this.b.oP(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iHb.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=this,k=null,j=e.b
if(j>=560){x=B.S(d,C.z)
x=x==null?k:x.gS()
w=(x==null?C.w:x).Z(1)<1.5}else w=!1
if(w)j=(j-16)/2
v=new A.iJA()
x=l.b
u=x.v(0,"project")
t=l.a
s=new D.e(t.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
r=l.c
q=y.s
p=B.a([],q)
for(o=0;o<3;++o)p.push(H.bh[o].a)
n=l.d
m=y.N
p=v.$2(u,E.n9e(t.a.c.a.c.gkX(),k,s,new A.iFN(n,r),p,r.d,m))
x=x.v(0,"assignee")
s=t.a.c.a.c.b.b
u=new D.e(s).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
s=new D.e(s).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
q=B.a([],q)
for(o=0;o<5;++o)q.push(H.bS[o].a)
return F.bc(M.L,B.a([new B.u(j,k,p,k),new B.u(j,k,v.$2(x,E.n9e(t.a.c.a.c.gkU(),s,u,new A.iFO(n,r),q,r.e,m)),k)],y.p),M.av,C.y,M.L,24,16,k)},
$S:z+6}
A.iJA.prototype={
$2(d,e){var x=null
return d==null?e:B.h(B.a([e,new E.I8(x,d,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
$S:925}
A.iFN.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:1}
A.iFO.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:1}
A.iH4.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oz(C.i.a1(d))
x.W()}},
$S:91}
A.iH5.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:z+18}
A.iH6.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iH8.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d)
x.W()
return null},
$S:23}
A.iH9.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iHa.prototype={
$1(d){var x=this.a
x.b=x.b.oE(d)
x.W()
return null},
$S:2}
A.iit.prototype={
$0(){return this.blx()},
blx(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new N.ew(C.q.cs(o,60),C.q.a5(o,60),0)
o=new A.iiy(q,p)
u=v.b
t=y.G
x=B.a2(u,C.aa,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.ae(E.n0K(o,u,B.a([new B.aI(new A.ii6(q,p),null)],y.p),null,s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.ae(E.aXw(null,new A.ii7(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.r.$1(r.a*60+r.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.iiy.prototype={
$1(d){return new A9.fg(new A.iil(this.a,this.b),null)},
$S:7}
A.iil.prototype={
$2(d,e){var x=this.a
return E.nvA(this.b.d,new A.iih(x,e),x.a)},
$S:z+26}
A.iih.prototype={
$1(d){if(d!=null)this.b.$1(new A.iid(this.a,d))},
$S:z+28}
A.iid.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ii6.prototype={
$1(d){var x=null
return E.Ay(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ihO(this.a,d))},
$S:z+35}
A.ihO.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.ii7.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.b0F(B.a([E.RF(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.ihZ(d)),E.Ay(!1,B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ihN(this.a,d))],y.p),u,!1,x,v)},
$S:z+2}
A.ihZ.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.ihN.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.kfQ.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d))},
$S:4}
A.llR.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iT()},
$S:96}
A.llP.prototype={
$1(d){return A.nkz(new A.llC(this.a))},
$S:106}
A.llC.prototype={
$1(d){var x=this.a
return new B.bw(new A.lln(x),null,x.a.c,null)},
$S:137}
A.lln.prototype={
$2(d,e){return new G.a5(new A.lkT(this.a),null)},
$S:z+11}
A.lkT.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vY(new A.lko(w,x),new A.lkp(),new A.lkq(w),new A.lkr(w,x),462,new A.lks(w),v,null,y.N)},
$S:z+12}
A.lks.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:61}
A.lkr.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.oAl(x),this.b)},
$S:7}
A.lkp.prototype={
$1(d){return E.n9g(d,null,y.H)},
$S:z+9}
A.lko.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new G.a5(new A.ljI(e,x),null),this.b)},
$S:89}
A.ljI.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c_Q(this.b,x,new G.ax(x,y.O))}return x},
$S:10}
A.lkq.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.b0y(C.aC,v,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===K.eq&&t.gjo().length!==0
x=B.b6(B_.v4,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.aom(A.oGm(AT.oY(E.bzN(v,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,1040,!1,s)},
$S:z+14}
A.lf3.prototype={
$0(){return A.nQ7(this.a)},
$S:0}
A.lgw.prototype={
$1(d){return d.lm()},
$S:z+1}
A.lhR.prototype={
$2(d,e){var x=null
return E.nve(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lhW(e),!0)},
$S:303}
A.lhW.prototype={
$1(d){return this.a.$0()},
$S:3}
A.liY.prototype={
$1(d){var x=this.a.a.c
new A.lhs(d).$1(x.c)
x.W()
return null},
$S:1}
A.lhs.prototype={
$1(d){return d.c=this.a},
$S:z+1}
A.liZ.prototype={
$0(){return this.a.a.c.oW()},
$S:0}
A.lj_.prototype={
$0(){var x=this.a.a.c
new A.lhr().$1(x.c)
x.W()
return null},
$S:0}
A.lhr.prototype={
$1(d){return d.a=K.fm},
$S:z+1}
A.lj0.prototype={
$0(){var x=this.a.a.c
new A.lhp(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lhp.prototype={
$1(d){return d.d=d.d.dW(B.cu([this.a],y.X))},
$S:z+1}
A.lj1.prototype={
$0(){var x=this.a.a.c
new A.lho(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lho.prototype={
$1(d){return d.e=d.e.dW(B.cu([this.a],y.X))},
$S:z+1}
A.lj3.prototype={
$0(){return this.a},
$S:z+16}
A.lj4.prototype={
$2(d,e){var x=this.a,w=x[e]
x=x.length-1
return new A.bjA(e===0,e===x,A.oz7(this.b,w,e<x),new G.ax("task-frame-row-"+w.a,y.O))},
$S:z+17}
A.l9t.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l9u.prototype={
$0(){var x=this.a,w=this.b
return A.bq_(x,w,new A.l95(x,w,this.c))},
$S:0}
A.l95.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c.y)},
$S:0}
A.l9v.prototype={
$0(){return A.nPW(this.a,this.b)},
$S:0}
A.l8m.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+3}
A.l8n.prototype={
$1(d){return d.y},
$S:z+3}
A.l8o.prototype={
$0(){var x=this.a,w=this.b
return A.bq_(x,w,new A.l81(x,w,this.c))},
$S:0}
A.l81.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c)},
$S:0}
A.l8p.prototype={
$0(){return A.eju(this.a,this.b)},
$S:0}
A.l8q.prototype={
$0(){return A.nPW(this.a,this.b)},
$S:0}
A.l9T.prototype={
$2(d,e){var x=this.a
return E.Y9(E.ta(Ap.nT,null,e.e,!1,x,null),x)},
$S:z+19}
A.lgh.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oH(this.b),u=w.gfi(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.n0S(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lg5(w,v))},
$S:0}
A.lg5.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oR(this.b)
x.z=w.giV()
x.W()
return null},
$S:0}
A.lfI.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=B.a([],y.p)
for(x=G.a_(H.bh,0,y.P),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=this.a;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
t.a=null
r=t.a=s.b
p.push(new E.a3l(new B.N(D.aW(r.b,u.a.c.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,new A.Hs(new A.bmo(r.a,q),q),q,new A.lfx(t,d),!1,s.a<2,q))}return E.bzL(p,q,q)},
$S:z+20}
A.lfx.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x.a)
return null},
$S:0}
A.lfJ.prototype={
$0(){return this.a.a.c.ow(this.b,this.c)},
$S:0}
A.leK.prototype={
$0(){return A.laC(this.a)},
$S:9}
A.ld9.prototype={
$1(d){return new A9.fg(new A.lcL(this.a,this.b),null)},
$S:z+21}
A.lcL.prototype={
$2(d,e){return B.h(B.a([new G.a5(new A.lch(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:126}
A.lch.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gS()
w=e.b/(x==null?C.w:x).Z(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.d)
for(q=y.n,p=0;p<3;++p){o=K.iX[p]
n=new D.e(x.a.c.b.b)
r.push(new E.BJ(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.f07(r,u,new A.lbE(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.x)
for(m=y.D,p=0;p<3;++p){o=K.j0[p]
l=new D.e(x.a.c.b.b)
n.push(new E.BJ(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.f07(n,u,new A.lbF(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=E.n9d(j,j,l.gkX(),r,new A.lbG(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bS[p].a)
return F.bc(M.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.n9d(j,j,x.a.c.gkU(),l,new A.lbH(t,q),n,j,t.d,k),j)],y.p),M.av,C.y,M.L,16,24,j)},
$S:z+6}
A.lbE.prototype={
$1(d){return this.b.$1(new A.laV(this.a,d))},
$S:z+22}
A.laV.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lbF.prototype={
$1(d){return this.b.$1(new A.laU(this.a,d))},
$S:z+23}
A.laU.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lbG.prototype={
$1(d){return this.b.$1(new A.laT(this.a,d))},
$S:17}
A.laT.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lbH.prototype={
$1(d){return this.b.$1(new A.laR(this.a,d))},
$S:17}
A.laR.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.ld8.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.RF(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lcM(w,d)),E.Ay(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lcN(this.a,w,d))],y.p)},
$S:195}
A.lcM.prototype={
$0(){A.nQ7(this.a)
this.b.$0()},
$S:0}
A.lcN.prototype={
$0(){var x=this.b.a.c
new A.lci(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lci.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+1}
A.m3R.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+24}
A.mbW.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+39}
A.mbV.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mbX.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mbo(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a3(u.c.$1(d),C.m,t,C.u,t,t,t,t,t,t,!1,C.x)
w=B.a([],y.p)
v=J.cw(r)
if(v.gaf(r)>1)C.d.D(w,v.qe(r,v.gaf(r)-1))
w.push(E.RF(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.mbp(d)))
if(v.gf9(r))w.push(v.gb5(r))
return E.b0F(w,x,!1,t,s)},
$S:z+2}
A.mbo.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mbp.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lxL.prototype={
$1(d){var x=this.a.a.c
x.w=A6.eM[d]
x.W()
return null},
$S:2}
A.lxM.prototype={
$0(){return new G.a5(new A.lxt(this.a,this.b,this.c),null)},
$S:z+8}
A.lxt.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(F.C(B.a([F.R(i,1),new B.u(280,n,A.nQA(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nQA(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.ds(m)
x=(m==null?$.dq():m).b
m=h.c
m.toString
m=E.ds(m)
if(m==null)m=$.dq()
i=h.a.c
w=i.jc(i.Q)
i=h.a.c
v=i.b.e
u=AX.vd(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
t=(i==null?C.w:i).Z(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gn4()
q=E.nvm(n,s,n,u.b,n,new D.e(i).ps(w,v),160*C.i.G(t,1,1.6),u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),n,n,n,n,n,n,n,n,n,x.at.u(m.a.x),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aX(v),n,n,n,n,n,n,n,n,n,x.r,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).oV(w,v),n,n,n,n,n,n,n,n,n,x.y,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(F.C(B.a([q,F.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oBH(h,h.a.c.Q))
i=A.lsT(h)
m.push(E.Ay(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),X.el,!1,n,i))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.oAX(h,l)
m=l?F.C(B.a([F.R(m,2),F.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.ox3(h)
if(m==null){m=B.a([new A1.hI(A.nOy(h),150,8,n),A.nOd(h)],k)
if(o!=null)m.push(o)
m.push(A.nNU(h,220))}else{i=B.aL(A.nOy(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A1.hI(i,150,8,n),new A1.hI(B.a([A.nOd(h),A.nNU(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lrE.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lrF.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.ds(p)
x=(p==null?$.dq():p).b.z
p=this.b
w=B.bd(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gS()
t=AZ.ks(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).oZ(q.Q,!0)
return B.d(t<=e.b?p:C.A.k9(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:98}
A.lrG.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lqX.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:113}
A.lqV.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:90}
A.lt6.prototype={
$0(){return A.ls9(this.a)},
$S:9}
A.lsy.prototype={
$1(d){return new A.aU3(this.a.a.c,this.b)},
$S:z+27}
A.lsx.prototype={
$1(d){var x=null
return B.a([E.Ay(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),X.el,!1,x,new A.lsk(this.a,d))],y.p)},
$S:200}
A.lsk.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ou(x.gc0())
if(x===!0)this.b.$1(!0)},
$S:0}
A.ltf.prototype={
$0(){return A.lwP(this.a)},
$S:9}
A.lxl.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.b0F(B.a([E.RF(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lx_(d)),E.Ay(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lx0(d))],y.p),x,!0,x,v)},
$S:z+2}
A.lx_.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lx0.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lqH.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t),r=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),q=u.$1(t),p=x.d,o=p.c
o.toString
o=E.ds(o)
return B.J(w,!0,w,E.uU(w,new A.lqq(t,p,v,x.e,u,x.f,x.r),!1,d,w,r,B.d(q,w,w,w,w,w,w,w,w,w,(o==null?$.dq():o).b.y,w,w,w,w,w)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:229}
A.lqq.prototype={
$0(){return this.blF()},
blF(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.mb4(new A.lqa(p,u,r),new A.lqb(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lqb.prototype={
$1(d){var x=this,w=x.f
return new A.aVm(x.b,x.c,x.d,x.e,new A.lq0(x.a,w),null,w.l("aVm<0>"))},
$S(){return this.f.l("aVm<0>(c)")}}
A.lq0.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lqa.prototype={
$1(d){var x=null
return B.a([E.Ay(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lq1(this.a,d))],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lq1.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lwl.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.cX("maya"),t=B.d(v.a.c.cX("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.uU(new A.aTf(u,x),x,!1,d,B.d(new D.e(v.a.c.b.b).j(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+0}
A.lwn.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=this.b,p=B.b6(AY.rb,x,x,q,x,x,x,x,x,x,x,x,x,x)
q=B.d(new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,B.dl(x,x,q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x),x,x,x,x,x)
return B.J(x,!0,x,E.uU(new A.Hs(p,x),A.oB5(t),!1,d,x,q,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:229}
A.lwo.prototype={
$1(d){var x=this.a
new A.lu4(x,d).$0()
x.W()
return null},
$S:z+29}
A.lu4.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lwp.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vw(d)},
$S:4}
A.lwq.prototype={
$1(d){var x=this.a
new A.lu2(x,d).$0()
x.W()
return null},
$S:8}
A.lu2.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lwr.prototype={
$1(d){return d.c},
$S:z+30}
A.lws.prototype={
$1(d){var x=this.a
new A.lu1(x,d).$0()
x.W()
return null},
$S:z+31}
A.lu1.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lwt.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:304}
A.lwu.prototype={
$1(d){var x=this.a
new A.lu0(x,d).$0()
x.W()
return null},
$S:3}
A.lu0.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lwv.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+32}
A.lww.prototype={
$1(d){var x=this.a
new A.lu_(x,d).$0()
x.W()
return null},
$S:8}
A.lu_.prototype={
$0(){return this.a.e=C.i.a1(this.b*60)},
$S:0}
A.lwF.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,new E.b0J(B.a([w?"Cmd":"Ctrl",d],y.s),x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:173}
A.lut.prototype={
$1(d){var x=null
return E.uU(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"))},
$S:z+0}
A.luu.prototype={
$1(d){var x=null
return E.uU(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"))},
$S:z+0}
A.luv.prototype={
$1(d){var x=null
return E.uU(I.fq2,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,8,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+0}
A.luw.prototype={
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
A.iNf.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc0(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qM(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.nvj($.dn(),p.v(0,"start"),m,u,o,l,q.gpC(),n),E.bzL(B.a([new A.bYk(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,!1,new A.iMS(t),u)],k),u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(new E.I8(u,x,u,u,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.a)
for(m=y.W,w=0;w<3;++w){v=H.bh[w]
n.push(new E.BJ(v.a,new B.N(D.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.f07(n,o,new A.iMT(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.NH(!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,s,u,5,2,!1,new A.iMU(t),u,u,u,u,u))
return B.h(k,C.k,u,C.b,C.f,16,C.c)},
$S:85}
A.iMS.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.iMn(x,d).$0()
w.W()
return null},
$S:2}
A.iMn.prototype={
$0(){return this.a.gc0().c=this.b},
$S:0}
A.iMT.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.iMm(x,d).$0()
w.W()
return null},
$S:1}
A.iMm.prototype={
$0(){return this.a.gc0().d=this.b},
$S:0}
A.iMU.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.iMl(x,d).$0()
w.W()
return null},
$S:1}
A.iMl.prototype={
$0(){return this.a.gc0().e=this.b},
$S:0}
A.lO_.prototype={
$0(){return new G.a5(new A.lMX(this.a),null)},
$S:z+8}
A.lMX.prototype={
$2(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=B.S(a5,C.z)
a4=a4==null?a3:a4.gS()
x=(a4==null?C.w:a4).Z(1)
w=a6.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===H.ao?"\u060c ":" \xb7 "
a4=this.a
t=a4.a.c.gnN()
s=new D.e(a4.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=A.elk(a4,1)
q=y.Y
p=B.a([],q)
if(t.length===0)p.push(new A.lMe(a4))
for(o=t.length,n=0;n<t.length;t.length===o||(0,B.H)(t),++n)p.push(new A.lMf(a4,t[n]))
p.push(new A.lMg(a4,t))
m=new A.VO(s,r,p,AM.il)
l=a4.a.c.gnZ()
s=new D.e(a4.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
r=A.elk(a4,v?3:2)
p=B.a([],q)
if(l.length===0)p.push(new A.lMh(a4))
for(o=G.a_(l,0,y._),k=J.P(o.a),o=o.b,j=new G.a0(k,o);j.B();){i={}
h=j.c
h=h>=0?new B.v(o+h,k.gF()):B.M(B.Z())
i.a=i.b=null
i.b=h.a
i.a=h.b
p.push(new A.lMj(i,a4))}p.push(new A.lMk(a4))
g=new A.VO(s,r,p,A3.ny)
f=a4.a.c.gmJ()
s=new D.e(a4.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
r=A.elk(a4,v?4:5)
p=B.a([],q)
if(f.length===0)p.push(new A.lMl(a4))
for(o=f.length,n=0;n<f.length;f.length===o||(0,B.H)(f),++n)p.push(new A.lMm(f[n],a4))
e=new A.VO(s,r,p,A3.nA)
s=new D.e(a4.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=A.elk(a4,v?2:3)
q=B.a([],q)
for(n=0;n<5;++n)q.push(new A.lMn(H.bS[n],a4))
d=new A.VO(s,r,q,A3.m9)
s=a4.a.c.jw(H.iS)
a0=O.lm(new A.lMo(a4,v,u),a4.a.c.a.e.$0(),s,y.k)
s=new A.lNm()
a1=new G.cp(A.oDy(a4),a4.w)
a2=new G.cp(A.oDU(a4),a4.y)
r=a4.a.c.b.b
q=$.dn()
p=new D.e(r).gcr()[B.b5(q)-1]
o=r===H.ao?"\u060c ":" \xb7 "
q=new D.e(r).hI(q)
r=a4.c
r.toString
r=E.ds(r)
if(r==null)r=$.dq()
k=a4.c
k.toString
k=E.ds(k)
if(k==null)k=$.dq()
k=B.d((p+o+q).toUpperCase(),a3,a3,a3,a3,a3,a3,a3,a3,a3,r.b.at.u(k.a.x),a3,a3,a3,a3,a3)
r=new D.e(a4.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a4.c
q.toString
q=E.ds(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a3,a3,a3,B.d(r,a3,a3,a3,a3,a3,a3,a3,a3,a3,(q==null?$.dq():q).b.c,a3,a3,a3,a3,a3),!1,a3,a3,a3,a3,a3,!1,a3,!1,a3,a3,!0,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.o,a3)],p),C.v,a3,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([Y.lT(a3,B.a([new Y.fu(a3,a3,B.a([a1,C.an,a2],p))],y.T),A2.nY,T.dC,T.fE),A.oCN(a4,m,d,t.length!==0),F.C(B.a([F.R(s.$1(B.a([g,e],p)),1),F.R(a0,1)],p),C.v,a3,C.b,C.j,24,a3,a3)],p))
else C.d.D(q,B.a([a1,a2,B.iy(m,a4.x,a3,a3),g,d,a0,e],p))
return s.$1(q)},
$S:10}
A.lMe.prototype={
$1(d){var x=null
return E.uU(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lMf.prototype={
$1(d){return A.oD0(this.a,this.b,d)},
$S:58}
A.lMg.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).nY(new B.aV(t,new A.lKZ(),B.aN(t).l("aV<1>")).gaf(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.uU(I.fqa,new A.lL_(w),!1,d,v,u,x)},
$S:z+0}
A.lKZ.prototype={
$1(d){return d.y},
$S:z+3}
A.lL_.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lMh.prototype={
$1(d){var x=null
return E.uU(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lMj.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aW(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.uU(new A.Hs(new A.bmo(w,t),new G.ax("today-blocks-lead-"+r,y.O)),t,!1,d,B.d(new D.e(v).nM(q)+A.ni5(s)+s.a.c.c4(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:58}
A.lMk.prototype={
$1(d){var x=null,w=this.a
return E.uU(I.fql,new A.lKY(w),!1,d,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+0}
A.lKY.prototype={
$0(){return this.a.bv(H.fa)},
$S:0}
A.lMl.prototype={
$1(d){var x=null
return E.uU(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lMm.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aW(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.uU(new A.Hs(Ag.Cc,new G.ax("today-later-lead-"+w.a,y.O)),new A.lKW(v,w),!1,d,B.d(new D.e(u).gcr()[B.b5(w.f)-1]+A.ni5(v)+v.a.c.c4(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+0}
A.lKW.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lMn.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aW(u,q)
q=B.d(D.aW(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jk(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aW(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.uU(new A.aTf(x,new G.ax("today-team-lead-"+t,y.O)),v,!1,d,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+0}
A.lMo.prototype={
$2(d,e){var x,w,v,u,t,s,r=this.a,q=new D.e(r.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p=A.elk(r,this.b?5:4),o=B.a([],y.Y)
if(J.fh(r.a.c.z.a[0]))o.push(new A.lKU(r))
for(x=G.a_(r.a.c.z.a[0],0,y.m),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=this.c;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
t.a=t.b=null
t.b=s.a
t.a=s.b
o.push(new A.lKV(t,r,u,e))}return new A.VO(q,p,o,B8.pL)},
$S:z+33}
A.lKU.prototype={
$1(d){var x=null
return E.uU(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lKV.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=U.cW
break
case 1:x=AI.lH
break
case 2:x=Ah.zf
break
case 3:x=Ab.kD
break
default:x=t}x=B.b6(x,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=u.b
v=w.a.c
p=B.d(new D.e(v.b.b).l5(q,v.cX(p[3])),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=w.a.c.b.b
s=s.a.a
v=D.aW(s[4],w)
s=s[0]
q=u.d.b
q.toString
q=new D.e(w).oS(s,q)
return E.uU(new A.Hs(x,new G.ax("today-feed-lead-"+r,y.O)),t,!1,d,B.d(v+u.c+B.jF(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t)},
$S:z+0}
A.lNm.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lF5.prototype={
$3$level(d,e,f){var x=f?T.fE:T.m6
return Y.lT(null,B.a([new Y.fu(null,null,B.a([d,C.an,e],y.p))],y.T),A2.nY,T.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:170}
A.lH6.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+3}
A.lHx.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.aXw(null,new A.lI8(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giV()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lI8.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=B.d(o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),m=q.b,l=B.a([E.RF(B.d(new D.e(m.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,new A.lHH(d))],y.p),k=new D.e(m.a.c.b.b).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"),j=q.c,i=C.i.G(j,1,1.6)
j=j>1.4?3:5
x=B.a([],y.c)
for(w=q.d,v=w.length,u=y.s,t=0;t<w.length;w.length===v||(0,B.H)(w),++t){s=w[t]
r=m.a.c
x.push(new S.bV(D.aW(s.b,r.b.b),p,p,p,p,B.a([r.c4(s.d)],u),p,!0,s.a))}return E.b0F(l,B.J(p,p,p,E.nvf(!0,x,k,52*i*j,new A.lHI(d),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p),!1,p,n)},
$S:z+2}
A.lHH.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lHI.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+34}
A.lGy.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).ob(s)
u=new D.e(u.a.c.b.b).oK(x)
t=w.e
t=w.d?t.w:t.x
return new B.hf(B.J(v,v,v,AC.cK(C.F,B.d(x,K.ji,v,v,v,v,v,v,v,v,w.c.f.v6(t,A4.a5,44,1.1),v,C.U,v,v,v),As.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lH7.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:76}
A.lH8.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.Ay(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Aj.G5,!1,A8.hI,s.goq())
s=u.b.length===0
x=s?t:u.c
w=E.k3(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.G1,!1,A8.i1,x,t)
if(u.d)v=A7.tr(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.Ay(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.G0,!1,t,s)}s=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lJR.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gS()
x=(o==null?C.w:o).Z(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dI(v.gj7().length)
t=new D.e(o.a.c.b.b).aX(this.b)
v=o.a.c.b.b
s=new A.chU(AN.lG,new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lJH(o),Ad.w6)
r=new A.chU(Ab.kD,new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lJI(o),Ad.w7)
q=new A.drM(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new Az.eb(F.C(B.a([F.R(s,1),F.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(F.R(q,1))
else o.push(new B.u(p,148*C.i.G(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lJH.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lJI.prototype={
$0(){return this.a.bv(H.fa)},
$S:0}
A.lFs.prototype={
$0(){var x=this.b
return this.a.a.c.iP(B.a([x.a],y.s),!x.y)},
$S:0}
A.jN9.prototype={
$1(d){return d.a===this.a.c},
$S:93}
A.iy9.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ixq.prototype={
$2(d,e){var x,w=null,v=this.b,u=A0.e3(v.f,-1,C.O,1),t=this.a,s=t.c
if(s<=0)t=B6.of
else{x=e.d
x=C.i.G(x*s,14,x)
t=t.d?w:A0.e3(v.ax,-1,C.O,1.5)
t=new B.u(14,x,new B.ad(new B.ai(this.c,w,t,w,w,w,w,C.V),C.S,w,w),w)}return new B.ad(new B.ai(v.e,w,u,w,w,w,w,C.V),C.S,new B.a7(Ao.be,w,w,t,w),w)},
$S:242}
A.m_O.prototype={
$1(d){return new E.a3p(d,null)},
$S:z+36}
A.m_v.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.b0F(B.a([E.RF(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.m_3(d)),E.k3(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.m_4(d),x),E.Ay(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.m_6(d))],y.p),u,!1,x,v)},
$S:z+2}
A.m_3.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.m_4.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.m_6.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m0t.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lZ6.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="maya",i="Fieldwork Studio",h=this.a,g=h.a.c
if(!g.f){g=g.b.b
x=B.d(new D.e(g).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
return A.aom(E.n9k(E.Ay(!1,B.d(new D.e(g).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,new A.lYF(h)),R.cjj,k,x),k,1040,!0,k)}g=B.a([],y.f)
for(x=G.a_(B.a([new B.v(h.w,L.aG),new B.v(h.x,L.bp),new B.v(h.y,L.bp),new B.v(h.z,L.aG)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=u.a
s=u.b
u=h.a.c.b.b
g.push(new E.a3q(s.a,new D.e(u).gki()[t].a,new D.e(u).gki()[t].b,s.b))}x=h.a.c
w=x.CW
v=B.a([],y.J)
for(r=0;r<4;++r){u=H.bJ[r].a
q=Ai.rr[u]
p=new D.e(h.a.c.b.b)
v.push(new E.aoh(new B.c4(q,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)))}u=h.a.c
q=u.r
p=u.as
o=new D.e(u.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
u=u.cX(j)
n=h.a.c.cX(j)
m=B.d(h.a.c.cX(j),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=h.a.c
u=B.J(k,!0,k,E.uU(new A.aTf(n,k),new A.lYG(h),!1,!1,B.d(new D.e(l.b.b).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k),!1,k,k,k,k,k,!0,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,o+", "+u,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,k)
switch(l.r.a){case 0:o=A.oEc(h)
break
case 1:o=A.oAp(h)
break
case 2:o=A.oBz(h)
break
case 3:o=A.oBl(h)
break
default:o=k}return E.nvB(E.f_Z(new G.a5(new A.lYH(h),k),o,v,I.fsK,E.o3f(),new A.lYI(h),q.a,p==null,u),x.gpF(),w,g)},
$S:12}
A.lYF.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fe(H.bj)
return null},
$S:0}
A.lYI.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.lYH.prototype={
$2(d,e){var x,w=null,v="Add entry",u="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",t="\u8a18\u9332\u3092\u8ffd\u52a0",s="Eintrag hinzuf\xfcgen",r=this.a,q=r.a
if(e.b<120){q=q.c.b.b
x=new D.e(q).j(v,u,t,s)
q=new D.e(q).j(v,u,t,s)
x=E.Y9(E.ta(X.el,w,A.lsT(r),!0,q,w),x)
r=x}else{r=A.lsT(r)
r=E.Ay(!1,B.d(new D.e(q.c.b.b).j(v,u,t,s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),X.el,!1,w,r)}return r},
$S:930}
A.lYG.prototype={
$0(){return this.a.bv(H.o5)},
$S:0}
A.kNZ.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfz().b,u=new A.kO_(w),t=new A.kO0(v),s=t.$1(C.ae),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.I
break}return E.nva(q,new A.kNW(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kNX(u),new A.kNY(u),K.ia,s,"Stint")},
$S:z+37}
A.kO_.prototype={
$1(d){var x=this.a
return new A.cmt(x.gfz(),x.e)},
$S:7}
A.kO0.prototype={
$1(d){var x=this.a,w=E.o58(x.r,x.f,d)
if(x.c){x=w.b
return E.RJ(w.b0,w.c6,w.Y,w.M,w.dJ,w.cJ,w.CW,w.at,w.rx,w.y1,w.c1,w.fn,w.k3,w.p1,w.x1,w.a,w.A,null,w.f,w.y2,w.aJ,Bf.i_,w.b3,w.a8,w.am,w.U,w.e,w.e1,w.as,w.k2,w.w,w.z,w.ah,w.ch,w.fy,w.dx,w.r,w.db,w.xr,w.x2,w.cv,w.dn,w.fx,w.RG,w.Q,w.cw,w.id,w.go,w.da,w.cF,w.br,w.ax,w.p4,w.k4,w.R8,w.bm,w.ba,w.bW,w.bP,w.co,w.aD,w.p2,w.fr,w.x,w.d,w.ak,w.eX,w.p3,w.e8,w.cy,w.be,w.cf,w.fR,w.cz,w.bH,w.ok,w.bZ,w.aB,w.k1,w.b7,w.y,w.ay,w.dy,x,w.ry,w.bd,w.cB,w.cx,w.bN,w.bk,w.to)}return w},
$S:z+38}
A.kNX.prototype={
$1(d){return B.a([A.nkz(this.a)],y.g)},
$S:152}
A.kNY.prototype={
$1(d){return A.nkz(this.a)},
$S:106}
A.kNW.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oF(!0,q)
r=this.a
x=B.az(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cH(C.cT,!u,!1,!1,u,C.aO),new A.kNU(r))}e.toString
return new O.ho(s,B.hy(Be.Dr(new AE.hx(x,e,t),new A.kNV(r)),q),t)},
$S:z+25}
A.kNV.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i6()},
$S:0}
A.kNU.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.mcC.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127};(function installTearOffs(){var x=a._instance_0u
x(A.c06.prototype,"giw","cd",5)
var w
x(w=A.brw.prototype,"gia","hl",4)
x(w,"giq","ec",5)
x(w,"gkT","i6",4)})();(function inheritance(){var x=a.inheritMany
x(B.i,[A.cDF,A.cCP,A.bqE,A.bYk,A.bjA,A.Hs,A.bmo,A.c5x,A.chU,A.VO,A.drM,A.drA,A.ee_,A.aTf])
x(B.dR,[A.f0r,A.eZ0,A.iit,A.iid,A.ihO,A.ihZ,A.ihN,A.lf3,A.liZ,A.lj_,A.lj0,A.lj1,A.lj3,A.l9t,A.l9u,A.l95,A.l9v,A.l8o,A.l81,A.l8p,A.l8q,A.lgh,A.lg5,A.lfx,A.lfJ,A.leK,A.laV,A.laU,A.laT,A.laR,A.lcM,A.lcN,A.mbp,A.lxM,A.lrE,A.lrG,A.lt6,A.lsk,A.ltf,A.lx_,A.lx0,A.lqq,A.lq1,A.lu4,A.lu2,A.lu1,A.lu0,A.lu_,A.jGc,A.iMn,A.iMm,A.iMl,A.lO_,A.lL_,A.lKY,A.lKW,A.lHx,A.lHH,A.lJH,A.lJI,A.lFs,A.m_3,A.m_4,A.m_6,A.m0t,A.lYF,A.lYG,A.kNV,A.kNU])
x(B.d7,[A.f0q,A.eZ_,A.iFc,A.iFd,A.iK7,A.iH1,A.iH2,A.iH3,A.iFN,A.iFO,A.iH4,A.iH5,A.iH6,A.iH8,A.iH9,A.iHa,A.iiy,A.iih,A.ii6,A.ii7,A.kfQ,A.llR,A.llP,A.llC,A.lks,A.lkr,A.lkp,A.lkq,A.lgw,A.lhW,A.liY,A.lhs,A.lhr,A.lhp,A.lho,A.l8m,A.l8n,A.lfI,A.ld9,A.lbE,A.lbF,A.lbG,A.lbH,A.ld8,A.lci,A.mbW,A.mbV,A.mbX,A.mbo,A.lxL,A.lqX,A.lqV,A.lsy,A.lsx,A.lxl,A.lqH,A.lqb,A.lq0,A.lqa,A.lwl,A.lwn,A.lwo,A.lwp,A.lwq,A.lwr,A.lws,A.lwt,A.lwu,A.lww,A.lwF,A.lut,A.luu,A.luv,A.jGl,A.iMS,A.iMT,A.iMU,A.lMe,A.lMf,A.lMg,A.lKZ,A.lMh,A.lMj,A.lMk,A.lMl,A.lMm,A.lMn,A.lKU,A.lKV,A.lNm,A.lF5,A.lH6,A.lI8,A.lHI,A.lGy,A.jN9,A.m_O,A.m_v,A.lYI,A.kO_,A.kO0,A.kNX,A.kNY,A.mcC])
x(B.k,[A.c_Q,A.aVm,A.aU3,A.bRp,A.cmt])
x(B.m,[A.c06,A.c9n,A.c0A,A.brw,A.edT])
x(B.dV,[A.iED,A.iEE,A.iKf,A.iJT,A.iHc,A.iHb,A.iJA,A.iil,A.lln,A.lkT,A.lko,A.ljI,A.lhR,A.lj4,A.l9T,A.lcL,A.lch,A.m3R,A.lxt,A.lrF,A.lwv,A.luw,A.iNf,A.lMX,A.lMo,A.lH7,A.lH8,A.lJR,A.iy9,A.ixq,A.lZ6,A.lYH,A.kNZ,A.kNW])})()
B.cz(b.typeUniverse,JSON.parse('{"bqE":{"i":[],"b":[]},"cDF":{"i":[],"b":[]},"cCP":{"i":[],"b":[]},"c_Q":{"k":[],"b":[]},"bjA":{"i":[],"b":[]},"aVm":{"k":[],"b":[]},"aU3":{"k":[],"b":[]},"c0A":{"m":["aU3"]},"VO":{"i":[],"b":[]},"brw":{"m":["cmt"]},"bRp":{"k":[],"b":[]},"cmt":{"k":[],"b":[]},"c06":{"m":["c_Q"]},"bYk":{"i":[],"b":[]},"c9n":{"m":["aVm<1>"]},"Hs":{"i":[],"b":[]},"bmo":{"i":[],"b":[]},"c5x":{"i":[],"b":[]},"chU":{"i":[],"b":[]},"drM":{"i":[],"b":[]},"drA":{"i":[],"b":[]},"ee_":{"i":[],"b":[]},"aTf":{"i":[],"b":[]},"edT":{"m":["bRp"]}}'))
var y=(function rtii(){var x=B.L
return{Q:x("eS"),u:x("b0D"),q:x("NF<en>"),W:x("BJ<l>"),D:x("BJ<ek>"),n:x("BJ<el>"),k:x("aX"),I:x("e2"),Z:x("o<f>"),J:x("o<aoh>"),o:x("o<a3m>"),K:x("o<NF<en>>"),a:x("o<BJ<l>>"),x:x("o<BJ<ek>>"),d:x("o<BJ<el>>"),V:x("o<RI>"),f:x("o<a3q>"),R:x("o<fM>"),e:x("o<cG>"),E:x("o<de>"),c:x("o<bV>"),C:x("o<ej>"),U:x("o<+(dN<m<k>>,jv)>"),g:x("o<d5<@>>"),s:x("o<l>"),T:x("o<fu>"),p:x("o<b>"),L:x("o<bf?>"),Y:x("o<b(A)>"),r:x("al<fk>"),z:x("al<m<k>>"),F:x("al<c0A>"),t:x("al<brw>"),w:x("eT"),j:x("en"),G:x("ew"),b:x("+(dN<m<k>>,jv)"),P:x("+id,name(l,+(l,l,l,l))"),m:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),cl:x("h_"),aa:x("ef"),N:x("l"),B:x("ek"),A:x("el"),v:x("lE<l>"),O:x("ax<l>"),l:x("b"),h:x("b(A)"),y:x("A"),i:x("r"),S:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.bal=new Z.pE(C.B1,C.p)
I.cjd=new E.aon(null,56,null)
I.fpX=new A.c5x(!0,10,AJ.kR)
I.fq2=new A.Hs(Au.xc,null)
I.fqa=new A.Hs(Ae.v8,AO.oS)
I.fql=new A.Hs(Af.rc,null)
I.fsK=new A.ee_(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pfb","oay",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.nqr(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["HhkPPUG31gr6Kzu8UBN/HX5a9ds="]=a.current})($__dart_deferred_initializers__);