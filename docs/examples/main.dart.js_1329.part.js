((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Z,Ae,Af,Ag,Ah,A4,G,U,Ai,Aj,V,Ak,Al,Am,An,Ao,Ap,Aq,Ar,W,As,A={
nQP(d,e,f,g,h,i,j){return new A.bqu(g,j,i,f,d,e,h,null)},
cD8:function cD8(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
f02:function f02(d,e){this.a=d
this.b=e},
f01:function f01(d){this.a=d},
cCi:function cCi(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
eYC:function eYC(d,e){this.a=d
this.b=e},
eYB:function eYB(d){this.a=d},
bqu:function bqu(d,e,f,g,h,i,j,k){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.a=k},
nO4(d){var x,w,v,u,t,s=null,r=Q.we(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aX(q)
w=new D.e(d.a.c.b.b).mF(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aX(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=L.dS
break A}t=L.eR
break A}r=A.n8W(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aX(o)
u=new D.e(d.a.c.b.b).mF(o)
return B.a([r,A.n8W(s,s,new D.e(d.a.c.b.b).pZ(n),w,s,x,u)],y.V)},
owt(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpz(),t)
x=A.n8W(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nNK(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wc(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glb()
s=Q.wd(s)
return B.h(B.a([E.a3i(x,B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.b0u(new E.bzC(t.c,t.a,t.b,p,0,60,r,s,x),!1,x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nNq(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.ds(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dq():m).b.y,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.ds(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dq():m).b.y,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wa(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bzK(n,m,new A.kft(d),new D.e(x.b.b).glb(),Q.wb(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.a3i(w,B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),E.b0u(p,!1,w,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
ozP(d){var x=null
return AU.vG(B.J(x,x,x,B.tS(C.m,x,d.f,C.dZ,B.uK(),new A.lls(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.llu(d),y.H)},
ozq(d){return new A.leH(d)},
nPF(d){var x
d.e.fK(M.ds)
x=d.a.c
new A.lg9().$1(x.c)
x.W()},
ozL(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.c,j=l.gjo(),i=J.hg(d.a.c.z.a[3])&&k.gne()
l=d.a.c
x=l.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b0r(B.a([E.Y5(E.t9(B.b6(AR.qa,m,m,m,m,m,m,m,m,m,m,m,m,m),m,l.gdU(),!1,x,m),x),d.giC()],v),m,m,w)
t=new A.lhu()
w=d.a.c.b.b
x=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(m,m,m,E.nv5(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),m,new A.liB(d)),!1,m,m,m,m,m,!1,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,x,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)
w=A.oz9(d)
l=k.gj_()
s=d.a
if(l===0)l=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{l=s.c.b.b
l=new D.e(l).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(l).dI(k.gj_())+")"}w=E.k2(B.d(l,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),V.G0,!1,m,w,m)
l=d.a.c
s=l.e
r=B.b6(s?U.es:Al.tw,m,m,m,m,m,m,m,m,m,m,m,m,m)
l=l.b.b
l=B.a([x,A7.tq(w,m,m,8,E.k2(B.d(s?new D.e(l).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(l).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),r,!1,m,new A.liC(d),m),8)],v)
if(k.gj_()>0){x=B.a([],v)
w=k.a
if(w!==K.fl)x.push(t.$2(new D.e(d.a.c.b.b).tk(w),new A.liD(d)))
for(w=k.d,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.c4(s),new A.liE(d,s)))}for(w=k.e,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.cW(s),new A.liF(d,s)))}l.push(Aa.i3(x,M.av,8,8))}if(d.a.c.e)l.push(A.oyj(d))
x=d.a
if(i){w=B.b6(Am.ze,m,m,m,m,m,m,m,m,m,m,m,m,m)
s=x.c
r=s.b.b
q=B.d(new D.e(r).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
p=B.d(new D.e(r).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
o=A.ozq(d)
n=E.bzA(E.k2(B.d(new D.e(r).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),m,!1,m,o,m),w,p,q)
w=s}else{w=B.b6(V.FU,m,m,m,m,m,m,m,m,m,m,m,m,m)
s=x.c
r=s.b.b
q=B.d(new D.e(r).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
n=E.bzA(m,w,B.d(new D.e(r).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),q)
w=s}x.toString
if(w.y!==K.eq){l=B.aL(l,y.l)
l.push(d.jS(new A.liH(n)))
return E.n8U(A.aoh(B.h(l,C.k,m,C.b,C.j,16,C.c),m,1040,!0,u),w.gdU())}l=B.aL(l,y.l)
x=j.length
if(x===0)l.push(n)
else l.push(E.a3i(m,B.d(new D.e(d.a.c.b.b).oj(x),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)))
return E.n8U(A.aoh(B1.t8(0,m,C.m,m,C.u,m,M.h5,m,m,m,!1,m,C.x,!1,B.a([new B9.oc(B.h(l,C.k,m,C.b,C.j,16,C.c),m),Ba.Jh(new A.liI(j,d),j.length,m),Bb.a0a],v)),m,1040,!1,u),w.gdU())},
oyj(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nP9(d,W.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.f06(B.d(new D.e(m.b.b).on(W.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),R.awj),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bc(M.L,B.a([m,E.RC(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.gom())],w),M.ax,C.y,M.L,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mz(o)
q.D(0,r.d)
r=new W.lE(q,u).gaf(0)===0?p:s.c
v.push(new E.CV(R.a1g,r,s.a,s.d,s.f,p,!1,p))}return B.h(B.a([x,E.n8P(v,!1,m)],w),C.k,p,C.b,C.j,8,C.c)},
oyx(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cs([p],o),m=d.a.c
if(m.e)x=W.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.Hp(new E.Y1(x,C.n,q,q),q):new A.aT8(o.cW(e.e),q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c4(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
v=B.d(m+u+new D.e(v).hI(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=f&&d.a.c.e
t=E.uT(new B.a6(!0,o,q),new A.l96(d,e),x,m,v,w,q)
o=d.a.c
if(o.e)t=new B.cU(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=o.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=E.nv9(t,B.a([new Ac.ej(m,q,new A.l97(d,n,e),!1,q),new Ac.ej(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.l98(d,n),!0,q)],y.C))
if(d.a.c.e)return s
r=F.C(B.a([F.R(s,1),new B.n(AQ.mh,A.oyH(d,n,p),q)],y.p),C.h,q,C.b,C.j,0,q,q)
if(!f)return r
p=d.c
p.toString
p=E.ds(p)
return new B.ad(new B.ai(q,q,new B.c6(C.p,C.p,new B.at((p==null?$.dq():p).a.f,1,C.O,-1),C.p),q,q,q,q,C.V),C.cM,r,q)},
nP9(d,e){var x,w,v,u,t=null,s=e.gf9(e)&&J.n8(d.a.c.z.a[3],new A.l8_(e)).cK(0,new A.l80()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
u=B.b6(s?Ak.L2:U.cW,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new E.a3g(x,new A.l81(d,e,s),u,!1),new E.a3g(B.d(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.l82(d,e),B.b6(B3.v3,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.a3g(B.d(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.l83(d,e),B.b6(AP.nj,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.o)},
oyH(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===H.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.nv_(new A.l9w(t+s+f),A.nP9(d,e),u)},
bpQ(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpQ=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cG(),$async$bpQ)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpQ,w)},
nPt(d,e){return A.bpQ(d,e,new A.lfV(d,e))},
ej5(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ej5=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.maI(null,new A.lfl(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ej5)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpQ(d,e,new A.lfm(d,e,u)),$async$ej5)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ej5,w)},
laf(d){return A.oyT(d)},
oyT(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$laf=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.maI(new A.lcM(u,d),new A.lcN(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$laf)
case 2:return B.ap(null,w)}})
return B.aq($async$laf,w)},
oz9(d){return new A.lem(d)},
oFM(d){return new G.a5(new A.m3u(d),null)},
maI(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mby(x,i))
if(v==null)v=C.aC
return E.n0n(new A.mbz(e),g,v,u,w,i)}return E.aXp(u,new A.mbA(d,h,e,f,i),g,i)},
lqT(d,e,f){var x,w,v,u,t=null,s=E.a3i(t,B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=G.a_(f,0,y.h),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
q.push(u.b.$1(u.a<f.length-1))}return B.h(B.a([s,E.bzy(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
oAZ(d){var x,w,v,u,t,s,r=null,q="Zeiterfassung",p=d.a.c,o=p.w
p=new D.e(p.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q)
x=y.p
w=B.a([],x)
for(v=0;v<2;++v){u=A6.eL[v]
t=new D.e(d.a.c.b.b)
w.push(new B.N([t.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),t.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][u.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}s=E.n8Y(new A.lxo(d),o.a,p,w)
p=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=E.b0r(B.a([d.giC()],x),r,r,p)
return A.aoh(d.jS(new A.lxp(s,d,o)),r,1136,!0,p)},
nQ7(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qg(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Y5(E.t9(B.b6(AV.r9,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lrh(d),!1,x,v),x)
w=F.R(B.J(v,v,v,new B.a6(!0,new G.a5(new A.lri(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.C(B.a([x,w,E.Y5(E.t9(B.b6(AW.r8,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lrj(d),!1,u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
oAm(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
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
if(u.length===0)return E.bzA(a4,Ar.tx,a4,B.d(new D.e(a6.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))
x=a6.a.c.pt(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nj(v),q=r.length,a5=a5.b.ch,p=w.w,o=y.R,n=w.x,m=0;m<r.length;r.length===q||(0,B.H)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).ni(l)
j=a6.a.c
i=j.b.b
h=i===H.ao?"\u060c ":" \xb7 "
j=new D.e(i).aX(j.hq(v)[B.b5(l)-1])
j=B.a([new B.bP(h+j,a4,a4,C.a2,a4,a4,a4,a4,a4,a4,new B.aD(!0,n,a4,a4,a4,a4,a4,C.aF,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaO(u),g=new B.mb(h,new A.lqy(l));g.B();){f=h.gF().a
e=f[4]
d=a6.a.c.b.b
a0=D.aW(f[3],d)
d=new D.e(d).fO(f[5])
a1=new D.e(a6.a.c.b.b).fO(f[1])
a2=a6.a.c
a3=a2.b.b===H.ao?"\u060c ":" \xb7 "
i.push(new E.a3f(new B.N(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.N(d+"\u2013"+a1+a3+a2.c4(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.Hp(new A.bme(e,a4),a4),new B.N(new D.e(a6.a.c.b.b).aX(f[1]-f[5]),a4,a5.u(p),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,!1,a4))}s.push(new E.a3c(new B.N(a4,new B.bP(k,j,a4,C.a2,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),B.h(i,C.k,a4,C.b,C.j,0,C.c),!1,l,a4))}return E.nuM(s,x,B5.dF,!0,new A.lqA(a6,v),y.k)},
oB6(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kz(7,f)
for(x=0;x<7;++x)e[x]=B.U(B.an(a0),B.av(a0),B.aF(a0)+x,0,0,0,0)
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
r.push(new N.cF(l.a,l.b/60))}u=B.a([new N.de(u,r)],y.E)
r=new D.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a6(!0,E.nuO(v,180*C.i.G(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
lrN(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lrN=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.F)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.maI(new A.lsa(u,d),new A.lsb(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lrN)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n0v(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$lrN,w)},
lsw(d){return new A.lsK(d)},
oAv(d){return new A.lsT(d)},
lws(d){var x=0,w=B.ar(y.H),v
var $async$lws=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.aXp(null,new A.lwZ(d),v,y.y),$async$lws)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fe(H.bj)}return B.ap(null,w)}})
return B.aq($async$lws,w)},
lpy(d,e,f,g,h,i,j){return new A.lqk(e,f,i,d,h,g,j)},
oAL(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.ds(i)
if(i==null)i=$.dq()
x=y.Y
w=A.lqT(d,new D.e(d.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.lvZ(d),new A.lw0(d,i.a.fy)],x))
i=d.a.c.b.b
v=new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.lpy(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gD5(),new A.lw1(j),K.iw,j.a,y.Q)
t=new D.e(i).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.lqT(d,v,B.a([u,A.lpy(d,t,new A.lw2(d),new A.lw3(j),Bc.xo,s,y.i),A.lpy(d,new D.e(i).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lw4(),new A.lw5(j),H.i8,j.b,y.aa),A.lpy(d,new D.e(i).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.lw6(d),new A.lw7(j),Bd.GQ,j.c,y.y)],x))
i=d.a.c.b.b
s=E.a3i(n,B.d(new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=y.p
q=B.h(B.a([s,B.Q(E.nuX(new A.lw8(d),n,60,5,new A.lw9(j),new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),1,t/60),n,n)],u),C.k,n,C.b,C.j,0,C.c)
t=new A.lwi(P.et())
p=A.lqT(d,new D.e(d.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.lu6(d,t),new A.lu7(d,t)],x))
o=A.lqT(d,new D.e(d.a.c.b.b).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.lu8(d)],x))
x=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.aoh(new G.a5(new A.lu9(w,q,o,r,p,d),n),n,1136,!0,E.b0r(B.a([d.giC()],u),n,n,x))},
nhH(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
ekW(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).dI(0)+new D.e(d.a.c.b.b).dI(e):new D.e(x.c.b.b).dI(e)},
oDC(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b0r(B.a([E.Y5(E.t9(B.b6(AL.ow,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.gip(),!1,w,x),w),new G.co(d.giC(),d.z)],y.p),x,x,v)
return A.aoh(d.jS(new A.lND(d)),x,1136,!0,v)},
oCc(d,e,f,g){var x,w=null,v=new A.lEJ(),u=B.d(e.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
u=E.a3i(B.d(e.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),u)
x=B.d(f.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return B.h(B.a([v.$2(u,E.a3i(B.d(f.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x)),v.$3$level(B.iy(e.xl(),d.x,w,w),f.xl(),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
oCY(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jk("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj7()
v=B.aM(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lGK(k),v),v.l("b7.E"))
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
w=new A.lGb(d,k,s,x,t)
v=C.i.G(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.w:t.x
n=y.p
o=F.C(B.a([new A.c50(x,10*v,AG.ny),new F.au(1,C.R,B.d(p.toUpperCase(),AH.m7,m,m,m,m,m,m,m,m,s.at.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=d.a
if(x){v=v.c.b.b
v=D.aW(j.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
p=x?t.w:t.x
p=B.a([o,B.d(v,K.jg,m,m,m,m,m,m,m,m,s.r.u(p),m,m,m,m,m)],n)
if(x)p.push(B.d(d.a.c.c4(j.d)+A.nhH(d)+new D.e(d.a.c.b.b).oo(k.a),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))
else{if(r!=null){v=r.a
v=v[1]===H.lc&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
p.push(B.d(new D.e(v.b.b).l5(r,v.cW(r.a[3])),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}v=B.h(p,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.e.$0())
else{l=p.c.jw(C.eI)
l=O.lm(new A.lGL(w),d.a.c.a.e.$0(),l,y.k)}return new G.a5(new A.lGM(d,u,new A.lHa(x,d,q,u),x,E.b0u(B.h(B.a([v,l],n),C.k,m,C.cU,C.j,8,C.c),!0,AE.lb,m,m,m)),K.iL)},
oDj(d){var x=$.dn(),w=B.U(B.an(x),B.av(x),B.aF(x)+(1-B.b5(x)),0,0,0,0)
return new G.a5(new A.lJu(d,d.a.c.jc(w),d.a.c.hq(w)),null)},
oCq(d,e,f){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.z.a[4]
p=p==null?r:p.b
x=e.a
w=q.c4(e.d)
v=D.aW(e.b,d.a.c.b.b)
q=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.ds(t)
t=B.dl(r,r,(t==null?$.dq():t).a.x,r,C.ki,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r)}else t=r
t=B.d(v,r,r,r,r,r,r,r,r,r,t,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=p===x?B.J(r,r,r,I.fow,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cU(B.J(r,r,u,E.uT(new B.a6(!0,new A.Hp(new E.Y1(u,C.n,r,r),new G.ax("today-plan-lead-"+x,q)),r),new A.lF5(d,e),!1,f,s,t,p),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new G.ax("plan-"+x,q))},
oJF(d){var x,w=C.A.lu(C.A.c7(d),B.f_("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.mi(new B.nW(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.mi(new B.nW(C.d.gb5(w)).gai(0))},
mYC(d){var x=0,w=B.ar(y.l),v
var $async$mYC=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o_S(),$async$mYC)
case 3:v=new A.bR7(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mYC,w)},
nka(d){return Aw.zF(new A.mcf(d),C.ac,null,C.ac,y.H)},
c_j:function c_j(d,e,f){this.c=d
this.d=e
this.a=f},
c_A:function c_A(){var _=this
_.e=_.d=$
_.c=_.a=null},
iEg:function iEg(d){this.a=d},
iEh:function iEh(d){this.a=d},
iEQ:function iEQ(d){this.a=d},
iER:function iER(d){this.a=d},
iJT:function iJT(d){this.a=d},
iJw:function iJw(d,e){this.a=d
this.b=e},
iJL:function iJL(){},
iGQ:function iGQ(d){this.a=d},
iGF:function iGF(d){this.a=d},
iGG:function iGG(d,e){this.a=d
this.b=e},
iGH:function iGH(d,e){this.a=d
this.b=e},
iGP:function iGP(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iJd:function iJd(){},
iFq:function iFq(d,e){this.a=d
this.b=e},
iFr:function iFr(d,e){this.a=d
this.b=e},
iGI:function iGI(d,e){this.a=d
this.b=e},
iGJ:function iGJ(d,e){this.a=d
this.b=e},
iGK:function iGK(d,e){this.a=d
this.b=e},
iGM:function iGM(d,e){this.a=d
this.b=e},
iGN:function iGN(d,e){this.a=d
this.b=e},
iGO:function iGO(d){this.a=d},
bXO:function bXO(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
ii6:function ii6(d,e){this.a=d
this.b=e},
iib:function iib(d,e){this.a=d
this.b=e},
ihZ:function ihZ(d,e){this.a=d
this.b=e},
ihV:function ihV(d,e){this.a=d
this.b=e},
ihR:function ihR(d,e){this.a=d
this.b=e},
ihK:function ihK(d,e){this.a=d
this.b=e},
ihr:function ihr(d,e){this.a=d
this.b=e},
ihL:function ihL(d,e,f){this.a=d
this.b=e
this.c=f},
ihC:function ihC(d){this.a=d},
ihq:function ihq(d,e){this.a=d
this.b=e},
kft:function kft(d){this.a=d},
llu:function llu(d){this.a=d},
lls:function lls(d){this.a=d},
llf:function llf(d){this.a=d},
ll0:function ll0(d){this.a=d},
lkw:function lkw(d){this.a=d},
lk5:function lk5(d){this.a=d},
lk4:function lk4(d,e){this.a=d
this.b=e},
lk2:function lk2(){},
lk1:function lk1(d,e){this.a=d
this.b=e},
ljl:function ljl(d,e){this.a=d
this.b=e},
lk3:function lk3(d){this.a=d},
leH:function leH(d){this.a=d},
lg9:function lg9(){},
lhu:function lhu(){},
lhz:function lhz(d){this.a=d},
liB:function liB(d){this.a=d},
lh5:function lh5(d){this.a=d},
liC:function liC(d){this.a=d},
liD:function liD(d){this.a=d},
lh4:function lh4(){},
liE:function liE(d,e){this.a=d
this.b=e},
lh2:function lh2(d){this.a=d},
liF:function liF(d,e){this.a=d
this.b=e},
lh1:function lh1(d){this.a=d},
liH:function liH(d){this.a=d},
liI:function liI(d,e){this.a=d
this.b=e},
l96:function l96(d,e){this.a=d
this.b=e},
l97:function l97(d,e,f){this.a=d
this.b=e
this.c=f},
l8J:function l8J(d,e,f){this.a=d
this.b=e
this.c=f},
l98:function l98(d,e){this.a=d
this.b=e},
l8_:function l8_(d){this.a=d},
l80:function l80(){},
l81:function l81(d,e,f){this.a=d
this.b=e
this.c=f},
l7F:function l7F(d,e,f){this.a=d
this.b=e
this.c=f},
l82:function l82(d,e){this.a=d
this.b=e},
l83:function l83(d,e){this.a=d
this.b=e},
l9w:function l9w(d){this.a=d},
lfV:function lfV(d,e){this.a=d
this.b=e},
lfJ:function lfJ(d,e){this.a=d
this.b=e},
lfl:function lfl(d){this.a=d},
lfa:function lfa(d,e){this.a=d
this.b=e},
lfm:function lfm(d,e,f){this.a=d
this.b=e
this.c=f},
lem:function lem(d){this.a=d},
lcN:function lcN(d,e){this.a=d
this.b=e},
lco:function lco(d,e){this.a=d
this.b=e},
lbV:function lbV(d,e,f){this.a=d
this.b=e
this.c=f},
lbh:function lbh(d,e){this.a=d
this.b=e},
lay:function lay(d,e){this.a=d
this.b=e},
lbi:function lbi(d,e){this.a=d
this.b=e},
lax:function lax(d,e){this.a=d
this.b=e},
lbj:function lbj(d,e){this.a=d
this.b=e},
law:function law(d,e){this.a=d
this.b=e},
lbk:function lbk(d,e){this.a=d
this.b=e},
lau:function lau(d,e){this.a=d
this.b=e},
lcM:function lcM(d,e){this.a=d
this.b=e},
lcp:function lcp(d,e){this.a=d
this.b=e},
lcq:function lcq(d,e,f){this.a=d
this.b=e
this.c=f},
lbW:function lbW(d){this.a=d},
m3u:function m3u(d){this.a=d},
bjq:function bjq(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
mbz:function mbz(d){this.a=d},
mby:function mby(d,e){this.a=d
this.b=e},
mbA:function mbA(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mb1:function mb1(d,e){this.a=d
this.b=e},
mb2:function mb2(d){this.a=d},
lxo:function lxo(d){this.a=d},
lxp:function lxp(d,e,f){this.a=d
this.b=e
this.c=f},
lx6:function lx6(d,e,f){this.a=d
this.b=e
this.c=f},
lrh:function lrh(d){this.a=d},
lri:function lri(d,e){this.a=d
this.b=e},
lrj:function lrj(d){this.a=d},
lqA:function lqA(d,e){this.a=d
this.b=e},
lqy:function lqy(d){this.a=d},
lsK:function lsK(d){this.a=d},
lsb:function lsb(d,e){this.a=d
this.b=e},
lsa:function lsa(d,e){this.a=d
this.b=e},
lrY:function lrY(d,e){this.a=d
this.b=e},
lsT:function lsT(d){this.a=d},
lwZ:function lwZ(d){this.a=d},
lwD:function lwD(d){this.a=d},
lwE:function lwE(d){this.a=d},
lqk:function lqk(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lq3:function lq3(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lpP:function lpP(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lpE:function lpE(d,e){this.a=d
this.b=e},
lpO:function lpO(d,e,f){this.a=d
this.b=e
this.c=f},
lpF:function lpF(d,e){this.a=d
this.b=e},
lvZ:function lvZ(d){this.a=d},
lw0:function lw0(d,e){this.a=d
this.b=e},
lw1:function lw1(d){this.a=d},
ltI:function ltI(d,e){this.a=d
this.b=e},
lw2:function lw2(d){this.a=d},
lw3:function lw3(d){this.a=d},
ltG:function ltG(d,e){this.a=d
this.b=e},
lw4:function lw4(){},
lw5:function lw5(d){this.a=d},
ltF:function ltF(d,e){this.a=d
this.b=e},
lw6:function lw6(d){this.a=d},
lw7:function lw7(d){this.a=d},
ltE:function ltE(d,e){this.a=d
this.b=e},
lw8:function lw8(d){this.a=d},
lw9:function lw9(d){this.a=d},
ltD:function ltD(d,e){this.a=d
this.b=e},
lwi:function lwi(d){this.a=d},
lu6:function lu6(d,e){this.a=d
this.b=e},
lu7:function lu7(d,e){this.a=d
this.b=e},
lu8:function lu8(d){this.a=d},
lu9:function lu9(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aVf:function aVf(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c8R:function c8R(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jFZ:function jFZ(d){this.a=d},
jFQ:function jFQ(d,e){this.a=d
this.b=e},
aTX:function aTX(d,e){this.c=d
this.a=e},
c03:function c03(){this.d=$
this.c=this.a=null},
iMT:function iMT(d){this.a=d},
iMv:function iMv(d){this.a=d},
iM0:function iM0(d,e){this.a=d
this.b=e},
iMw:function iMw(d){this.a=d},
iM_:function iM_(d,e){this.a=d
this.b=e},
iMx:function iMx(d){this.a=d},
iLZ:function iLZ(d,e){this.a=d
this.b=e},
lND:function lND(d){this.a=d},
lMA:function lMA(d){this.a=d},
lLS:function lLS(d){this.a=d},
lLT:function lLT(d,e){this.a=d
this.b=e},
lLU:function lLU(d,e){this.a=d
this.b=e},
lKC:function lKC(){},
lKD:function lKD(d){this.a=d},
lLV:function lLV(d){this.a=d},
lLX:function lLX(d,e){this.a=d
this.b=e},
lLY:function lLY(d){this.a=d},
lKB:function lKB(d){this.a=d},
lLZ:function lLZ(d){this.a=d},
lM_:function lM_(d,e){this.a=d
this.b=e},
lKz:function lKz(d,e){this.a=d
this.b=e},
lM0:function lM0(d,e){this.a=d
this.b=e},
lM1:function lM1(d,e,f){this.a=d
this.b=e
this.c=f},
lKx:function lKx(d){this.a=d},
lKy:function lKy(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lN_:function lN_(){},
lEJ:function lEJ(){},
lGK:function lGK(d){this.a=d},
lHa:function lHa(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHM:function lHM(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHk:function lHk(d){this.a=d},
lHl:function lHl(d){this.a=d},
lGb:function lGb(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lGL:function lGL(d){this.a=d},
lGM:function lGM(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJu:function lJu(d,e,f){this.a=d
this.b=e
this.c=f},
lJk:function lJk(d){this.a=d},
lJl:function lJl(d){this.a=d},
lF5:function lF5(d,e){this.a=d
this.b=e},
Hp:function Hp(d,e){this.c=d
this.a=e},
bme:function bme(d,e){this.c=d
this.a=e},
jMN:function jMN(d){this.a=d},
c50:function c50(d,e,f){this.c=d
this.d=e
this.a=f},
chn:function chn(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
VL:function VL(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
drt:function drt(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ixN:function ixN(){},
drh:function drh(d,e,f){this.c=d
this.d=e
this.a=f},
ix3:function ix3(d,e,f){this.a=d
this.b=e
this.c=f},
brm:function brm(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m_r:function m_r(){},
m_8:function m_8(d){this.a=d},
lZH:function lZH(d){this.a=d},
lZI:function lZI(d){this.a=d},
lZK:function lZK(d){this.a=d},
m06:function m06(d,e){this.a=d
this.b=e},
lYK:function lYK(d){this.a=d},
lYi:function lYi(d){this.a=d},
lYl:function lYl(d){this.a=d},
lYk:function lYk(d){this.a=d},
lYj:function lYj(d){this.a=d},
edC:function edC(d){this.a=d},
aT8:function aT8(d,e){this.d=d
this.a=e},
bR7:function bR7(d,e){this.c=d
this.a=e},
edv:function edv(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kNC:function kNC(d){this.a=d},
kND:function kND(d){this.a=d},
kNE:function kNE(d){this.a=d},
kNA:function kNA(d){this.a=d},
kNB:function kNB(d){this.a=d},
kNz:function kNz(d,e){this.a=d
this.b=e},
kNy:function kNy(d){this.a=d},
kNx:function kNx(d){this.a=d},
mcf:function mcf(d){this.a=d},
clY:function clY(d,e){this.c=d
this.a=e},
aoh(d,e,f,g,h){return new E.NC(d,h,e,g,f,null)},
n8W(d,e,f,g,h,i,j){return new E.RF(g,i,j,d,h,!0,e,null,null,f,null)}},I,At,E,R,A5,X,Au,Av,Aw,D,O,Ax,Ay,K,Az,AA,P,A_,AB,S,H,AC,Q,A6,A0,AD,A7,A1,AE,AF,AG,AH,A8,AI,N,AJ,AK,Y,T,AL,AM,AN,AO,A9,AP,AQ,Aa,AR,AS,L,F,M,AT,AU,AV,AW,AX,AY,AZ,B_,B0,B1,Ab,B2,B3,Ac,B4,B5,B6,B7,A2,Ad,A3,B8,B9,Ba,Bb,Bc,Bd,Be,Bf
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
A=a.updateHolder(c[38],A)
I=c[1098]
At=c[1025]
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
Ay=c[306]
K=c[989]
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
A7=c[178]
A1=c[210]
AE=c[1021]
AF=c[355]
AG=c[1018]
AH=c[1019]
A8=c[1020]
AI=c[749]
N=c[347]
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
AS=c[209]
L=c[364]
F=c[359]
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
A.cD8.prototype={
h(d){var x,w=this,v=null,u=E.ds(d)
u=E.z9(B.a([null,(u==null?$.dq():u).x2],y.L))
x=w.w
return N.bB(v,!1,new A.f01(w),x,v,!0,v,!1,v,v,!1,v,!0,C.r,!1,u,v,v,new A.f02(w,w.x),v,L.hF,x,v,v,v,v,v,v)}}
A.cCi.prototype={
h(d){var x=this,w=null,v=E.ds(d)
v=E.z9(B.a([null,(v==null?$.dq():v).x2],y.L))
return N.bB(w,!1,new A.eYB(x),x.w,w,!0,w,!1,w,w,!1,w,!0,C.r,!1,v,w,w,new A.eYC(x,x.x),w,L.ad,!1,w,w,w,w,w,w)}}
A.bqu.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.ds(d)
if(h==null)h=$.dq()
x=h.a
w=j.c
v=new Ay.w(B.a([j.x,h.x2],y.L),w)
u=w.k(0,C.G)
t=w.k(0,C.T)
s=v.gO()
if(s==null)s=x.w.C(0)
r=N.j8(E.mW(d,v.gic()).a,!1,L.ab)
q=N.ml(E.mW(d,v.gic()).a,!1,L.ab)
p=E.HI(v,1/0,1/0,56)
w=E.uI(v,w,s,t?B.dH(x.w.C(0.05),s):s)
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
A.c_j.prototype={
p(){return new A.c_A()}}
A.c_A.prototype={
ged(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cC(new B.dE(w,C.cK,C.bF),$.a4())}return v},
giQ(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cC(new B.dE(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.ged(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giQ()
x.k1$=w
x.id$=0
this.R()},
ciA(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return E.bzA(v,An.xa,v,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.ds(u)
if(x==null)x=$.dq()
u=w.a
return new O.qJ(u.c.a.c,u.d,new A.iEg(x),new A.iEh(w),K.lt,v)},
ciB(){return new AS.t7(new A.iEQ(this),new A.iER(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cG(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iJT(this),null,this.a.c.a.c,null)}}
A.bXO.prototype={
h(d){var x,w,v=this,u=null,t=E.ds(d)
if(t==null)t=$.dq()
x=v.c.fO(v.e)
w=v.d
return B.J(u,!0,u,E.uT(u,new A.ii6(v,d),!1,!1,u,B.d(w,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(x,u,u,u,u,u,u,u,u,u,t.b.ch.u(t.a.w),u,u,u,u,u)),!1,u,u,u,u,u,!0,u,!1,u,u,u,u,u,u,u,u,u,u,u,u,u,w,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.o,x)}}
A.bjq.prototype={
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
A.aVf.prototype={
p(){return new A.c8R(this.$ti.l("c8R<1>"))}}
A.c8R.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nv4(t,w.e,new A.jFZ(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aTX.prototype={
p(){return new A.c03()}}
A.c03.prototype={
gc_(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dn()
v=O.ui(x.i(0,B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc_()
x.k1$=$.a4()
x.id$=0
this.R()},
h(d){return new B.bv(new A.iMT(this),null,this.gc_(),null)}}
A.Hp.prototype={
h(d){return B.b9(B.Q(B.bs(this.c,B7.La),null,null),24,null)}}
A.bme.prototype={
h(d){var x=null,w=E.ds(d),v=(w==null?$.dq():w).a,u=C.q.a5(C.d.ei(H.bh,new A.jMN(this)),3)
A:{if(0===u){w=v.as
break A}if(1===u){w=v.ay
break A}w=v.CW
break A}return B.b9(new B.ad(new F.bl(w,x,x,x,new Z.pE(C.nD,new B.at(v.r,1,C.O,-1))),C.S,x,x),14,x)}}
A.c50.prototype={
h(d){var x,w,v,u=null,t=E.ds(d),s=(t==null?$.dq():t).a
if(N.bS(d)!==L.ab)t=C.ac
else{t=E.ds(d)
t=N.j8((t==null?$.dq():t).Q.b,!1,L.ab)}x=this.d
w=this.c
v=w?s.as:s.e
return A5.ls(u,u,u,u,C.aJ,new B.ai(v,u,A0.e3(w?s.ax:s.r,-1,C.O,1),u,u,u,u,C.V),t,u,x,u,u,u,u,u,x)}}
A.chn.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.ds(d)
if(q==null)q=$.dq()
x=q.b
w=s.d
v=s.e
u=q.a.x
t=y.p
return E.b0u(B.h(B.a([F.C(B.a([B.b6(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new F.au(1,C.R,B.d(w.toUpperCase(),r,r,r,r,r,r,r,r,r,x.at.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.d.d5(A4.a5),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),!1,r,s.f,w+", "+v,r)}}
A.VL.prototype={
xm(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=G.a_(x,0,y.h),v=J.P(w.a),w=w.b,u=new G.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.Z())
r.push(t.b.$1(t.a<x.length-1))}return E.bzy(r,null,s)},
xl(){return this.xm(!0)},
h(d){var x=null,w=B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return B.h(B.a([E.a3i(B.d(this.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),w),this.xm(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.drt.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.ds(a9)
if(a8==null)a8=$.dq()
x=a8.a
w=$.dn()
v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.ixN())
s=t<=0?60:C.i.a1(N.Ts(1,!0,t/60,0,0,2).d*60)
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
d=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
d=r.gcr()[B.b5(d)-1]
a2=r.aX(a1)
a3=""+a0
a4=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a5=(g?H.cd[B.b5(a5)-1]:r.gcr()[B.b5(a5)-1])[0]}else{a5=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a5=g?H.cd[B.b5(a5)-1]:r.gcr()[B.b5(a5)-1]}a6=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a3=B.h(B.a([new F.bn(1,C.a8,new A.drh(a1/s,a4,new G.ax("today-day-slot-"+a3,j)),a7),new B.N(a5,a7,q.yz(a6.a===f&&a6.b===e&&a6.c===w?h:p,0),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new G.ax("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new F.bn(1,C.a8,new B.di(new B.fZ(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.b0u(B.h(B.a([o,F.R(F.C(m,C.k,A2.AG,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),!1,K.iM,a7,a7,a7)}}
A.drh.prototype={
h(d){var x=null,w=E.ds(d),v=(w==null?$.dq():w).a
return B.Q(new B.u(14,x,new G.a5(new A.ix3(this,v,this.d?AK.rK(v.cx,B.a([v.e],y.Z),3.1):v.as),x),x),x,x)}}
A.brm.prototype={
gfi(){var x=this.d
return x===$?this.d=Ax.zI(new A.m_r()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.R()},
cG(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cG=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghT())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.aXp(null,new A.m_8(r),p,y.y),$async$cG)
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
v=(v==null?w:v.ghT())===!0&&x.a.c.jz()}else v=u
else v=u
else v=u
if(v){AB.wp()
v=x.gfi()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.n0v(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
ec(){var x=0,w=B.ar(y.H),v=this,u
var $async$ec=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(H.bj),$async$ec)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fe(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ec,w)},
i5(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.CW!=null)return
x=q.c
x.toString
o=new D.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.c)
for(v=0;v<4;++v){u=H.bJ[v]
t=new D.e(q.a.c.b.b)
w.push(new S.bV([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],p,p,new A.m06(q,u),p,C.ap,p,!0,p))}w.push(new S.bV(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,A.lsw(q),p,C.ap,p,!0,p))
w.push(new S.bV(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,q.gip(),p,C.ap,p,!0,p))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.et()
w.push(new S.bV(t,p,p,q.gi9(),p,C.ap,A_.ie(s,new B.cG(C.cT,!P.et(),!1,!1,r,C.aO),!0),!0,p))}E.o4j(w,x,o)},
giC(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.aa,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Y5(E.t9(B.b6(U.h3,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.et()
v=r+"  "+A_.ie(w,new B.cG(C.f8,!P.et(),!1,!1,v,C.aO),!0)
v=E.Y5(E.t9(B.b6(AD.r6,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,v,t),v)
r=v}return r},
jS(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.n8X(E.k2(B.d(N.T(v).ghQ(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B2.v7,!1,t,s.gdU(),t),R.awh,x,w)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.ciK)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bv(new A.lYK(this),null,this.a.c,null)}}
A.edC.prototype={
h(d){var x,w=null,v=E.ds(d)
if(v==null)v=$.dq()
x=v.a
return B.J(w,w,w,F.C(B.a([B.b9(new B.ad(new F.bl(x.as,w,w,w,I.b9U),C.S,B.Q(B.b6(B0.r7,w,w,x.at,w,w,w,w,w,w,w,18,w,w),w,w),w),36,w),new F.au(1,C.R,B.d("STINT",w,w,w,w,w,w,w,w,w,v.b.d,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,12,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aT8.prototype={
h(d){return new B.a6(!0,E.n8O(A.oJF(this.d),null,36,null),null)}}
A.bR7.prototype={
p(){return new A.edv(new B.al(null,y.t))}}
A.edv.prototype={
gfz(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oG()
w=O.uy(x,v.a.c,$.oa5())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfz().m()
this.R()},
h(d){return new B.bv(new A.kNC(this),null,this.gfz().b,null)}}
A.clY.prototype={
p(){var x=null,w=y.z
return new A.brm(new F.cC(M.bw,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["a3f(A)","~(k0)","RD(c)","A(ha)","~()","bX<~>()","eH(c,D)","bqu(c,Y<V>,b?)","a5()","Y3<~>(b(c))","b8(c,cC,~()?)","a5(c,b?)","ka<l>(c,D)","k9<a8?>(c,b?)","NC(c)","aof(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","b0z()","bjq(c,x)","~(en)","b0K(c,ck)","b0v(c)","fg(c)","~(el)","~(ek)","hv(c,D)","ho(c,b?)","b0I(c,~(~()))","aTX(c)","~(ew?)","~(eS)","l(ef)","~(ef)","l(r,ff)","VL(c,iF<aX>)","~(bV)","CV(c)","a3j(b)","ao7(c,b?)","Y4(dC)","hv(c)"])
A.f02.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.f01.prototype={
$3(d,e,f){var x=null
return A.nQP(x,new E.bzU(e,x,x),x,e,x,x,this.a.d)},
$S:z+7}
A.eYC.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.eYB.prototype={
$3(d,e,f){var x=null,w=this.a
return A.nQP(x,new E.Y1(w.w,e,x,x),x,e,x,x,w.d)},
$S:z+7}
A.iEg.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,w.b.at.u(w.a.x),C.a1,x,x,x,x)},
$S:59}
A.iEh.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?L.cf:L.eZ
x=v.cW(x)
v=t[0]
return E.og5(null,e.c,x,w,t[3],u,v)},
$S:z+15}
A.iEQ.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iER.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.R(E.NF(!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.t9(At.qb,x,f,!1,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+10}
A.iJT.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iJw(x,v),null,v,null)},
$S:12}
A.iJw.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Task details",f="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",e="Estimate (minutes)",d="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a0="Sch\xe4tzung (Minuten)",a1="Priority",a2="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a3="Priorit\xe4t",a4=this.a,a5=this.b,a6=a4.a.c.a.c.jG(a5.b.a),a7=a4.a.c.a.c,a8=a7.x===H.h7,a9=a5.b,b0=a5.c?a5.jl(new D.e(a7.b.b)):C.dE,b1=new A.iJL()
a7=B.d(new D.e(a4.a.c.a.c.b.b).j(g,f,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
a7=E.b0r(C.aC,N.T(b2).gdv(),a4.giv(),a7)
if(a8)x=a4.ciB()
else{x=a4.a.c.c
x.toString
w=P.et()
w=A_.ie(x,new B.cG(C.cT,!P.et(),!1,!1,w,C.aO),!0)
x=a5.ghT()?a4.a.c.gi9():h
w=E.Y5(E.Aw(!1,B.d(new D.e(a4.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),Aq.pj,!1,h,x),w)
x=w}w=a4.a.c.a.c
v=w.b.b
u=new D.e(v).j(g,f,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
t=y.p
v=B.a([E.n8Y(new A.iGF(a4),w.x.a,u,B.a([B.d(new D.e(v).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new D.e(v).pJ(a6.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],t))],t)
if(a8)v.push(a4.ciA())
else{w=E.f06(B.d(a9.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),R.a6r)
u=new D.e(a4.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.NF(!1,a4.ged(),!0,h,b0.v(0,"title"),h,h,h,h,h,h,u,h,1,h,!1,new A.iGG(a4,a5),h,h,h,h,h)
s=new D.e(a4.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
s=E.NF(!1,a4.giQ(),!0,h,h,h,h,h,h,h,h,s,h,7,3,!1,new A.iGH(a4,a5),h,h,h,h,h)
r=new D.e(a4.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
q=B.U(2020,1,1,0,0,0,0)
p=B.U(2040,12,31,0,0,0,0)
p=E.nuV(b0.v(0,"due"),q,r,p,a5.gqG(),a9.f)
r=new D.e(a4.a.c.a.c.b.b).j(e,d,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a0)
q=b0.v(0,"estimate")
o=C.q.G(a9.r,5,480)
q=b1.$3$error(r,new B.a7(C.F,h,h,new B.u(220,h,E.nv0(480,5,new A.iGI(a5,a9),new D.e(a4.a.c.a.c.b.b).j(e,d,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a0),5,o),h),h),q)
o=a4.a.c.a.c.b.b
r=new D.e(o).j(a1,a2,"\u512a\u5148\u5ea6",a3)
o=new D.e(o).j(a1,a2,"\u512a\u5148\u5ea6",a3)
n=B.a([],y.K)
for(m=y.q,l=0;l<3;++l){k=K.j3[l]
j=new D.e(a4.a.c.a.c.b.b)
n.push(new E.ND(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=b1.$2(r,E.nv6(new A.iGJ(a5,a9),n,o,a9.w,y.j))
o=new D.e(a4.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
n=B.a([],t)
for(m=a9.x.a,l=0;l<3;++l){i=H.hQ[l]
j=new D.e(a4.a.c.a.c.b.b)
n.push(new E.bzw(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iGK(a5,i),h))}o=b1.$2(o,new B.a7(C.F,h,h,Aa.i3(n,M.av,8,8),h))
n=a4.a.c.a.c.b.b
m=a9.z
n=B.a([new A.cCi(B.d(new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),a9.y,new A.iGM(a5,a9),h),new A.cD8(B.d(new D.e(n).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m,new A.iGN(a5,a9),h)],t)
if(m){m=a4.a.c.a.c.b.b
n.push(new A.bXO(new D.e(m),new D.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a9.Q,!1,new A.iGO(a5),h))}C.d.D(v,B.a([new B.a7(C.F,h,h,w,h),u,s,new G.a5(new A.iGP(a4,b0,a9,a5),h),p,q,r,o,E.bzy(n,h,h)],t))}return F.pL(!1,A.aoh(B.h(v,C.k,h,C.b,C.j,24,C.c),x,720,!0,a7),new A.iGQ(a4),y.X)},
$S:z+13}
A.iJL.prototype={
$3$error(d,e,f){var x=null,w=f!=null,v=B.a([new B.a6(!0,new E.Eg(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!0,w,x),x),e],y.p)
if(w)v.push(new E.I4(x,f,x,x,x))
return B.h(v,C.k,x,C.b,C.j,0,C.c)},
$2(d,e){return this.$3$error(d,e,null)},
$S:349}
A.iGQ.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iGF.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B4.ln[d]
x.W()
return null},
$S:2}
A.iGG.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGH.prototype={
$1(d){return this.b.oP(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGP.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=this,k=null,j=e.b
if(j>=560){x=B.S(d,C.z)
x=x==null?k:x.gS()
w=(x==null?C.w:x).Z(1)<1.5}else w=!1
if(w)j=(j-16)/2
v=new A.iJd()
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
p=v.$2(u,E.n8R(t.a.c.a.c.gkX(),k,s,new A.iFq(n,r),p,r.d,m))
x=x.v(0,"assignee")
s=t.a.c.a.c.b.b
u=new D.e(s).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
s=new D.e(s).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
q=B.a([],q)
for(o=0;o<5;++o)q.push(H.bS[o].a)
return F.bc(M.L,B.a([new B.u(j,k,p,k),new B.u(j,k,v.$2(x,E.n8R(t.a.c.a.c.gkU(),s,u,new A.iFr(n,r),q,r.e,m)),k)],y.p),M.av,C.y,M.L,24,16,k)},
$S:z+6}
A.iJd.prototype={
$2(d,e){var x=null
return d==null?e:B.h(B.a([e,new E.I4(x,d,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
$S:925}
A.iFq.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:1}
A.iFr.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:1}
A.iGI.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oz(C.i.a1(d))
x.W()}},
$S:91}
A.iGJ.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:z+18}
A.iGK.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iGM.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d)
x.W()
return null},
$S:23}
A.iGN.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iGO.prototype={
$1(d){var x=this.a
x.b=x.b.oE(d)
x.W()
return null},
$S:2}
A.ii6.prototype={
$0(){return this.blx()},
blx(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new N.ew(C.q.cs(o,60),C.q.a5(o,60),0)
o=new A.iib(q,p)
u=v.b
t=y.G
x=B.a2(u,C.aa,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.ae(E.n0n(o,u,B.a([new B.aI(new A.ihK(q,p),null)],y.p),null,s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.ae(E.aXp(null,new A.ihL(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.r.$1(r.a*60+r.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.iib.prototype={
$1(d){return new A9.fg(new A.ihZ(this.a,this.b),null)},
$S:7}
A.ihZ.prototype={
$2(d,e){var x=this.a
return E.nvc(this.b.d,new A.ihV(x,e),x.a)},
$S:z+26}
A.ihV.prototype={
$1(d){if(d!=null)this.b.$1(new A.ihR(this.a,d))},
$S:z+28}
A.ihR.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ihK.prototype={
$1(d){var x=null
return E.Aw(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ihr(this.a,d))},
$S:z+35}
A.ihr.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.ihL.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.b0y(B.a([E.RC(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.ihC(d)),E.Aw(!1,B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ihq(this.a,d))],y.p),u,!1,x,v)},
$S:z+2}
A.ihC.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.ihq.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.kft.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d))},
$S:4}
A.llu.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iT()},
$S:96}
A.lls.prototype={
$1(d){return A.nka(new A.llf(this.a))},
$S:106}
A.llf.prototype={
$1(d){var x=this.a
return new B.bv(new A.ll0(x),null,x.a.c,null)},
$S:137}
A.ll0.prototype={
$2(d,e){return new G.a5(new A.lkw(this.a),null)},
$S:z+11}
A.lkw.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vX(new A.lk1(w,x),new A.lk2(),new A.lk3(w),new A.lk4(w,x),462,new A.lk5(w),v,null,y.N)},
$S:z+12}
A.lk5.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:61}
A.lk4.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.ozL(x),this.b)},
$S:7}
A.lk2.prototype={
$1(d){return E.n8T(d,null,y.H)},
$S:z+9}
A.lk1.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new G.a5(new A.ljl(e,x),null),this.b)},
$S:89}
A.ljl.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c_j(this.b,x,new G.ax(x,y.O))}return x},
$S:10}
A.lk3.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.b0r(C.aC,v,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===K.eq&&t.gjo().length!==0
x=B.b6(B_.v2,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.aoh(A.oFM(AT.oY(E.bzA(v,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,1040,!1,s)},
$S:z+14}
A.leH.prototype={
$0(){return A.nPF(this.a)},
$S:0}
A.lg9.prototype={
$1(d){return d.lm()},
$S:z+1}
A.lhu.prototype={
$2(d,e){var x=null
return E.nuR(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lhz(e),!0)},
$S:303}
A.lhz.prototype={
$1(d){return this.a.$0()},
$S:3}
A.liB.prototype={
$1(d){var x=this.a.a.c
new A.lh5(d).$1(x.c)
x.W()
return null},
$S:1}
A.lh5.prototype={
$1(d){return d.c=this.a},
$S:z+1}
A.liC.prototype={
$0(){return this.a.a.c.oW()},
$S:0}
A.liD.prototype={
$0(){var x=this.a.a.c
new A.lh4().$1(x.c)
x.W()
return null},
$S:0}
A.lh4.prototype={
$1(d){return d.a=K.fl},
$S:z+1}
A.liE.prototype={
$0(){var x=this.a.a.c
new A.lh2(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lh2.prototype={
$1(d){return d.d=d.d.dW(B.cs([this.a],y.X))},
$S:z+1}
A.liF.prototype={
$0(){var x=this.a.a.c
new A.lh1(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lh1.prototype={
$1(d){return d.e=d.e.dW(B.cs([this.a],y.X))},
$S:z+1}
A.liH.prototype={
$0(){return this.a},
$S:z+16}
A.liI.prototype={
$2(d,e){var x=this.a,w=x[e]
x=x.length-1
return new A.bjq(e===0,e===x,A.oyx(this.b,w,e<x),new G.ax("task-frame-row-"+w.a,y.O))},
$S:z+17}
A.l96.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l97.prototype={
$0(){var x=this.a,w=this.b
return A.bpQ(x,w,new A.l8J(x,w,this.c))},
$S:0}
A.l8J.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c.y)},
$S:0}
A.l98.prototype={
$0(){return A.nPt(this.a,this.b)},
$S:0}
A.l8_.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+3}
A.l80.prototype={
$1(d){return d.y},
$S:z+3}
A.l81.prototype={
$0(){var x=this.a,w=this.b
return A.bpQ(x,w,new A.l7F(x,w,this.c))},
$S:0}
A.l7F.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c)},
$S:0}
A.l82.prototype={
$0(){return A.ej5(this.a,this.b)},
$S:0}
A.l83.prototype={
$0(){return A.nPt(this.a,this.b)},
$S:0}
A.l9w.prototype={
$2(d,e){var x=this.a
return E.Y5(E.t9(Ap.nS,null,e.e,!1,x,null),x)},
$S:z+19}
A.lfV.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oH(this.b),u=w.gfi(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.n0v(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lfJ(w,v))},
$S:0}
A.lfJ.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oR(this.b)
x.z=w.giV()
x.W()
return null},
$S:0}
A.lfl.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=B.a([],y.p)
for(x=G.a_(H.bh,0,y.P),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=this.a;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
t.a=null
r=t.a=s.b
p.push(new E.a3f(new B.N(D.aW(r.b,u.a.c.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,new A.Hp(new A.bme(r.a,q),q),q,new A.lfa(t,d),!1,s.a<2,q))}return E.bzy(p,q,q)},
$S:z+20}
A.lfa.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x.a)
return null},
$S:0}
A.lfm.prototype={
$0(){return this.a.a.c.ow(this.b,this.c)},
$S:0}
A.lem.prototype={
$0(){return A.laf(this.a)},
$S:9}
A.lcN.prototype={
$1(d){return new A9.fg(new A.lco(this.a,this.b),null)},
$S:z+21}
A.lco.prototype={
$2(d,e){return B.h(B.a([new G.a5(new A.lbV(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:126}
A.lbV.prototype={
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
for(q=y.n,p=0;p<3;++p){o=K.iV[p]
n=new D.e(x.a.c.b.b)
r.push(new E.BF(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.f_J(r,u,new A.lbh(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.x)
for(m=y.D,p=0;p<3;++p){o=K.iZ[p]
l=new D.e(x.a.c.b.b)
n.push(new E.BF(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.f_J(n,u,new A.lbi(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=E.n8Q(j,j,l.gkX(),r,new A.lbj(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bS[p].a)
return F.bc(M.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.n8Q(j,j,x.a.c.gkU(),l,new A.lbk(t,q),n,j,t.d,k),j)],y.p),M.av,C.y,M.L,16,24,j)},
$S:z+6}
A.lbh.prototype={
$1(d){return this.b.$1(new A.lay(this.a,d))},
$S:z+22}
A.lay.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lbi.prototype={
$1(d){return this.b.$1(new A.lax(this.a,d))},
$S:z+23}
A.lax.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lbj.prototype={
$1(d){return this.b.$1(new A.law(this.a,d))},
$S:17}
A.law.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lbk.prototype={
$1(d){return this.b.$1(new A.lau(this.a,d))},
$S:17}
A.lau.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.lcM.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.RC(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lcp(w,d)),E.Aw(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lcq(this.a,w,d))],y.p)},
$S:195}
A.lcp.prototype={
$0(){A.nPF(this.a)
this.b.$0()},
$S:0}
A.lcq.prototype={
$0(){var x=this.b.a.c
new A.lbW(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lbW.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+1}
A.m3u.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+24}
A.mbz.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+39}
A.mby.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mbA.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mb1(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a3(u.c.$1(d),C.m,t,C.u,t,t,t,t,t,t,!1,C.x)
w=B.a([],y.p)
v=J.cv(r)
if(v.gaf(r)>1)C.d.D(w,v.qe(r,v.gaf(r)-1))
w.push(E.RC(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.mb2(d)))
if(v.gf9(r))w.push(v.gb5(r))
return E.b0y(w,x,!1,t,s)},
$S:z+2}
A.mb1.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mb2.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lxo.prototype={
$1(d){var x=this.a.a.c
x.w=A6.eL[d]
x.W()
return null},
$S:2}
A.lxp.prototype={
$0(){return new G.a5(new A.lx6(this.a,this.b,this.c),null)},
$S:z+8}
A.lx6.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(F.C(B.a([F.R(i,1),new B.u(280,n,A.nQ7(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nQ7(h)],k))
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
u=AX.vc(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
t=(i==null?C.w:i).Z(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gn4()
q=E.nuZ(n,s,n,u.b,n,new D.e(i).ps(w,v),160*C.i.G(t,1,1.6),u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),n,n,n,n,n,n,n,n,n,x.at.u(m.a.x),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aX(v),n,n,n,n,n,n,n,n,n,x.r,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).oV(w,v),n,n,n,n,n,n,n,n,n,x.y,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(F.C(B.a([q,F.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oB6(h,h.a.c.Q))
i=A.lsw(h)
m.push(E.Aw(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),X.el,!1,n,i))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.oAm(h,l)
m=l?F.C(B.a([F.R(m,2),F.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.owt(h)
if(m==null){m=B.a([new A1.hI(A.nO4(h),150,8,n),A.nNK(h)],k)
if(o!=null)m.push(o)
m.push(A.nNq(h,220))}else{i=B.aL(A.nO4(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A1.hI(i,150,8,n),new A1.hI(B.a([A.nNK(h),A.nNq(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lrh.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lri.prototype={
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
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:98}
A.lrj.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lqA.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:113}
A.lqy.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:90}
A.lsK.prototype={
$0(){return A.lrN(this.a)},
$S:9}
A.lsb.prototype={
$1(d){return new A.aTX(this.a.a.c,this.b)},
$S:z+27}
A.lsa.prototype={
$1(d){var x=null
return B.a([E.Aw(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),X.el,!1,x,new A.lrY(this.a,d))],y.p)},
$S:200}
A.lrY.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ou(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lsT.prototype={
$0(){return A.lws(this.a)},
$S:9}
A.lwZ.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.b0y(B.a([E.RC(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lwD(d)),E.Aw(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lwE(d))],y.p),x,!0,x,v)},
$S:z+2}
A.lwD.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lwE.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lqk.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t),r=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),q=u.$1(t),p=x.d,o=p.c
o.toString
o=E.ds(o)
return B.J(w,!0,w,E.uT(w,new A.lq3(t,p,v,x.e,u,x.f,x.r),!1,d,w,r,B.d(q,w,w,w,w,w,w,w,w,w,(o==null?$.dq():o).b.y,w,w,w,w,w)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:229}
A.lq3.prototype={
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
return B.ae(A.maI(new A.lpO(p,u,r),new A.lpP(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lpP.prototype={
$1(d){var x=this,w=x.f
return new A.aVf(x.b,x.c,x.d,x.e,new A.lpE(x.a,w),null,w.l("aVf<0>"))},
$S(){return this.f.l("aVf<0>(c)")}}
A.lpE.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lpO.prototype={
$1(d){var x=null
return B.a([E.Aw(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lpF(this.a,d))],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lpF.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lvZ.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.cW("maya"),t=B.d(v.a.c.cW("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.uT(new A.aT8(u,x),x,!1,d,B.d(new D.e(v.a.c.b.b).j(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+0}
A.lw0.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=this.b,p=B.b6(AY.ra,x,x,q,x,x,x,x,x,x,x,x,x,x)
q=B.d(new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,B.dl(x,x,q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x),x,x,x,x,x)
return B.J(x,!0,x,E.uT(new A.Hp(p,x),A.oAv(t),!1,d,x,q,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:229}
A.lw1.prototype={
$1(d){var x=this.a
new A.ltI(x,d).$0()
x.W()
return null},
$S:z+29}
A.ltI.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lw2.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vw(d)},
$S:4}
A.lw3.prototype={
$1(d){var x=this.a
new A.ltG(x,d).$0()
x.W()
return null},
$S:8}
A.ltG.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lw4.prototype={
$1(d){return d.c},
$S:z+30}
A.lw5.prototype={
$1(d){var x=this.a
new A.ltF(x,d).$0()
x.W()
return null},
$S:z+31}
A.ltF.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lw6.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:304}
A.lw7.prototype={
$1(d){var x=this.a
new A.ltE(x,d).$0()
x.W()
return null},
$S:3}
A.ltE.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lw8.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+32}
A.lw9.prototype={
$1(d){var x=this.a
new A.ltD(x,d).$0()
x.W()
return null},
$S:8}
A.ltD.prototype={
$0(){return this.a.e=C.i.a1(this.b*60)},
$S:0}
A.lwi.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,new E.b0C(B.a([w?"Cmd":"Ctrl",d],y.s),x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:173}
A.lu6.prototype={
$1(d){var x=null
return E.uT(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"))},
$S:z+0}
A.lu7.prototype={
$1(d){var x=null
return E.uT(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"))},
$S:z+0}
A.lu8.prototype={
$1(d){var x=null
return E.uT(I.foC,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,8,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+0}
A.lu9.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.C(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.aa,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:47}
A.jFZ.prototype={
$1(d){var x=this.a
x.n(new A.jFQ(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jFQ.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iMT.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qL(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.nuW($.dn(),p.v(0,"start"),m,u,o,l,q.gpC(),n),E.bzy(B.a([new A.bXO(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,!1,new A.iMv(t),u)],k),u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(new E.I4(u,x,u,u,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.a)
for(m=y.W,w=0;w<3;++w){v=H.bh[w]
n.push(new E.BF(v.a,new B.N(D.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.f_J(n,o,new A.iMw(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.NF(!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,s,u,5,2,!1,new A.iMx(t),u,u,u,u,u))
return B.h(k,C.k,u,C.b,C.f,16,C.c)},
$S:85}
A.iMv.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iM0(x,d).$0()
w.W()
return null},
$S:2}
A.iM0.prototype={
$0(){return this.a.gc_().c=this.b},
$S:0}
A.iMw.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iM_(x,d).$0()
w.W()
return null},
$S:1}
A.iM_.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iMx.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLZ(x,d).$0()
w.W()
return null},
$S:1}
A.iLZ.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.lND.prototype={
$0(){return new G.a5(new A.lMA(this.a),null)},
$S:z+8}
A.lMA.prototype={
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
r=A.ekW(a4,1)
q=y.Y
p=B.a([],q)
if(t.length===0)p.push(new A.lLS(a4))
for(o=t.length,n=0;n<t.length;t.length===o||(0,B.H)(t),++n)p.push(new A.lLT(a4,t[n]))
p.push(new A.lLU(a4,t))
m=new A.VL(s,r,p,AM.ik)
l=a4.a.c.gnZ()
s=new D.e(a4.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
r=A.ekW(a4,v?3:2)
p=B.a([],q)
if(l.length===0)p.push(new A.lLV(a4))
for(o=G.a_(l,0,y._),k=J.P(o.a),o=o.b,j=new G.a0(k,o);j.B();){i={}
h=j.c
h=h>=0?new B.v(o+h,k.gF()):B.M(B.Z())
i.a=i.b=null
i.b=h.a
i.a=h.b
p.push(new A.lLX(i,a4))}p.push(new A.lLY(a4))
g=new A.VL(s,r,p,A3.nx)
f=a4.a.c.gmJ()
s=new D.e(a4.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
r=A.ekW(a4,v?4:5)
p=B.a([],q)
if(f.length===0)p.push(new A.lLZ(a4))
for(o=f.length,n=0;n<f.length;f.length===o||(0,B.H)(f),++n)p.push(new A.lM_(f[n],a4))
e=new A.VL(s,r,p,A3.nz)
s=new D.e(a4.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=A.ekW(a4,v?2:3)
q=B.a([],q)
for(n=0;n<5;++n)q.push(new A.lM0(H.bS[n],a4))
d=new A.VL(s,r,q,A3.m8)
s=a4.a.c.jw(H.iQ)
a0=O.lm(new A.lM1(a4,v,u),a4.a.c.a.e.$0(),s,y.k)
s=new A.lN_()
a1=new G.co(A.oCY(a4),a4.w)
a2=new G.co(A.oDj(a4),a4.y)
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
if(v)C.d.D(q,B.a([Y.lT(a3,B.a([new Y.fu(a3,a3,B.a([a1,C.an,a2],p))],y.T),A2.nX,T.dC,T.fE),A.oCc(a4,m,d,t.length!==0),F.C(B.a([F.R(s.$1(B.a([g,e],p)),1),F.R(a0,1)],p),C.v,a3,C.b,C.j,24,a3,a3)],p))
else C.d.D(q,B.a([a1,a2,B.iy(m,a4.x,a3,a3),g,d,a0,e],p))
return s.$1(q)},
$S:10}
A.lLS.prototype={
$1(d){var x=null
return E.uT(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lLT.prototype={
$1(d){return A.oCq(this.a,this.b,d)},
$S:58}
A.lLU.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).nY(new B.aV(t,new A.lKC(),B.aM(t).l("aV<1>")).gaf(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.uT(I.foK,new A.lKD(w),!1,d,v,u,x)},
$S:z+0}
A.lKC.prototype={
$1(d){return d.y},
$S:z+3}
A.lKD.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lLV.prototype={
$1(d){var x=null
return E.uT(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lLX.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aW(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.uT(new A.Hp(new A.bme(w,t),new G.ax("today-blocks-lead-"+r,y.O)),t,!1,d,B.d(new D.e(v).nM(q)+A.nhH(s)+s.a.c.c4(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:58}
A.lLY.prototype={
$1(d){var x=null,w=this.a
return E.uT(I.foV,new A.lKB(w),!1,d,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+0}
A.lKB.prototype={
$0(){return this.a.bv(H.f9)},
$S:0}
A.lLZ.prototype={
$1(d){var x=null
return E.uT(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lM_.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aW(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.uT(new A.Hp(Ag.C8,new G.ax("today-later-lead-"+w.a,y.O)),new A.lKz(v,w),!1,d,B.d(new D.e(u).gcr()[B.b5(w.f)-1]+A.nhH(v)+v.a.c.c4(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+0}
A.lKz.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lM0.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aW(u,q)
q=B.d(D.aW(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jk(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aW(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.uT(new A.aT8(x,new G.ax("today-team-lead-"+t,y.O)),v,!1,d,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+0}
A.lM1.prototype={
$2(d,e){var x,w,v,u,t,s,r=this.a,q=new D.e(r.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p=A.ekW(r,this.b?5:4),o=B.a([],y.Y)
if(J.fh(r.a.c.z.a[0]))o.push(new A.lKx(r))
for(x=G.a_(r.a.c.z.a[0],0,y.m),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=this.c;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
t.a=t.b=null
t.b=s.a
t.a=s.b
o.push(new A.lKy(t,r,u,e))}return new A.VL(q,p,o,B8.pK)},
$S:z+33}
A.lKx.prototype={
$1(d){var x=null
return E.uT(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lKy.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=U.cW
break
case 1:x=AI.lG
break
case 2:x=Ah.zc
break
case 3:x=Ab.kC
break
default:x=t}x=B.b6(x,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=u.b
v=w.a.c
p=B.d(new D.e(v.b.b).l5(q,v.cW(p[3])),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=w.a.c.b.b
s=s.a.a
v=D.aW(s[4],w)
s=s[0]
q=u.d.b
q.toString
q=new D.e(w).oS(s,q)
return E.uT(new A.Hp(x,new G.ax("today-feed-lead-"+r,y.O)),t,!1,d,B.d(v+u.c+B.jF(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t)},
$S:z+0}
A.lN_.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lEJ.prototype={
$3$level(d,e,f){var x=f?T.fE:T.m5
return Y.lT(null,B.a([new Y.fu(null,null,B.a([d,C.an,e],y.p))],y.T),A2.nX,T.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:170}
A.lGK.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+3}
A.lHa.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.aXp(null,new A.lHM(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giV()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lHM.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=B.d(o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),m=q.b,l=B.a([E.RC(B.d(new D.e(m.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,new A.lHk(d))],y.p),k=new D.e(m.a.c.b.b).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"),j=q.c,i=C.i.G(j,1,1.6)
j=j>1.4?3:5
x=B.a([],y.c)
for(w=q.d,v=w.length,u=y.s,t=0;t<w.length;w.length===v||(0,B.H)(w),++t){s=w[t]
r=m.a.c
x.push(new S.bV(D.aW(s.b,r.b.b),p,p,p,p,B.a([r.c4(s.d)],u),p,!0,s.a))}return E.b0y(l,B.J(p,p,p,E.nuS(!0,x,k,52*i*j,new A.lHl(d),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p),!1,p,n)},
$S:z+2}
A.lHk.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lHl.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+34}
A.lGb.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).ob(s)
u=new D.e(u.a.c.b.b).oK(x)
t=w.e
t=w.d?t.w:t.x
return new B.hf(B.J(v,v,v,AC.cJ(C.F,B.d(x,K.jh,v,v,v,v,v,v,v,v,w.c.f.v6(t,A4.a5,44,1.1),v,C.U,v,v,v),As.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lGL.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:76}
A.lGM.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.Aw(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Aj.G1,!1,A8.hH,s.goq())
s=u.b.length===0
x=s?t:u.c
w=E.k2(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.FY,!1,A8.i0,x,t)
if(u.d)v=A7.tq(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.Aw(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.FX,!1,t,s)}s=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lJu.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gS()
x=(o==null?C.w:o).Z(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dI(v.gj7().length)
t=new D.e(o.a.c.b.b).aX(this.b)
v=o.a.c.b.b
s=new A.chn(AN.lF,new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lJk(o),Ad.w4)
r=new A.chn(Ab.kC,new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lJl(o),Ad.w5)
q=new A.drt(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new Az.eb(F.C(B.a([F.R(s,1),F.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(F.R(q,1))
else o.push(new B.u(p,148*C.i.G(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lJk.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lJl.prototype={
$0(){return this.a.bv(H.f9)},
$S:0}
A.lF5.prototype={
$0(){var x=this.b
return this.a.a.c.iP(B.a([x.a],y.s),!x.y)},
$S:0}
A.jMN.prototype={
$1(d){return d.a===this.a.c},
$S:93}
A.ixN.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ix3.prototype={
$2(d,e){var x,w=null,v=this.b,u=A0.e3(v.f,-1,C.O,1),t=this.a,s=t.c
if(s<=0)t=B6.oe
else{x=e.d
x=C.i.G(x*s,14,x)
t=t.d?w:A0.e3(v.ax,-1,C.O,1.5)
t=new B.u(14,x,new B.ad(new B.ai(this.c,w,t,w,w,w,w,C.V),C.S,w,w),w)}return new B.ad(new B.ai(v.e,w,u,w,w,w,w,C.V),C.S,new B.a7(Ao.be,w,w,t,w),w)},
$S:242}
A.m_r.prototype={
$1(d){return new E.a3j(d,null)},
$S:z+36}
A.m_8.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.b0y(B.a([E.RC(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lZH(d)),E.k2(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lZI(d),x),E.Aw(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lZK(d))],y.p),u,!1,x,v)},
$S:z+2}
A.lZH.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZI.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZK.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m06.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lYK.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="maya",i="Fieldwork Studio",h=this.a,g=h.a.c
if(!g.f){g=g.b.b
x=B.d(new D.e(g).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
return A.aoh(E.n8X(E.Aw(!1,B.d(new D.e(g).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,new A.lYi(h)),R.ciQ,k,x),k,1040,!0,k)}g=B.a([],y.f)
for(x=G.a_(B.a([new B.v(h.w,L.aG),new B.v(h.x,L.bp),new B.v(h.y,L.bp),new B.v(h.z,L.aG)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=u.a
s=u.b
u=h.a.c.b.b
g.push(new E.a3k(s.a,new D.e(u).gkh()[t].a,new D.e(u).gkh()[t].b,s.b))}x=h.a.c
w=x.CW
v=B.a([],y.J)
for(r=0;r<4;++r){u=H.bJ[r].a
q=Ai.rq[u]
p=new D.e(h.a.c.b.b)
v.push(new E.aoc(new B.c4(q,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)))}u=h.a.c
q=u.r
p=u.as
o=new D.e(u.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
u=u.cW(j)
n=h.a.c.cW(j)
m=B.d(h.a.c.cW(j),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=h.a.c
u=B.J(k,!0,k,E.uT(new A.aT8(n,k),new A.lYj(h),!1,!1,B.d(new D.e(l.b.b).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k),!1,k,k,k,k,k,!0,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,o+", "+u,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,k)
switch(l.r.a){case 0:o=A.oDC(h)
break
case 1:o=A.ozP(h)
break
case 2:o=A.oAZ(h)
break
case 3:o=A.oAL(h)
break
default:o=k}return E.nvd(E.f_A(new G.a5(new A.lYk(h),k),o,v,I.frj,E.o2N(),new A.lYl(h),q.a,p==null,u),x.gpF(),w,g)},
$S:12}
A.lYi.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fe(H.bj)
return null},
$S:0}
A.lYl.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.lYk.prototype={
$2(d,e){var x,w=null,v="Add entry",u="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",t="\u8a18\u9332\u3092\u8ffd\u52a0",s="Eintrag hinzuf\xfcgen",r=this.a,q=r.a
if(e.b<120){q=q.c.b.b
x=new D.e(q).j(v,u,t,s)
q=new D.e(q).j(v,u,t,s)
x=E.Y5(E.t9(X.el,w,A.lsw(r),!0,q,w),x)
r=x}else{r=A.lsw(r)
r=E.Aw(!1,B.d(new D.e(q.c.b.b).j(v,u,t,s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),X.el,!1,w,r)}return r},
$S:930}
A.lYj.prototype={
$0(){return this.a.bv(H.o4)},
$S:0}
A.kNC.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfz().b,u=new A.kND(w),t=new A.kNE(v),s=t.$1(C.ae),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.I
break}return E.nuN(q,new A.kNz(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kNA(u),new A.kNB(u),K.i9,s,"Stint")},
$S:z+37}
A.kND.prototype={
$1(d){var x=this.a
return new A.clY(x.gfz(),x.e)},
$S:7}
A.kNE.prototype={
$1(d){var x=this.a,w=E.o4G(x.r,x.f,d)
if(x.c){x=w.b
return E.RG(w.b0,w.c6,w.Y,w.M,w.dJ,w.cJ,w.CW,w.at,w.rx,w.y1,w.c3,w.fn,w.k3,w.p1,w.x1,w.a,w.A,null,w.f,w.y2,w.aJ,Bf.hZ,w.b3,w.a8,w.am,w.U,w.e,w.e1,w.as,w.k2,w.w,w.z,w.ah,w.ch,w.fy,w.dx,w.r,w.db,w.xr,w.x2,w.cu,w.dn,w.fx,w.RG,w.Q,w.cw,w.id,w.go,w.da,w.cE,w.bq,w.ax,w.p4,w.k4,w.R8,w.bn,w.ba,w.bW,w.bP,w.cn,w.aD,w.p2,w.fr,w.x,w.d,w.ak,w.eX,w.p3,w.e8,w.cy,w.bf,w.cf,w.fR,w.cz,w.bH,w.ok,w.c0,w.aB,w.k1,w.b6,w.y,w.ay,w.dy,x,w.ry,w.bd,w.cF,w.cx,w.bN,w.bk,w.to)}return w},
$S:z+38}
A.kNA.prototype={
$1(d){return B.a([A.nka(this.a)],y.g)},
$S:152}
A.kNB.prototype={
$1(d){return A.nka(this.a)},
$S:106}
A.kNz.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oF(!0,q)
r=this.a
x=B.az(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cG(C.cT,!u,!1,!1,u,C.aO),new A.kNx(r))}e.toString
return new O.ho(s,B.hy(Be.Do(new AF.hx(x,e,t),new A.kNy(r)),q),t)},
$S:z+25}
A.kNy.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.kNx.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.mcf.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127};(function installTearOffs(){var x=a._instance_0u
x(A.c_A.prototype,"giv","cd",5)
var w
x(w=A.brm.prototype,"gi9","hl",4)
x(w,"gip","ec",5)
x(w,"gkT","i5",4)})();(function inheritance(){var x=a.inheritMany
x(B.i,[A.cD8,A.cCi,A.bqu,A.bXO,A.bjq,A.Hp,A.bme,A.c50,A.chn,A.VL,A.drt,A.drh,A.edC,A.aT8])
x(B.dR,[A.f02,A.eYC,A.ii6,A.ihR,A.ihr,A.ihC,A.ihq,A.leH,A.liC,A.liD,A.liE,A.liF,A.liH,A.l96,A.l97,A.l8J,A.l98,A.l81,A.l7F,A.l82,A.l83,A.lfV,A.lfJ,A.lfa,A.lfm,A.lem,A.lay,A.lax,A.law,A.lau,A.lcp,A.lcq,A.mb2,A.lxp,A.lrh,A.lrj,A.lsK,A.lrY,A.lsT,A.lwD,A.lwE,A.lq3,A.lpF,A.ltI,A.ltG,A.ltF,A.ltE,A.ltD,A.jFQ,A.iM0,A.iM_,A.iLZ,A.lND,A.lKD,A.lKB,A.lKz,A.lHa,A.lHk,A.lJk,A.lJl,A.lF5,A.lZH,A.lZI,A.lZK,A.m06,A.lYi,A.lYj,A.kNy,A.kNx])
x(B.d7,[A.f01,A.eYB,A.iEQ,A.iER,A.iJL,A.iGF,A.iGG,A.iGH,A.iFq,A.iFr,A.iGI,A.iGJ,A.iGK,A.iGM,A.iGN,A.iGO,A.iib,A.ihV,A.ihK,A.ihL,A.kft,A.llu,A.lls,A.llf,A.lk5,A.lk4,A.lk2,A.lk3,A.lg9,A.lhz,A.liB,A.lh5,A.lh4,A.lh2,A.lh1,A.l8_,A.l80,A.lfl,A.lcN,A.lbh,A.lbi,A.lbj,A.lbk,A.lcM,A.lbW,A.mbz,A.mby,A.mbA,A.mb1,A.lxo,A.lqA,A.lqy,A.lsb,A.lsa,A.lwZ,A.lqk,A.lpP,A.lpE,A.lpO,A.lvZ,A.lw0,A.lw1,A.lw2,A.lw3,A.lw4,A.lw5,A.lw6,A.lw7,A.lw9,A.lwi,A.lu6,A.lu7,A.lu8,A.jFZ,A.iMv,A.iMw,A.iMx,A.lLS,A.lLT,A.lLU,A.lKC,A.lLV,A.lLX,A.lLY,A.lLZ,A.lM_,A.lM0,A.lKx,A.lKy,A.lN_,A.lEJ,A.lGK,A.lHM,A.lHl,A.lGb,A.jMN,A.m_r,A.m_8,A.lYl,A.kND,A.kNE,A.kNA,A.kNB,A.mcf])
x(B.k,[A.c_j,A.aVf,A.aTX,A.bR7,A.clY])
x(B.m,[A.c_A,A.c8R,A.c03,A.brm,A.edv])
x(B.dV,[A.iEg,A.iEh,A.iJT,A.iJw,A.iGQ,A.iGP,A.iJd,A.ihZ,A.ll0,A.lkw,A.lk1,A.ljl,A.lhu,A.liI,A.l9w,A.lco,A.lbV,A.m3u,A.lx6,A.lri,A.lw8,A.lu9,A.iMT,A.lMA,A.lM1,A.lGL,A.lGM,A.lJu,A.ixN,A.ix3,A.lYK,A.lYk,A.kNC,A.kNz])})()
B.cy(b.typeUniverse,JSON.parse('{"bqu":{"i":[],"b":[]},"cD8":{"i":[],"b":[]},"cCi":{"i":[],"b":[]},"c_j":{"k":[],"b":[]},"bjq":{"i":[],"b":[]},"aVf":{"k":[],"b":[]},"aTX":{"k":[],"b":[]},"c03":{"m":["aTX"]},"VL":{"i":[],"b":[]},"brm":{"m":["clY"]},"bR7":{"k":[],"b":[]},"clY":{"k":[],"b":[]},"c_A":{"m":["c_j"]},"bXO":{"i":[],"b":[]},"c8R":{"m":["aVf<1>"]},"Hp":{"i":[],"b":[]},"bme":{"i":[],"b":[]},"c50":{"i":[],"b":[]},"chn":{"i":[],"b":[]},"drt":{"i":[],"b":[]},"drh":{"i":[],"b":[]},"edC":{"i":[],"b":[]},"aT8":{"i":[],"b":[]},"edv":{"m":["bR7"]}}'))
var y=(function rtii(){var x=B.L
return{Q:x("eS"),u:x("b0w"),q:x("ND<en>"),W:x("BF<l>"),D:x("BF<ek>"),n:x("BF<el>"),k:x("aX"),I:x("e2"),Z:x("o<f>"),J:x("o<aoc>"),o:x("o<a3g>"),K:x("o<ND<en>>"),a:x("o<BF<l>>"),x:x("o<BF<ek>>"),d:x("o<BF<el>>"),V:x("o<RF>"),f:x("o<a3k>"),R:x("o<fM>"),e:x("o<cF>"),E:x("o<de>"),c:x("o<bV>"),C:x("o<ej>"),U:x("o<+(dN<m<k>>,jv)>"),g:x("o<d5<@>>"),s:x("o<l>"),T:x("o<fu>"),p:x("o<b>"),L:x("o<bf?>"),Y:x("o<b(A)>"),r:x("al<fk>"),z:x("al<m<k>>"),F:x("al<c03>"),t:x("al<brm>"),w:x("eT"),j:x("en"),G:x("ew"),b:x("+(dN<m<k>>,jv)"),P:x("+id,name(l,+(l,l,l,l))"),m:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),cl:x("h_"),aa:x("ef"),N:x("l"),B:x("ek"),A:x("el"),v:x("lE<l>"),O:x("ax<l>"),l:x("b"),h:x("b(A)"),y:x("A"),i:x("r"),S:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.b9U=new Z.pE(C.AZ,C.p)
I.ciK=new E.aoi(null,56,null)
I.fow=new A.c50(!0,10,AJ.kQ)
I.foC=new A.Hp(Au.x9,null)
I.foK=new A.Hp(Ae.v6,AO.oR)
I.foV=new A.Hp(Af.rb,null)
I.frj=new A.edC(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"peB","oa5",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.nq2(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["V7nkTlOHKszw6PwsFlTun1IAetM="]=a.current})($__dart_deferred_initializers__);