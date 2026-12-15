((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ae,Af,Ag,Ah,A4,G,Ai,Aj,U,Ak,Al,Am,An,Ao,Ap,Aq,Ar,V,A={
nnQ(d,e,f,g,h,i,j){return new A.bm4(g,j,i,f,d,e,h,null)},
cwo:function cwo(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
eQ5:function eQ5(d,e){this.a=d
this.b=e},
eQ4:function eQ4(d){this.a=d},
cvy:function cvy(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
eNF:function eNF(d,e){this.a=d
this.b=e},
eNE:function eNE(d){this.a=d},
bm4:function bm4(d,e,f,g,h,i,j,k){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.a=k},
nlb(d){var x,w,v,u,t,s=null,r=Q.wD(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aZ(q)
w=new D.e(d.a.c.b.b).mz(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aZ(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=L.e4
break A}t=L.eY
break A}r=A.mIa(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aZ(o)
u=new D.e(d.a.c.b.b).mz(o)
return B.a([r,A.mIa(s,s,new D.e(d.a.c.b.b).q4(n),w,s,x,u)],y.V)},
o2C(d){var x,w,v,u=null,t=d.a.c.glu().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pz(x.gpN(),t)
x=A.mIa(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nkR(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wB(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).gkY()
s=Q.wC(s)
return B.h(B.a([E.a1Z(x,B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.aXX(new E.bv5(t.c,t.a,t.b,p,0,60,r,s,x),!1,x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nky(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glu().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.dp(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dm():m).b.y,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.dp(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dm():m).b.y,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wz(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bvd(n,m,new A.jW8(d),new D.e(x.b.b).gkY(),Q.wA(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.a1Z(w,B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),E.aXX(p,!1,w,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
o6_(d){var x=null
return AU.w3(B.J(x,x,x,B.u0(C.n,x,d.f,C.e0,B.uY(),new A.kYT(d),x,x,C.jb,!1,x,C.jr),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kYU(d),y.H)},
o5r(d){return new A.kSC(d)},
nmI(d){var x
d.e.fN(M.dt)
x=d.a.c
new A.kTZ().$1(x.c)
x.W()},
o5K(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.c,j=l.gjx(),i=J.hf(d.a.c.z.a[3])&&k.gno()
l=d.a.c
x=l.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.aXU(B.a([E.WU(E.rN(B.b2(AR.pU,m,m,m,m,m,m,m,m,m,m,m,m,m),m,l.ge_(),!1,x,m),x),d.giM()],v),m,m,w)
t=new A.kVd()
w=d.a.c.b.b
x=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(m,m,m,E.n2G(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),m,new A.kWc(d)),!1,m,m,m,m,m,!1,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,x,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)
w=A.o5c(d)
l=k.gj6()
s=d.a
if(l===0)l=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{l=s.c.b.b
l=new D.e(l).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(l).dI(k.gj6())+")"}w=E.jL(B.d(l,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),U.Fy,!1,m,w,m)
l=d.a.c
s=l.e
r=B.b2(s?Y.eh:Al.tf,m,m,m,m,m,m,m,m,m,m,m,m,m)
l=l.b.b
l=B.a([x,A7.tH(w,m,m,8,E.jL(B.d(s?new D.e(l).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(l).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),r,!1,m,new A.kWd(d),m),8)],v)
if(k.gj6()>0){x=B.a([],v)
w=k.a
if(w!==K.fo)x.push(t.$2(new D.e(d.a.c.b.b).tU(w),new A.kWf(d)))
for(w=k.d,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.ca(s),new A.kWg(d,s)))}for(w=k.e,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.d0(s),new A.kWh(d,s)))}l.push(Aa.i4(x,M.au,8,8))}if(d.a.c.e)l.push(A.o4p(d))
x=d.a
if(i){w=B.b2(Am.yY,m,m,m,m,m,m,m,m,m,m,m,m,m)
s=x.c
r=s.b.b
q=B.d(new D.e(r).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
p=B.d(new D.e(r).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
o=A.o5r(d)
n=E.bv3(E.jL(B.d(new D.e(r).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),m,!1,m,o,m),w,p,q)
w=s}else{w=B.b2(U.Fr,m,m,m,m,m,m,m,m,m,m,m,m,m)
s=x.c
r=s.b.b
q=B.d(new D.e(r).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
n=E.bv3(m,w,B.d(new D.e(r).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),q)
w=s}x.toString
if(w.y!==K.es){l=B.aL(l,y.l)
l.push(d.kc(new A.kWi(n)))
return E.mI8(A.ame(B.h(l,C.k,m,C.b,C.j,16,C.c),m,1040,!0,u),w.ge_())}l=B.aL(l,y.l)
x=j.length
if(x===0)l.push(n)
else l.push(E.a1Z(m,B.d(new D.e(d.a.c.b.b).oz(x),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)))
return E.mI8(A.ame(B1.tn(0,m,C.n,m,C.u,m,M.h6,m,m,m,!1,m,C.x,!1,B.a([new B9.oa(B.h(l,C.k,m,C.b,C.j,16,C.c),m),Ba.L2(new A.kWj(j,d),j.length,m),Bb.a_k],v)),m,1040,!1,u),w.ge_())},
o4p(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nmg(d,V.fJ(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.eQ9(B.d(new D.e(m.b.b).oC(V.fJ(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),R.auB),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bf(M.K,B.a([m,E.Qw(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.goB())],w),M.az,C.y,M.K,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.ml(o)
q.D(0,r.d)
r=new V.lO(q,u).gag(0)===0?p:s.c
v.push(new E.Cl(R.a0j,r,s.a,s.d,s.f,p,!1,p))}return B.h(B.a([x,E.mI3(v,!1,m)],w),C.k,p,C.b,C.j,8,C.c)},
o4C(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cs([p],o),m=d.a.c
if(m.e)x=V.fJ(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.GG(new E.WQ(x,C.m,q,q),q):new A.aPQ(o.d0(e.e),q)
m=d.a.c
w=B.d(D.aX(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.ca(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
v=B.d(m+u+new D.e(v).hK(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=f&&d.a.c.e
t=E.us(new B.a4(!0,o,q),new A.kNu(d,e),x,m,v,w,q)
o=d.a.c
if(o.e)t=new B.cW(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=o.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=E.n2K(t,B.a([new Ac.er(m,q,new A.kNv(d,n,e),!1,q),new Ac.er(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.kNw(d,n),!0,q)],y.C))
if(d.a.c.e)return s
r=F.B(B.a([F.R(s,1),new B.n(AQ.mC,A.o4M(d,n,p),q)],y.p),C.h,q,C.b,C.j,0,q,q)
if(!f)return r
p=d.c
p.toString
p=E.dp(p)
return new B.ac(new B.ah(q,q,new B.c3(C.p,C.p,new B.as((p==null?$.dm():p).a.f,1,C.L,-1),C.p),q,q,q,q,C.V),C.cE,r,q)},
nmg(d,e){var x,w,v,u,t=null,s=e.gf8(e)&&J.nl(d.a.c.z.a[3],new A.kMs(e)).cJ(0,new A.kMt()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
u=B.b2(s?Ak.Kv:Y.cU,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new E.a1X(x,new A.kMu(d,e,s),u,!1),new E.a1X(B.d(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.kMv(d,e),B.b2(B3.uQ,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.a1X(B.d(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.kMw(d,e),B.b2(AP.nh,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.o)},
o4M(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===H.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.n2A(new A.kNU(t+s+f),A.nmg(d,e),u)},
blr(d,e,f){var x=0,w=B.aq(y.H),v,u,t
var $async$blr=B.ar(function(g,h){if(g===1)return B.an(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cK(),$async$blr)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$blr,w)},
nmx(d,e){return A.blr(d,e,new A.kTL(d,e))},
e8o(d,e){var x=0,w=B.aq(y.H),v,u,t
var $async$e8o=B.ar(function(f,g){if(f===1)return B.an(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.lMi(null,new A.kTe(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$e8o)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.blr(d,e,new A.kTf(d,e,u)),$async$e8o)
case 5:case 4:return B.ao(null,w)}})
return B.ap($async$e8o,w)},
kOw(d){return A.o4X(d)},
o4X(d){var x=0,w=B.aq(y.H),v,u,t,s
var $async$kOw=B.ar(function(e,f){if(e===1)return B.an(f,w)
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
return B.ae(A.lMi(new A.kQL(u,d),new A.kQM(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$kOw)
case 2:return B.ao(null,w)}})
return B.ap($async$kOw,w)},
o5c(d){return new A.kSk(d)},
oby(d){return new G.a6(new A.lFi(d),null)},
lMi(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.ab,y.w).w.a.a<600){x=B.aC(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.lN3(x,i))
if(v==null)v=C.aE
return E.mzZ(new A.lN4(e),g,v,u,w,i)}return E.aTW(u,new A.lN5(d,h,e,f,i),g,i)},
l3b(d,e,f){var x,w,v,u,t=null,s=E.a1Z(t,B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=G.a_(f,0,y.h),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.X())
q.push(u.b.$1(u.a<f.length-1))}return B.h(B.a([s,E.bv1(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
o6U(d){var x,w,v,u,t,s,r=null,q="Zeiterfassung",p=d.a.c,o=p.w
p=new D.e(p.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q)
x=y.p
w=B.a([],x)
for(v=0;v<2;++v){u=A6.eJ[v]
t=new D.e(d.a.c.b.b)
w.push(new B.N([t.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),t.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][u.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}s=E.mIc(new A.l9d(d),o.a,p,w)
p=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=E.aXU(B.a([d.giM()],x),r,r,p)
return A.ame(d.kc(new A.l9e(s,d,o)),r,1136,!0,p)},
nn8(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qv(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.WU(E.rN(B.b2(AV.qQ,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.l3x(d),!1,x,v),x)
w=F.R(B.J(v,v,v,new B.a4(!0,new G.a6(new A.l3y(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.B(B.a([x,w,E.WU(E.rN(B.b2(AW.qP,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.l3z(d),!1,u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
o6k(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
a5.toString
a5=E.dp(a5)
if(a5==null)a5=$.dm()
x=a6.c
x.toString
x=E.dp(x)
w=(x==null?$.dm():x).a
x=a6.a.c
v=x.Q
u=x.mA(v)
if(u.length===0)return E.bv3(a4,Ar.tg,a4,B.d(new D.e(a6.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))
x=a6.a.c.pJ(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nt(v),q=r.length,a5=a5.b.ch,p=w.w,o=y.R,n=w.x,m=0;m<r.length;r.length===q||(0,B.H)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).nK(l)
j=a6.a.c
i=j.b.b
h=i===H.ao?"\u060c ":" \xb7 "
j=new D.e(i).aZ(j.hC(v)[B.b7(l)-1])
j=B.a([new B.bQ(h+j,a4,a4,C.a2,a4,a4,a4,a4,a4,a4,new B.aD(!0,n,a4,a4,a4,a4,a4,C.aH,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaO(u),g=new B.m3(h,new A.l2S(l));g.B();){f=h.gF().a
e=f[4]
d=a6.a.c.b.b
a0=D.aX(f[3],d)
d=new D.e(d).fV(f[5])
a1=new D.e(a6.a.c.b.b).fV(f[1])
a2=a6.a.c
a3=a2.b.b===H.ao?"\u060c ":" \xb7 "
i.push(new E.a1W(new B.N(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.N(d+"\u2013"+a1+a3+a2.ca(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.GG(new A.bhW(e,a4),a4),new B.N(new D.e(a6.a.c.b.b).aZ(f[1]-f[5]),a4,a5.u(p),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,!1,a4))}s.push(new E.a1T(new B.N(a4,new B.bQ(k,j,a4,C.a2,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),B.h(i,C.k,a4,C.b,C.j,0,C.c),!1,l,a4))}return E.n2m(s,x,B5.dK,!0,new A.l2T(a6,v),y.k)},
o71(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kt(7,f)
for(x=0;x<7;++x)e[x]=B.U(B.am(a0),B.au(a0),B.aF(a0)+x,0,0,0,0)
w=d.a.c.hC(a0)
v=y.s
u=B.a([],v)
for(f=G.a_(e,0,f),t=J.P(f.a),f=f.b,s=new G.a0(t,f);s.B();){r=s.c
r=r>=0?new B.v(f+r,t.gF()):B.M(B.X())
q=d.a.c.b.b
u.push(new D.e(q).gct()[B.b7(r.b)-1]+" "+new D.e(q).aZ(w[r.a]))}f=d.c
f.toString
f=B.S(f,C.z)
f=f==null?k:f.gT()
f=(f==null?C.w:f).a1(12)
t=d.a.c.b.b
s=new D.e(t).j(j,i,h,g)
t=C.d.aE(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===H.ao?H.ci[B.b7(o)-1]:new D.e(u).gct()[B.b7(o)-1])}u=new D.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=G.a_(w,0,y.S),n=J.P(q.a),q=q.b,m=new G.a0(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gF()):B.M(B.X())
r.push(new N.cO(l.a,l.b/60))}u=B.a([new N.di(u,r)],y.E)
r=new D.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a4(!0,E.n2o(v,180*C.i.H(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
l40(d){var x=0,w=B.aq(y.H),v,u,t
var $async$l40=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=new B.ak(null,y.F)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.lMi(new A.l4m(u,d),new A.l4n(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$l40)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.mA6(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ao(null,w)}})
return B.ap($async$l40,w)},
l4H(d){return new A.l4T(d)},
o6t(d){return new A.l51(d)},
l8n(d){var x=0,w=B.aq(y.H),v
var $async$l8n=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.aTW(null,new A.l8R(d),v,y.y),$async$l8n)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fg(H.bk)}return B.ao(null,w)}})
return B.ap($async$l8n,w)},
l1Z(d,e,f,g,h,i,j){return new A.l2G(e,f,i,d,h,g,j)},
o6H(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.dp(i)
if(i==null)i=$.dm()
x=y.Y
w=A.l3b(d,new D.e(d.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.l7O(d),new A.l7P(d,i.a.fy)],x))
i=d.a.c.b.b
v=new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.l1Z(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gEO(),new A.l7Q(j),K.iB,j.a,y.Q)
t=new D.e(i).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.l3b(d,v,B.a([u,A.l1Z(d,t,new A.l7R(d),new A.l7S(j),Bc.zB,s,y.i),A.l1Z(d,new D.e(i).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.l7T(),new A.l7U(j),H.i9,j.b,y.aa),A.l1Z(d,new D.e(i).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.l7V(d),new A.l7W(j),Bd.Gn,j.c,y.y)],x))
i=d.a.c.b.b
s=E.a1Z(n,B.d(new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=y.p
q=B.h(B.a([s,B.Q(E.n2x(new A.l7Y(d),n,60,5,new A.l7Z(j),new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),1,t/60),n,n)],u),C.k,n,C.b,C.j,0,C.c)
t=new A.l8e(P.eC())
p=A.l3b(d,new D.e(d.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.l8_(d,t),new A.l80(d,t)],x))
o=A.l3b(d,new D.e(d.a.c.b.b).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.l81(d)],x))
x=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.ame(new G.a6(new A.l82(w,q,o,r,p,d),n),n,1136,!0,E.aXU(B.a([d.giM()],u),n,n,x))},
mQB(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gT()
if((x==null?C.w:x).a1(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
eae(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).dI(0)+new D.e(d.a.c.b.b).dI(e):new D.e(x.c.b.b).dI(e)},
o9s(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.aXU(B.a([E.WU(E.rN(B.b2(AL.ok,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.gis(),!1,w,x),w),new G.co(d.giM(),d.z)],y.p),x,x,v)
return A.ame(d.kc(new A.lp2(d)),x,1136,!0,v)},
o87(d,e,f,g){var x,w=null,v=new A.lgr(),u=B.d(e.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
u=E.a1Z(B.d(e.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),u)
x=B.d(f.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return B.h(B.a([v.$2(u,E.a1Z(B.d(f.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x)),v.$3$level(B.jp(e.x6(),d.x,w,w),f.x6(),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
o8Q(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jq("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj9()
v=B.aM(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lim(k),v),v.l("b4.E"))
w=d.c
w.toString
w=E.dp(w)
t=(w==null?$.dm():w).a
w=d.c
w.toString
w=E.dp(w)
s=(w==null?$.dm():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?m:w.gT()
q=(w==null?C.w:w).a1(1)
w=new A.lhR(d,k,s,x,t)
v=C.i.H(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.w:t.x
n=y.p
o=F.B(B.a([new A.c_6(x,10*v,AF.nt),new F.at(1,C.T,B.d(p.toUpperCase(),AG.mo,m,m,m,m,m,m,m,m,s.at.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=d.a
if(x){v=v.c.b.b
v=D.aX(j.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
p=x?t.w:t.x
p=B.a([o,B.d(v,K.jt,m,m,m,m,m,m,m,m,s.r.u(p),m,m,m,m,m)],n)
if(x)p.push(B.d(d.a.c.ca(j.d)+A.mQB(d)+new D.e(d.a.c.b.b).oD(k.a),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))
else{if(r!=null){v=r.a
v=v[1]===H.lk&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
p.push(B.d(new D.e(v.b.b).lf(r,v.d0(r.a[3])),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}v=B.h(p,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.e.$0())
else{l=p.c.jF(C.eD)
l=O.lr(new A.lin(w),d.a.c.a.e.$0(),l,y.k)}return new G.a6(new A.lio(d,u,new A.liL(x,d,q,u),x,E.aXX(B.h(B.a([v,l],n),C.k,m,C.cQ,C.j,8,C.c),!0,AE.lj,m,m,m)),K.iR)},
o99(d){var x=$.du(),w=B.U(B.am(x),B.au(x),B.aF(x)+(1-B.b7(x)),0,0,0,0)
return new G.a6(new A.lkW(d,d.a.c.jd(w),d.a.c.hC(w)),null)},
o8k(d,e,f){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.z.a[4]
p=p==null?r:p.b
x=e.a
w=q.ca(e.d)
v=D.aX(e.b,d.a.c.b.b)
q=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.dp(t)
t=B.dk(r,r,(t==null?$.dm():t).a.x,r,C.kp,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r)}else t=r
t=B.d(v,r,r,r,r,r,r,r,r,r,t,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=p===x?B.J(r,r,r,I.fds,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cW(B.J(r,r,u,E.us(new B.a4(!0,new A.GG(new E.WQ(u,C.m,r,r),new G.aw("today-plan-lead-"+x,q)),r),new A.lgM(d,e),!1,f,s,t,p),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new G.aw("plan-"+x,q))},
ofm(d){var x,w=C.A.ln(C.A.c7(d),B.f5("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.o4(new B.o8(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.o4(new B.o8(C.d.gb7(w)).gai(0))},
mxe(d){var x=0,w=B.aq(y.l),v
var $async$mxe=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.nxy(),$async$mxe)
case 3:v=new A.bM8(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$mxe,w)},
mSX(d){return Av.Ae(new A.lNJ(d),C.ac,null,C.ac,y.H)},
bUG:function bUG(d,e,f){this.c=d
this.d=e
this.a=f},
bUW:function bUW(){var _=this
_.e=_.d=$
_.c=_.a=null},
imF:function imF(d){this.a=d},
imG:function imG(d){this.a=d},
inc:function inc(d){this.a=d},
ind:function ind(d){this.a=d},
irY:function irY(d){this.a=d},
irC:function irC(d,e){this.a=d
this.b=e},
irR:function irR(){},
ioW:function ioW(d){this.a=d},
ioL:function ioL(d){this.a=d},
ioM:function ioM(d,e){this.a=d
this.b=e},
ioN:function ioN(d,e){this.a=d
this.b=e},
ioV:function ioV(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
irk:function irk(){},
inK:function inK(d,e){this.a=d
this.b=e},
inL:function inL(d,e){this.a=d
this.b=e},
ioO:function ioO(d,e){this.a=d
this.b=e},
ioP:function ioP(d,e){this.a=d
this.b=e},
ioQ:function ioQ(d,e){this.a=d
this.b=e},
ioR:function ioR(d,e){this.a=d
this.b=e},
ioS:function ioS(d,e){this.a=d
this.b=e},
ioT:function ioT(d){this.a=d},
bSc:function bSc(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
i1h:function i1h(d,e){this.a=d
this.b=e},
i1m:function i1m(d,e){this.a=d
this.b=e},
i19:function i19(d,e){this.a=d
this.b=e},
i15:function i15(d,e){this.a=d
this.b=e},
i11:function i11(d,e){this.a=d
this.b=e},
i0V:function i0V(d,e){this.a=d
this.b=e},
i0C:function i0C(d,e){this.a=d
this.b=e},
i0W:function i0W(d,e,f){this.a=d
this.b=e
this.c=f},
i0N:function i0N(d){this.a=d},
i0B:function i0B(d,e){this.a=d
this.b=e},
jW8:function jW8(d){this.a=d},
kYU:function kYU(d){this.a=d},
kYT:function kYT(d){this.a=d},
kYH:function kYH(d){this.a=d},
kYt:function kYt(d){this.a=d},
kY0:function kY0(d){this.a=d},
kXB:function kXB(d){this.a=d},
kXA:function kXA(d,e){this.a=d
this.b=e},
kXy:function kXy(){},
kXw:function kXw(d,e){this.a=d
this.b=e},
kWV:function kWV(d,e){this.a=d
this.b=e},
kXz:function kXz(d){this.a=d},
kSC:function kSC(d){this.a=d},
kTZ:function kTZ(){},
kVd:function kVd(){},
kVi:function kVi(d){this.a=d},
kWc:function kWc(d){this.a=d},
kUO:function kUO(d){this.a=d},
kWd:function kWd(d){this.a=d},
kWf:function kWf(d){this.a=d},
kUN:function kUN(){},
kWg:function kWg(d,e){this.a=d
this.b=e},
kUM:function kUM(d){this.a=d},
kWh:function kWh(d,e){this.a=d
this.b=e},
kUL:function kUL(d){this.a=d},
kWi:function kWi(d){this.a=d},
kWj:function kWj(d,e){this.a=d
this.b=e},
kNu:function kNu(d,e){this.a=d
this.b=e},
kNv:function kNv(d,e,f){this.a=d
this.b=e
this.c=f},
kNa:function kNa(d,e,f){this.a=d
this.b=e
this.c=f},
kNw:function kNw(d,e){this.a=d
this.b=e},
kMs:function kMs(d){this.a=d},
kMt:function kMt(){},
kMu:function kMu(d,e,f){this.a=d
this.b=e
this.c=f},
kM7:function kM7(d,e,f){this.a=d
this.b=e
this.c=f},
kMv:function kMv(d,e){this.a=d
this.b=e},
kMw:function kMw(d,e){this.a=d
this.b=e},
kNU:function kNU(d){this.a=d},
kTL:function kTL(d,e){this.a=d
this.b=e},
kTA:function kTA(d,e){this.a=d
this.b=e},
kTe:function kTe(d){this.a=d},
kT5:function kT5(d,e){this.a=d
this.b=e},
kTf:function kTf(d,e,f){this.a=d
this.b=e
this.c=f},
kSk:function kSk(d){this.a=d},
kQM:function kQM(d,e){this.a=d
this.b=e},
kQp:function kQp(d,e){this.a=d
this.b=e},
kPZ:function kPZ(d,e,f){this.a=d
this.b=e
this.c=f},
kPr:function kPr(d,e){this.a=d
this.b=e},
kOP:function kOP(d,e){this.a=d
this.b=e},
kPt:function kPt(d,e){this.a=d
this.b=e},
kOO:function kOO(d,e){this.a=d
this.b=e},
kPu:function kPu(d,e){this.a=d
this.b=e},
kON:function kON(d,e){this.a=d
this.b=e},
kPv:function kPv(d,e){this.a=d
this.b=e},
kOL:function kOL(d,e){this.a=d
this.b=e},
kQL:function kQL(d,e){this.a=d
this.b=e},
kQq:function kQq(d,e){this.a=d
this.b=e},
kQr:function kQr(d,e,f){this.a=d
this.b=e
this.c=f},
kQ_:function kQ_(d){this.a=d},
lFi:function lFi(d){this.a=d},
bfd:function bfd(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lN4:function lN4(d){this.a=d},
lN3:function lN3(d,e){this.a=d
this.b=e},
lN5:function lN5(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lMz:function lMz(d,e){this.a=d
this.b=e},
lMA:function lMA(d){this.a=d},
l9d:function l9d(d){this.a=d},
l9e:function l9e(d,e,f){this.a=d
this.b=e
this.c=f},
l8X:function l8X(d,e,f){this.a=d
this.b=e
this.c=f},
l3x:function l3x(d){this.a=d},
l3y:function l3y(d,e){this.a=d
this.b=e},
l3z:function l3z(d){this.a=d},
l2T:function l2T(d,e){this.a=d
this.b=e},
l2S:function l2S(d){this.a=d},
l4T:function l4T(d){this.a=d},
l4n:function l4n(d,e){this.a=d
this.b=e},
l4m:function l4m(d,e){this.a=d
this.b=e},
l4a:function l4a(d,e){this.a=d
this.b=e},
l51:function l51(d){this.a=d},
l8R:function l8R(d){this.a=d},
l8w:function l8w(d){this.a=d},
l8x:function l8x(d){this.a=d},
l2G:function l2G(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
l2z:function l2z(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
l2d:function l2d(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
l24:function l24(d,e){this.a=d
this.b=e},
l2c:function l2c(d,e,f){this.a=d
this.b=e
this.c=f},
l25:function l25(d,e){this.a=d
this.b=e},
l7O:function l7O(d){this.a=d},
l7P:function l7P(d,e){this.a=d
this.b=e},
l7Q:function l7Q(d){this.a=d},
l5M:function l5M(d,e){this.a=d
this.b=e},
l7R:function l7R(d){this.a=d},
l7S:function l7S(d){this.a=d},
l5L:function l5L(d,e){this.a=d
this.b=e},
l7T:function l7T(){},
l7U:function l7U(d){this.a=d},
l5K:function l5K(d,e){this.a=d
this.b=e},
l7V:function l7V(d){this.a=d},
l7W:function l7W(d){this.a=d},
l5J:function l5J(d,e){this.a=d
this.b=e},
l7Y:function l7Y(d){this.a=d},
l7Z:function l7Z(d){this.a=d},
l5I:function l5I(d,e){this.a=d
this.b=e},
l8e:function l8e(d){this.a=d},
l8_:function l8_(d,e){this.a=d
this.b=e},
l80:function l80(d,e){this.a=d
this.b=e},
l81:function l81(d){this.a=d},
l82:function l82(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aRU:function aRU(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c2M:function c2M(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jmp:function jmp(d){this.a=d},
jmh:function jmh(d,e){this.a=d
this.b=e},
aQD:function aQD(d,e){this.c=d
this.a=e},
bVo:function bVo(){this.d=$
this.c=this.a=null},
iuP:function iuP(d){this.a=d},
ius:function ius(d){this.a=d},
iu0:function iu0(d,e){this.a=d
this.b=e},
iut:function iut(d){this.a=d},
iu_:function iu_(d,e){this.a=d
this.b=e},
iuu:function iuu(d){this.a=d},
itZ:function itZ(d,e){this.a=d
this.b=e},
lp2:function lp2(d){this.a=d},
lo0:function lo0(d){this.a=d},
lnj:function lnj(d){this.a=d},
lnk:function lnk(d,e){this.a=d
this.b=e},
lnl:function lnl(d,e){this.a=d
this.b=e},
lm3:function lm3(){},
lm4:function lm4(d){this.a=d},
lnm:function lnm(d){this.a=d},
lno:function lno(d,e){this.a=d
this.b=e},
lnp:function lnp(d){this.a=d},
lm2:function lm2(d){this.a=d},
lnq:function lnq(d){this.a=d},
lnr:function lnr(d,e){this.a=d
this.b=e},
lm0:function lm0(d,e){this.a=d
this.b=e},
lns:function lns(d,e){this.a=d
this.b=e},
lnt:function lnt(d,e,f){this.a=d
this.b=e
this.c=f},
llZ:function llZ(d){this.a=d},
lm_:function lm_(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
loq:function loq(){},
lgr:function lgr(){},
lim:function lim(d){this.a=d},
liL:function liL(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
ljl:function ljl(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
liW:function liW(d){this.a=d},
liX:function liX(d){this.a=d},
lhR:function lhR(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lin:function lin(d){this.a=d},
lio:function lio(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lkW:function lkW(d,e,f){this.a=d
this.b=e
this.c=f},
lkP:function lkP(d){this.a=d},
lkQ:function lkQ(d){this.a=d},
lgM:function lgM(d,e){this.a=d
this.b=e},
GG:function GG(d,e){this.c=d
this.a=e},
bhW:function bhW(d,e){this.c=d
this.a=e},
jsZ:function jsZ(d){this.a=d},
c_6:function c_6(d,e,f){this.c=d
this.d=e
this.a=f},
cb0:function cb0(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
UE:function UE(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
djs:function djs(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
igy:function igy(){},
djg:function djg(d,e,f){this.c=d
this.d=e
this.a=f},
ifS:function ifS(d,e,f){this.a=d
this.b=e
this.c=f},
bmU:function bmU(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lBk:function lBk(){},
lB2:function lB2(d){this.a=d},
lAC:function lAC(d){this.a=d},
lAD:function lAD(d){this.a=d},
lAE:function lAE(d){this.a=d},
lBZ:function lBZ(d,e){this.a=d
this.b=e},
lzI:function lzI(d){this.a=d},
lzh:function lzh(d){this.a=d},
lzk:function lzk(d){this.a=d},
lzj:function lzj(d){this.a=d},
lzi:function lzi(d){this.a=d},
e3c:function e3c(d){this.a=d},
aPQ:function aPQ(d,e){this.d=d
this.a=e},
bM8:function bM8(d,e){this.c=d
this.a=e},
e35:function e35(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
krF:function krF(d){this.a=d},
krG:function krG(d){this.a=d},
krH:function krH(d){this.a=d},
krD:function krD(d){this.a=d},
krE:function krE(d){this.a=d},
krC:function krC(d,e){this.a=d
this.b=e},
krB:function krB(d){this.a=d},
krA:function krA(d){this.a=d},
lNJ:function lNJ(d){this.a=d},
cfp:function cfp(d,e){this.c=d
this.a=e},
ame(d,e,f,g,h){return new E.MB(d,h,e,g,f,null)},
mIa(d,e,f,g,h,i,j){return new E.Qz(g,i,j,d,h,!0,e,null,null,f,null)}},I,E,R,As,A5,W,At,Au,Av,D,O,Aw,Ax,K,Ay,Az,P,Z,AA,S,H,AB,AC,Q,A6,A_,AD,A7,A0,AE,AF,AG,A8,AH,AI,AJ,N,AK,X,T,AL,AM,AN,AO,A9,AP,AQ,Aa,AR,AS,L,F,AT,M,AU,AV,AW,AX,AY,AZ,B_,B0,B1,Ab,B2,B3,Ac,B4,B5,B6,B7,A1,Ad,A2,B8,B9,Y,Ba,Bb,Bc,Bd,Be,Bf,A3
J=c[1]
B=c[0]
C=c[2]
Ae=c[1010]
Af=c[1011]
Ag=c[1012]
Ah=c[1013]
A4=c[362]
G=c[352]
Ai=c[1021]
Aj=c[1029]
U=c[1026]
Ak=c[1032]
Al=c[1027]
Am=c[1031]
An=c[1018]
Ao=c[399]
Ap=c[776]
Aq=c[1024]
Ar=c[1035]
V=c[351]
A=a.updateHolder(c[37],A)
I=c[1056]
E=c[62]
R=c[679]
As=c[984]
A5=c[182]
W=c[410]
At=c[726]
Au=c[588]
Av=c[345]
D=c[240]
O=c[230]
Aw=c[176]
Ax=c[304]
K=c[948]
Ay=c[321]
Az=c[373]
P=c[186]
Z=c[273]
AA=c[212]
S=c[320]
H=c[945]
AB=c[343]
AC=c[447]
Q=c[211]
A6=c[951]
A_=c[281]
AD=c[950]
A7=c[170]
A0=c[203]
AE=c[980]
AF=c[977]
AG=c[978]
A8=c[979]
AH=c[736]
AI=c[956]
AJ=c[346]
N=c[338]
AK=c[166]
X=c[326]
T=c[363]
AL=c[976]
AM=c[954]
AN=c[1006]
AO=c[1001]
A9=c[250]
AP=c[875]
AQ=c[614]
Aa=c[301]
AR=c[968]
AS=c[202]
L=c[355]
F=c[350]
AT=c[263]
M=c[372]
AU=c[228]
AV=c[972]
AW=c[973]
AX=c[222]
AY=c[1044]
AZ=c[201]
B_=c[964]
B0=c[965]
B1=c[308]
Ab=c[989]
B2=c[981]
B3=c[994]
Ac=c[261]
B4=c[987]
B5=c[627]
B6=c[846]
B7=c[996]
A1=c[997]
Ad=c[1000]
A2=c[998]
B8=c[999]
B9=c[210]
Y=c[604]
Ba=c[158]
Bb=c[1002]
Bc=c[1003]
Bd=c[1004]
Be=c[167]
Bf=c[959]
A3=c[131]
A.cwo.prototype={
h(d){var x,w=this,v=null,u=E.dp(d)
u=E.yF(B.a([null,(u==null?$.dm():u).x2],y.L))
x=w.w
return N.bH(v,!1,new A.eQ4(w),x,v,!0,v,!1,v,v,!1,v,!0,C.r,!1,u,v,v,new A.eQ5(w,w.x),v,L.hI,x,v,v,v,v,v,v)}}
A.cvy.prototype={
h(d){var x=this,w=null,v=E.dp(d)
v=E.yF(B.a([null,(v==null?$.dm():v).x2],y.L))
return N.bH(w,!1,new A.eNE(x),x.w,w,!0,w,!1,w,w,!1,w,!0,C.r,!1,v,w,w,new A.eNF(x,x.x),w,L.af,!1,w,w,w,w,w,w)}}
A.bm4.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.dp(d)
if(h==null)h=$.dm()
x=h.a
w=j.c
v=new Ax.w(B.a([j.x,h.x2],y.L),w)
u=w.k(0,C.H)
t=w.k(0,C.S)
s=v.gO()
if(s==null)s=x.w.C(0)
r=N.iT(E.my(d,v.gi3()).a,!1,L.a9)
q=N.m1(E.my(d,v.gi3()).a,!1,L.a9)
p=E.GZ(v,1/0,1/0,56)
w=E.ui(v,w,s,t?B.dC(x.w.C(0.05),s):s)
o=v.V(d.q(y.I).w)
if(o==null){o=d.q(y.u)==null?0:16
o=new B.K(o,8,o,8)}n=y.p
m=B.a([],n)
if(u)l=x.y
else{l=v.gP()
if(l==null)l=x.w}l=h.b.x.u(l)
k=v.gG()
l=k==null?l:l.I(k)
n=B.a([F.bA(j.d,i,i,i,i,l,i,i,i)],n)
m.push(F.R(B.h(n,C.v,i,C.b,C.f,0,C.c),1))
m.push(Az.aU)
m.push(j.w)
return A5.kX(i,F.B(m,C.h,i,C.b,C.j,0,i,i),w,p,q,i,r,i,i,i,i,o,i,i,i)}}
A.bUG.prototype={
p(){return new A.bUW()}}
A.bUW.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aX(x.as.b.b,w)
v=this.d=new F.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
giW(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aX(x.as.b.c,w)
v=this.e=new F.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
m(){var x=this.gee(),w=$.a3()
x.k1$=w
x.id$=0
x=this.giW()
x.k1$=w
x.id$=0
this.R()},
ceu(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jO(u.d).length===0)return E.bv3(v,An.wO,v,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.dp(u)
if(x==null)x=$.dm()
u=w.a
return new O.qY(u.c.a.c,u.d,new A.imF(x),new A.imG(w),K.lf,v)},
cev(){return new AS.tm(new A.inc(this),new A.ind(this),null)},
cf(){var x=0,w=B.aq(y.H),v=this
var $async$cf=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cK(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fi(null)
return B.ao(null,w)}})
return B.ap($async$cf,w)},
h(d){return new B.bu(new A.irY(this),null,this.a.c.a.c,null)}}
A.bSc.prototype={
h(d){var x,w,v=this,u=null,t=E.dp(d)
if(t==null)t=$.dm()
x=v.c.fV(v.e)
w=v.d
return B.J(u,!0,u,E.us(u,new A.i1h(v,d),!1,!1,u,B.d(w,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(x,u,u,u,u,u,u,u,u,u,t.b.ch.u(t.a.w),u,u,u,u,u)),!1,u,u,u,u,u,!0,u,!1,u,u,u,u,u,u,u,u,u,u,u,u,u,w,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.o,x)}}
A.bfd.prototype={
h(d){var x,w,v,u,t,s,r,q,p=null,o=E.dp(d)
if(o==null)o=$.dm()
x=o.a
w=o.d
v=w.a.hE(Au.aq)
u=this.c
t=u?0:-48
s=this.d
r=s?0:-48
q=x.r.C(0.7)
w=w.b
if(w==null)w=1
t=B.dF(r,new B.ac(new F.bk(x.c,p,p,p,new A3.pq(B.fe(new B.aA(v,v)),new B.as(q,w,C.L,-1))),C.R,p,p),p,p,0,0,t,p)
w=u?4:0
return B.e7(new B.ad(C.N,p,C.a0,C.C,B.a([t,new B.n(new B.K(0,w,0,s?4:0),this.e,p)],y.p),p),C.n,p)}}
A.aRU.prototype={
p(){return new A.c2M(this.$ti.l("c2M<1>"))}}
A.c2M.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.n2F(t,w.e,new A.jmp(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aQD.prototype={
p(){return new A.bVo()}}
A.bVo.prototype={
gcc(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.du()
v=O.ut(x.i(0,B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gcc()
x.k1$=$.a3()
x.id$=0
this.R()},
h(d){return new B.bu(new A.iuP(this),null,this.gcc(),null)}}
A.GG.prototype={
h(d){return B.bd(B.Q(B.bs(this.c,B7.KD),null,null),24,null)}}
A.bhW.prototype={
h(d){var x=null,w=E.dp(d),v=(w==null?$.dm():w).a,u=C.q.a6(C.d.ey(H.bl,new A.jsZ(this)),3)
A:{if(0===u){w=v.as
break A}if(1===u){w=v.ay
break A}w=v.CW
break A}return B.bd(new B.ac(new F.bk(w,x,x,x,new A3.pq(C.nx,new B.as(v.r,1,C.L,-1))),C.R,x,x),14,x)}}
A.c_6.prototype={
h(d){var x,w,v,u=null,t=E.dp(d),s=(t==null?$.dm():t).a
if(N.bR(d)!==L.a9)t=C.ac
else{t=E.dp(d)
t=N.iT((t==null?$.dm():t).Q.b,!1,L.a9)}x=this.d
w=this.c
v=w?s.as:s.e
return A5.kX(u,u,u,u,C.aJ,new B.ah(v,u,A_.e_(w?s.ax:s.r,-1,C.L,1),u,u,u,u,C.V),t,u,x,u,u,u,u,u,x)}}
A.cb0.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.dp(d)
if(q==null)q=$.dm()
x=q.b
w=s.d
v=s.e
u=q.a.x
t=y.p
return E.aXX(B.h(B.a([F.B(B.a([B.b2(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new F.at(1,C.T,B.d(w.toUpperCase(),r,r,r,r,r,r,r,r,r,x.at.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.d.d7(A4.a4),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),!1,r,s.f,w+", "+v,r)}}
A.UE.prototype={
x7(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=G.a_(x,0,y.h),v=J.P(w.a),w=w.b,u=new G.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.X())
r.push(t.b.$1(t.a<x.length-1))}return E.bv1(r,null,s)},
x6(){return this.x7(!0)},
h(d){var x=null,w=B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return B.h(B.a([E.a1Z(B.d(this.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),w),this.x7(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.djs.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.dp(a9)
if(a8==null)a8=$.dm()
x=a8.a
w=$.du()
v=B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.igy())
s=t<=0?60:C.i.a3(N.Sm(1,!0,t/60,0,0,2).d*60)
r=this.c
q=a8.b
p=x.x
o=B.d(r.aZ(s),a7,a7,a7,a7,a7,a7,a7,a7,a7,q.ch.u(p),a7,a7,a7,a7,a7)
n=y.p
m=B.a([],n)
for(u=G.a_(u,0,y.S),l=J.P(u.a),u=u.b,k=new G.a0(l,u),j=y.O,q=q.at,i=this.e,h=x.w,g=r.a===H.ao,f=w.a,e=w.b,w=w.c;k.B();){d=k.c
d=d>=0?new B.v(u+d,l.gF()):B.M(B.X())
a0=d.a
a1=d.b
d=B.U(B.am(v),B.au(v),B.aF(v)+a0,0,0,0,0)
d=r.gct()[B.b7(d)-1]
a2=r.aZ(a1)
a3=""+a0
a4=B.U(B.am(v),B.au(v),B.aF(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.U(B.am(v),B.au(v),B.aF(v)+a0,0,0,0,0)
a5=(g?H.ci[B.b7(a5)-1]:r.gct()[B.b7(a5)-1])[0]}else{a5=B.U(B.am(v),B.au(v),B.aF(v)+a0,0,0,0,0)
a5=g?H.ci[B.b7(a5)-1]:r.gct()[B.b7(a5)-1]}a6=B.U(B.am(v),B.au(v),B.aF(v)+a0,0,0,0,0)
a3=B.h(B.a([new F.bo(1,C.a8,new A.djg(a1/s,a4,new G.aw("today-day-slot-"+a3,j)),a7),new B.N(a5,a7,q.zt(a6.a===f&&a6.b===e&&a6.c===w?h:p,0),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new G.aw("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new F.bo(1,C.a8,new B.df(new B.h4(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.aXX(B.h(B.a([o,F.R(F.B(m,C.k,A1.Ap,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),!1,K.iS,a7,a7,a7)}}
A.djg.prototype={
h(d){var x=null,w=E.dp(d),v=(w==null?$.dm():w).a
return B.Q(new B.u(14,x,new G.a6(new A.ifS(this,v,this.d?AK.rr(v.cx,B.a([v.e],y.Z),3.1):v.as),x),x),x,x)}}
A.bmU.prototype={
gfq(){var x=this.d
return x===$?this.d=Aw.Af(new A.lBk()):x},
m(){var x=this.e
x.k1$=$.a3()
x.id$=0
this.R()},
cK(){var x=0,w=B.aq(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cK=B.ar(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghZ())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.aTW(null,new A.lB2(r),p,y.y),$async$cK)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jH()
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
case 5:case 1:return B.ao(v,w)
case 2:return B.an(t.at(-1),w)}})
return B.ap($async$cK,w)},
bA(d){return this.bjv(d)},
bjv(d){var x=0,w=B.aq(y.H),v,u=this,t
var $async$bA=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cK(),$async$bA)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fi(null)
x=6
return B.ae($.aE.gpB(),$async$bA)
case 6:case 5:if(u.c!=null)u.a.c.fg(d)
case 1:return B.ao(v,w)}})
return B.ap($async$bA,w)},
dz(d){return this.cCx(d)},
cCx(d){var x=0,w=B.aq(y.H),v=this,u,t
var $async$dz=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cK(),$async$dz)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fi(d)
return B.ao(null,w)}})
return B.ap($async$dz,w)},
hz(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===H.dd){v=v.as
v=(v==null?w:v.ghZ())===!0&&x.a.c.jH()}else v=u
else v=u
else v=u
if(v){AA.wP()
v=x.gfq()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.mA6(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
eo(){var x=0,w=B.aq(y.H),v=this,u
var $async$eo=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bA(H.bk),$async$eo)
case 2:if(v.c!=null&&v.a.c.r===H.bk){u=v.a.c
u.fg(H.bk)
u.CW=0
u.W()}return B.ao(null,w)}})
return B.ap($async$eo,w)},
ic(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.CW!=null)return
x=q.c
x.toString
o=new D.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.c)
for(v=0;v<4;++v){u=H.bK[v]
t=new D.e(q.a.c.b.b)
w.push(new S.bW([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],p,p,new A.lBZ(q,u),p,C.ap,p,!0,p))}w.push(new S.bW(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,A.l4H(q),p,C.ap,p,!0,p))
w.push(new S.bW(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,q.gis(),p,C.ap,p,!0,p))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.eC()
w.push(new S.bW(t,p,p,q.gij(),p,C.ap,Z.io(s,new B.cF(C.cX,!P.eC(),!1,!1,r,C.aO),!0),!0,p))}E.nBU(w,x,o)},
giM(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.ab,y.w).w
x=u.glc()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.WU(E.rN(B.b2(Y.fW,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.eC()
v=r+"  "+Z.io(w,new B.cF(C.f9,!P.eC(),!1,!1,v,C.aO),!0)
v=E.WU(E.rN(B.b2(AD.qN,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,v,t),v)
r=v}return r},
kc(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.mIb(E.jL(B.d(N.T(v).gi0(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B2.uU,!1,t,s.ge_(),t),R.auz,x,w)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.cda)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bu(new A.lzI(this),null,this.a.c,null)}}
A.e3c.prototype={
h(d){var x,w=null,v=E.dp(d)
if(v==null)v=$.dm()
x=v.a
return B.J(w,w,w,F.B(B.a([B.bd(new B.ac(new F.bk(x.as,w,w,w,I.b7g),C.R,B.Q(B.b2(B0.qO,w,w,x.at,w,w,w,w,w,w,w,18,w,w),w,w),w),36,w),new F.at(1,C.T,B.d("STINT",w,w,w,w,w,w,w,w,w,v.b.d,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,12,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aPQ.prototype={
h(d){return new B.a4(!0,E.mI2(A.ofm(this.d),null,36,null),null)}}
A.bM8.prototype={
p(){return new A.e35(new B.ak(null,y.t))}}
A.e35.prototype={
gfG(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oY()
w=O.uN(x,v.a.c,$.nHr())
w.dn()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfG().m()
this.R()},
h(d){return new B.bu(new A.krF(this),null,this.gfG().b,null)}}
A.cfp.prototype={
p(){var x=null,w=y.z
return new A.bmU(new F.cA(M.bu,$.a3()),new B.ak(x,y.r),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
var z=a.updateTypes(["a1W(y)","~(k7)","Qx(c)","y(h5)","~()","bI<~>()","ex(c,E)","bm4(c,W<V>,b?)","a6()","WS<~>(b(c))","b8(c,cA,~()?)","a6(c,b?)","kj<m>(c,E)","ki<a8?>(c,b?)","MB(c)","amc(c,+comment,opensDay,position(+at,id,person,status,task,text(aW,m,m,dZ?,m,+(m,m,m,m)),y,jb))","aY1()","bfd(c,x)","~(ep)","aYc(c,cq)","aXY(c)","fj(c)","~(en)","~(em)","hr(c,E)","ho(c,b?)","aYa(c,~(~()))","aQD(c)","~(eD?)","~(eQ)","m(eg)","~(eg)","m(r,fq)","UE(c,iD<aW>)","~(bW)","Cl(c)","a2_(b)","am4(c,b?)","WT(dJ)","hr(c)"])
A.eQ5.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.eQ4.prototype={
$3(d,e,f){var x=null
return A.nnQ(x,new E.bvn(e,x,x),x,e,x,x,this.a.d)},
$S:z+7}
A.eNF.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.eNE.prototype={
$3(d,e,f){var x=null,w=this.a
return A.nnQ(x,new E.WQ(w.w,e,x,x),x,e,x,x,w.d)},
$S:z+7}
A.imF.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,w.b.at.u(w.a.x),C.a1,x,x,x,x)},
$S:58}
A.imG.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aX(t[5],u)
x=t[2]
w=x==="maya"?L.cw:L.fa
x=v.d0(x)
v=t[0]
return E.nNp(null,e.c,x,w,t[3],u,v)},
$S:z+15}
A.inc.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mn(x.d,d)},
$S:1}
A.ind.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.B(B.a([F.R(E.ME(!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.rN(As.pV,x,f,!1,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.co,x,C.b,C.j,8,x,x)},
$S:z+10}
A.irY.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bu(new A.irC(x,v),null,v,null)},
$S:11}
A.irC.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Task details",f="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",e="Estimate (minutes)",d="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a0="Sch\xe4tzung (Minuten)",a1="Priority",a2="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a3="Priorit\xe4t",a4=this.a,a5=this.b,a6=a4.a.c.a.c.jO(a5.b.a),a7=a4.a.c.a.c,a8=a7.x===H.h7,a9=a5.b,b0=a5.c?a5.js(new D.e(a7.b.b)):C.dI,b1=new A.irR()
a7=B.d(new D.e(a4.a.c.a.c.b.b).j(g,f,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
a7=E.aXU(C.aE,N.T(b2).gdB(),a4.git(),a7)
if(a8)x=a4.cev()
else{x=a4.a.c.c
x.toString
w=P.eC()
w=Z.io(x,new B.cF(C.cX,!P.eC(),!1,!1,w,C.aO),!0)
x=a5.ghZ()?a4.a.c.gij():h
w=E.WU(E.zY(!1,B.d(new D.e(a4.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),Aq.p4,!1,h,x),w)
x=w}w=a4.a.c.a.c
v=w.b.b
u=new D.e(v).j(g,f,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
t=y.p
v=B.a([E.mIc(new A.ioL(a4),w.x.a,u,B.a([B.d(new D.e(v).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new D.e(v).pW(a6.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],t))],t)
if(a8)v.push(a4.ceu())
else{w=E.eQ9(B.d(a9.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),R.a5s)
u=new D.e(a4.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.ME(!1,a4.gee(),!0,h,b0.v(0,"title"),h,h,h,h,h,h,u,h,1,h,!1,new A.ioM(a4,a5),h,h,h,h,h)
s=new D.e(a4.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
s=E.ME(!1,a4.giW(),!0,h,h,h,h,h,h,h,h,s,h,7,3,!1,new A.ioN(a4,a5),h,h,h,h,h)
r=new D.e(a4.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
q=B.U(2020,1,1,0,0,0,0)
p=B.U(2040,12,31,0,0,0,0)
p=E.n2v(b0.v(0,"due"),q,r,p,a5.gqV(),a9.f)
r=new D.e(a4.a.c.a.c.b.b).j(e,d,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a0)
q=b0.v(0,"estimate")
o=C.q.H(a9.r,5,480)
q=b1.$3$error(r,new B.a7(C.F,h,h,new B.u(220,h,E.n2B(480,5,new A.ioO(a5,a9),new D.e(a4.a.c.a.c.b.b).j(e,d,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a0),5,o),h),h),q)
o=a4.a.c.a.c.b.b
r=new D.e(o).j(a1,a2,"\u512a\u5148\u5ea6",a3)
o=new D.e(o).j(a1,a2,"\u512a\u5148\u5ea6",a3)
n=B.a([],y.K)
for(m=y.q,l=0;l<3;++l){k=K.jc[l]
j=new D.e(a4.a.c.a.c.b.b)
n.push(new E.MC(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=b1.$2(r,E.n2H(new A.ioP(a5,a9),n,o,a9.w,y.j))
o=new D.e(a4.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
n=B.a([],t)
for(m=a9.x.a,l=0;l<3;++l){i=H.hU[l]
j=new D.e(a4.a.c.a.c.b.b)
n.push(new E.bv_(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.ioQ(a5,i),h))}o=b1.$2(o,new B.a7(C.F,h,h,Aa.i4(n,M.au,8,8),h))
n=a4.a.c.a.c.b.b
m=a9.z
n=B.a([new A.cvy(B.d(new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),a9.y,new A.ioR(a5,a9),h),new A.cwo(B.d(new D.e(n).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m,new A.ioS(a5,a9),h)],t)
if(m){m=a4.a.c.a.c.b.b
n.push(new A.bSc(new D.e(m),new D.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a9.Q,!1,new A.ioT(a5),h))}C.d.D(v,B.a([new B.a7(C.F,h,h,w,h),u,s,new G.a6(new A.ioV(a4,b0,a9,a5),h),p,q,r,o,E.bv1(n,h,h)],t))}return F.pY(!1,A.ame(B.h(v,C.k,h,C.b,C.j,24,C.c),x,720,!0,a7),new A.ioW(a4),y.X)},
$S:z+13}
A.irR.prototype={
$3$error(d,e,f){var x=null,w=f!=null,v=B.a([new B.a4(!0,new E.DC(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!0,w,x),x),e],y.p)
if(w)v.push(new E.Ho(x,f,x,x,x))
return B.h(v,C.k,x,C.b,C.j,0,C.c)},
$2(d,e){return this.$3$error(d,e,null)},
$S:346}
A.ioW.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.ioL.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B4.ly[d]
x.W()
return null},
$S:2}
A.ioM.prototype={
$1(d){return this.b.pi(d,this.a.a.c.a.c.b.b)},
$S:1}
A.ioN.prototype={
$1(d){return this.b.pd(d,this.a.a.c.a.c.b.b)},
$S:1}
A.ioV.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=this,k=null,j=e.b
if(j>=560){x=B.S(d,C.z)
x=x==null?k:x.gT()
w=(x==null?C.w:x).a1(1)<1.5}else w=!1
if(w)j=(j-16)/2
v=new A.irk()
x=l.b
u=x.v(0,"project")
t=l.a
s=new D.e(t.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
r=l.c
q=y.s
p=B.a([],q)
for(o=0;o<3;++o)p.push(H.bl[o].a)
n=l.d
m=y.N
p=v.$2(u,E.mI5(t.a.c.a.c.gl0(),k,s,new A.inK(n,r),p,r.d,m))
x=x.v(0,"assignee")
s=t.a.c.a.c.b.b
u=new D.e(s).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
s=new D.e(s).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
q=B.a([],q)
for(o=0;o<5;++o)q.push(H.bT[o].a)
return F.bf(M.K,B.a([new B.u(j,k,p,k),new B.u(j,k,v.$2(x,E.mI5(t.a.c.a.c.gkZ(),s,u,new A.inL(n,r),q,r.e,m)),k)],y.p),M.au,C.y,M.K,24,16,k)},
$S:z+6}
A.irk.prototype={
$2(d,e){var x=null
return d==null?e:B.h(B.a([e,new E.Ho(x,d,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
$S:905}
A.inK.prototype={
$1(d){var x=this.a
x.b=this.b.oV(d)
x.W()
return null},
$S:1}
A.inL.prototype={
$1(d){var x=this.a
x.b=this.b.oS(d)
x.W()
return null},
$S:1}
A.ioO.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oT(C.i.a3(d))
x.W()}},
$S:92}
A.ioP.prototype={
$1(d){var x=this.a
x.b=this.b.oU(d)
x.W()
return null},
$S:z+18}
A.ioQ.prototype={
$1(d){return this.a.nS(this.b)},
$S:3}
A.ioR.prototype={
$1(d){var x=this.a
x.b=this.b.ns(d)
x.W()
return null},
$S:25}
A.ioS.prototype={
$1(d){var x=this.a
x.b=this.b.nJ(d)
x.W()
return null},
$S:3}
A.ioT.prototype={
$1(d){var x=this.a
x.b=x.b.oW(d)
x.W()
return null},
$S:2}
A.i1h.prototype={
$0(){return this.biB()},
biB(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new N.eD(C.q.cs(o,60),C.q.a6(o,60),0)
o=new A.i1m(q,p)
u=v.b
t=y.G
x=B.a2(u,C.ab,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.ae(E.mzZ(o,u,B.a([new B.aJ(new A.i0V(q,p),null)],y.p),null,s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.ae(E.aTW(null,new A.i0W(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.r.$1(r.a*60+r.b)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.i1m.prototype={
$1(d){return new A9.fj(new A.i19(this.a,this.b),null)},
$S:7}
A.i19.prototype={
$2(d,e){var x=this.a
return E.n2N(this.b.d,new A.i15(x,e),x.a)},
$S:z+26}
A.i15.prototype={
$1(d){if(d!=null)this.b.$1(new A.i11(this.a,d))},
$S:z+28}
A.i11.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.i0V.prototype={
$1(d){var x=null
return E.zY(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.i0C(this.a,d))},
$S:z+35}
A.i0C.prototype={
$0(){var x=this.a.a
B.aC(this.b,!1).aQ(x)
return null},
$S:0}
A.i0W.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.aY0(B.a([E.Qw(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.i0N(d)),E.zY(!1,B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.i0B(this.a,d))],y.p),u,!1,x,v)},
$S:z+2}
A.i0N.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.i0B.prototype={
$0(){var x=this.a.a
B.aC(this.b,!1).aQ(x)
return null},
$S:0}
A.jW8.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(d))},
$S:4}
A.kYU.prototype={
$1(d){var x=this.a.f.gba()
return x==null?null:x.iQ()},
$S:90}
A.kYT.prototype={
$1(d){return A.mSX(new A.kYH(this.a))},
$S:97}
A.kYH.prototype={
$1(d){var x=this.a
return new B.bu(new A.kYt(x),null,x.a.c,null)},
$S:136}
A.kYt.prototype={
$2(d,e){return new G.a6(new A.kY0(this.a),null)},
$S:z+11}
A.kY0.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.wk(new A.kXw(w,x),new A.kXy(),new A.kXz(w),new A.kXA(w,x),462,new A.kXB(w),v,null,y.N)},
$S:z+12}
A.kXB.prototype={
$1(d){if(d==null)this.a.a.c.fi(null)},
$S:62}
A.kXA.prototype={
$1(d){var x=this.a
return x.gfq().rZ(A.o5K(x),this.b)},
$S:7}
A.kXy.prototype={
$1(d){return E.mI7(d,null,y.H)},
$S:z+9}
A.kXw.prototype={
$2(d,e){var x=this.a
return x.gfq().rP(new G.a6(new A.kWV(e,x),null),this.b)},
$S:87}
A.kWV.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bUG(this.b,x,new G.aw(x,y.O))}return x},
$S:10}
A.kXz.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.aXU(C.aE,v,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===K.es&&t.gjx().length!==0
x=B.b2(B_.uP,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.ame(A.oby(AT.pG(E.bv3(v,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,1040,!1,s)},
$S:z+14}
A.kSC.prototype={
$0(){return A.nmI(this.a)},
$S:0}
A.kTZ.prototype={
$1(d){return d.lk()},
$S:z+1}
A.kVd.prototype={
$2(d,e){var x=null
return E.n2r(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kVi(e),!0)},
$S:282}
A.kVi.prototype={
$1(d){return this.a.$0()},
$S:3}
A.kWc.prototype={
$1(d){var x=this.a.a.c
new A.kUO(d).$1(x.c)
x.W()
return null},
$S:1}
A.kUO.prototype={
$1(d){return d.c=this.a},
$S:z+1}
A.kWd.prototype={
$0(){return this.a.a.c.pk()},
$S:0}
A.kWf.prototype={
$0(){var x=this.a.a.c
new A.kUN().$1(x.c)
x.W()
return null},
$S:0}
A.kUN.prototype={
$1(d){return d.a=K.fo},
$S:z+1}
A.kWg.prototype={
$0(){var x=this.a.a.c
new A.kUM(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.kUM.prototype={
$1(d){return d.d=d.d.e3(B.cs([this.a],y.X))},
$S:z+1}
A.kWh.prototype={
$0(){var x=this.a.a.c
new A.kUL(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.kUL.prototype={
$1(d){return d.e=d.e.e3(B.cs([this.a],y.X))},
$S:z+1}
A.kWi.prototype={
$0(){return this.a},
$S:z+16}
A.kWj.prototype={
$2(d,e){var x=this.a,w=x[e]
x=x.length-1
return new A.bfd(e===0,e===x,A.o4C(this.b,w,e<x),new G.aw("task-frame-row-"+w.a,y.O))},
$S:z+17}
A.kNu.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mG(v.a):x.dz(v)},
$S:0}
A.kNv.prototype={
$0(){var x=this.a,w=this.b
return A.blr(x,w,new A.kNa(x,w,this.c))},
$S:0}
A.kNa.prototype={
$0(){return this.a.a.c.iU(this.b,!this.c.y)},
$S:0}
A.kNw.prototype={
$0(){return A.nmx(this.a,this.b)},
$S:0}
A.kMs.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+3}
A.kMt.prototype={
$1(d){return d.y},
$S:z+3}
A.kMu.prototype={
$0(){var x=this.a,w=this.b
return A.blr(x,w,new A.kM7(x,w,this.c))},
$S:0}
A.kM7.prototype={
$0(){return this.a.a.c.iU(this.b,!this.c)},
$S:0}
A.kMv.prototype={
$0(){return A.e8o(this.a,this.b)},
$S:0}
A.kMw.prototype={
$0(){return A.nmx(this.a,this.b)},
$S:0}
A.kNU.prototype={
$2(d,e){var x=this.a
return E.WU(E.rN(Ap.nK,null,e.e,!1,x,null),x)},
$S:z+19}
A.kTL.prototype={
$0(){var x=null,w=this.a,v=w.a.c.p0(this.b),u=w.gfq(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.mA6(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kTA(w,v))},
$S:0}
A.kTA.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pg(this.b)
x.z=w.giY()
x.W()
return null},
$S:0}
A.kTe.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=B.a([],y.p)
for(x=G.a_(H.bl,0,y.P),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=this.a;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.X())
t.a=null
r=t.a=s.b
p.push(new E.a1W(new B.N(D.aX(r.b,u.a.c.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,new A.GG(new A.bhW(r.a,q),q),q,new A.kT5(t,d),!1,s.a<2,q))}return E.bv1(p,q,q)},
$S:z+20}
A.kT5.prototype={
$0(){var x=this.a.a
B.aC(this.b,!1).aQ(x.a)
return null},
$S:0}
A.kTf.prototype={
$0(){return this.a.a.c.oR(this.b,this.c)},
$S:0}
A.kSk.prototype={
$0(){return A.kOw(this.a)},
$S:8}
A.kQM.prototype={
$1(d){return new A9.fj(new A.kQp(this.a,this.b),null)},
$S:z+21}
A.kQp.prototype={
$2(d,e){return B.h(B.a([new G.a6(new A.kPZ(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:126}
A.kPZ.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.ab,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gT()
w=e.b/(x==null?C.w:x).a1(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.d)
for(q=y.n,p=0;p<3;++p){o=K.j3[p]
n=new D.e(x.a.c.b.b)
r.push(new E.B4(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.ePM(r,u,new A.kPr(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.x)
for(m=y.D,p=0;p<3;++p){o=K.j9[p]
l=new D.e(x.a.c.b.b)
n.push(new E.B4(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.ePM(n,u,new A.kPt(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bl[p].a)
l=x.a.c
k=y.N
m=E.mI4(j,j,l.gl0(),r,new A.kPu(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bT[p].a)
return F.bf(M.K,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.mI4(j,j,x.a.c.gkZ(),l,new A.kPv(t,q),n,j,t.d,k),j)],y.p),M.au,C.y,M.K,16,24,j)},
$S:z+6}
A.kPr.prototype={
$1(d){return this.b.$1(new A.kOP(this.a,d))},
$S:z+22}
A.kOP.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kPt.prototype={
$1(d){return this.b.$1(new A.kOO(this.a,d))},
$S:z+23}
A.kOO.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kPu.prototype={
$1(d){return this.b.$1(new A.kON(this.a,d))},
$S:19}
A.kON.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kPv.prototype={
$1(d){return this.b.$1(new A.kOL(this.a,d))},
$S:19}
A.kOL.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.kQL.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.Qw(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.kQq(w,d)),E.zY(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.kQr(this.a,w,d))],y.p)},
$S:214}
A.kQq.prototype={
$0(){A.nmI(this.a)
this.b.$0()},
$S:0}
A.kQr.prototype={
$0(){var x=this.b.a.c
new A.kQ_(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.kQ_.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+1}
A.lFi.prototype={
$2(d,e){var x=null
return F.a5(new B.t(new B.E(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.n,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+24}
A.lN4.prototype={
$1(d){var x=null
return F.a5(this.a.$1(d),C.n,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+39}
A.lN3.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lN5.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.lMz(d,u.e))
if(r==null)r=C.aE
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a5(u.c.$1(d),C.n,t,C.u,t,t,t,t,t,t,!1,C.x)
w=B.a([],y.p)
v=J.cH(r)
if(v.gag(r)>1)C.d.D(w,v.qr(r,v.gag(r)-1))
w.push(E.Qw(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.lMA(d)))
if(v.gf8(r))w.push(v.gb7(r))
return E.aY0(w,x,!1,t,s)},
$S:z+2}
A.lMz.prototype={
$1(d){B.aC(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lMA.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.l9d.prototype={
$1(d){var x=this.a.a.c
x.w=A6.eJ[d]
x.W()
return null},
$S:2}
A.l9e.prototype={
$0(){return new G.a6(new A.l8X(this.a,this.b,this.c),null)},
$S:z+8}
A.l8X.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(F.B(B.a([F.R(i,1),new B.u(280,n,A.nn8(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nn8(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.dp(m)
x=(m==null?$.dm():m).b
m=h.c
m.toString
m=E.dp(m)
if(m==null)m=$.dm()
i=h.a.c
w=i.jd(i.Q)
i=h.a.c
v=i.b.e
u=AX.vv(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gT()
t=(i==null?C.w:i).a1(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gna()
q=E.n2z(n,s,n,u.b,n,new D.e(i).pI(w,v),160*C.i.H(t,1,1.6),u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),n,n,n,n,n,n,n,n,n,x.at.u(m.a.x),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aZ(v),n,n,n,n,n,n,n,n,n,x.r,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).pj(w,v),n,n,n,n,n,n,n,n,n,x.y,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(F.B(B.a([q,F.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.o71(h,h.a.c.Q))
i=A.l4H(h)
m.push(E.zY(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),W.ed,!1,n,i))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.o6k(h,l)
m=l?F.B(B.a([F.R(m,2),F.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.o2C(h)
if(m==null){m=B.a([new A0.hS(A.nlb(h),150,8,n),A.nkR(h)],k)
if(o!=null)m.push(o)
m.push(A.nky(h,220))}else{i=B.aL(A.nlb(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A0.hS(i,150,8,n),new A0.hS(B.a([A.nkR(h),A.nky(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.l3x.prototype={
$0(){return this.a.a.c.jY(-1)},
$S:0}
A.l3y.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.dp(p)
x=(p==null?$.dm():p).b.z
p=this.b
w=B.bc(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gT()
t=AZ.k8(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).pn(q.Q,!0)
return B.d(t<=e.b?p:C.A.ka(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:96}
A.l3z.prototype={
$0(){return this.a.a.c.jY(1)},
$S:0}
A.l2T.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:119}
A.l2S.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:89}
A.l4T.prototype={
$0(){return A.l40(this.a)},
$S:8}
A.l4n.prototype={
$1(d){return new A.aQD(this.a.a.c,this.b)},
$S:z+27}
A.l4m.prototype={
$1(d){var x=null
return B.a([E.zY(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),W.ed,!1,x,new A.l4a(this.a,d))],y.p)},
$S:202}
A.l4a.prototype={
$0(){var x=this.a.gba()
x=x==null?null:x.a.c.oO(x.gcc())
if(x===!0)this.b.$1(!0)},
$S:0}
A.l51.prototype={
$0(){return A.l8n(this.a)},
$S:8}
A.l8R.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.aY0(B.a([E.Qw(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.l8w(d)),E.zY(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.l8x(d))],y.p),x,!0,x,v)},
$S:z+2}
A.l8w.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.l8x.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.l2G.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t),r=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),q=u.$1(t),p=x.d,o=p.c
o.toString
o=E.dp(o)
return B.J(w,!0,w,E.us(w,new A.l2z(t,p,v,x.e,u,x.f,x.r),!1,d,w,r,B.d(q,w,w,w,w,w,w,w,w,w,(o==null?$.dm():o).b.y,w,w,w,w,w)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:225}
A.l2z.prototype={
$0(){return this.biJ()},
biJ(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:p={}
o=v.a
p.a=o
u=v.b
t=u.c
t.toString
s=v.c
r=v.r
x=2
return B.ae(A.lMi(new A.l2c(p,u,r),new A.l2d(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.l2d.prototype={
$1(d){var x=this,w=x.f
return new A.aRU(x.b,x.c,x.d,x.e,new A.l24(x.a,w),null,w.l("aRU<0>"))},
$S(){return this.f.l("aRU<0>(c)")}}
A.l24.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.l2c.prototype={
$1(d){var x=null
return B.a([E.zY(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.l25(this.a,d))],y.p)},
$S(){return this.c.l("Y<b>(~([0?]))")}}
A.l25.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.l7O.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.d0("maya"),t=B.d(v.a.c.d0("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.us(new A.aPQ(u,x),x,!1,d,B.d(new D.e(v.a.c.b.b).j(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+0}
A.l7P.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=this.b,p=B.b2(AY.qR,x,x,q,x,x,x,x,x,x,x,x,x,x)
q=B.d(new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,B.dk(x,x,q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x),x,x,x,x,x)
return B.J(x,!0,x,E.us(new A.GG(p,x),A.o6t(t),!1,d,x,q,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:225}
A.l7Q.prototype={
$1(d){var x=this.a
new A.l5M(x,d).$0()
x.W()
return null},
$S:z+29}
A.l5M.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.l7R.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).wo(d)},
$S:4}
A.l7S.prototype={
$1(d){var x=this.a
new A.l5L(x,d).$0()
x.W()
return null},
$S:9}
A.l5L.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.l7T.prototype={
$1(d){return d.c},
$S:z+30}
A.l7U.prototype={
$1(d){var x=this.a
new A.l5K(x,d).$0()
x.W()
return null},
$S:z+31}
A.l5K.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.l7V.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:304}
A.l7W.prototype={
$1(d){var x=this.a
new A.l5J(x,d).$0()
x.W()
return null},
$S:3}
A.l5J.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.l7Y.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(d*60))},
$S:z+32}
A.l7Z.prototype={
$1(d){var x=this.a
new A.l5I(x,d).$0()
x.W()
return null},
$S:9}
A.l5I.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.l8e.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,new E.aY4(B.a([w?"Cmd":"Ctrl",d],y.s),x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:170}
A.l8_.prototype={
$1(d){var x=null
return E.us(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"))},
$S:z+0}
A.l80.prototype={
$1(d){var x=null
return E.us(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"))},
$S:z+0}
A.l81.prototype={
$1(d){var x=null
return E.us(I.fdy,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,8,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+0}
A.l82.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.B(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.ab,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:47}
A.jmp.prototype={
$1(d){var x=this.a
x.n(new A.jmh(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jmh.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iuP.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gcc(),p=q.f?q.js(r):C.dI,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.r4(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.n2w($.du(),p.v(0,"start"),m,u,o,l,q.gpQ(),n),E.bv1(B.a([new A.bSc(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,!1,new A.ius(t),u)],k),u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(new E.Ho(u,x,u,u,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.a)
for(m=y.W,w=0;w<3;++w){v=H.bl[w]
n.push(new E.B4(v.a,new B.N(D.aX(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.ePM(n,o,new A.iut(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.ME(!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,s,u,5,2,!1,new A.iuu(t),u,u,u,u,u))
return B.h(k,C.k,u,C.b,C.f,16,C.c)},
$S:85}
A.ius.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.iu0(x,d).$0()
w.W()
return null},
$S:2}
A.iu0.prototype={
$0(){return this.a.gcc().c=this.b},
$S:0}
A.iut.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.iu_(x,d).$0()
w.W()
return null},
$S:1}
A.iu_.prototype={
$0(){return this.a.gcc().d=this.b},
$S:0}
A.iuu.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.itZ(x,d).$0()
w.W()
return null},
$S:1}
A.itZ.prototype={
$0(){return this.a.gcc().e=this.b},
$S:0}
A.lp2.prototype={
$0(){return new G.a6(new A.lo0(this.a),null)},
$S:z+8}
A.lo0.prototype={
$2(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=B.S(a5,C.z)
a4=a4==null?a3:a4.gT()
x=(a4==null?C.w:a4).a1(1)
w=a6.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===H.ao?"\u060c ":" \xb7 "
a4=this.a
t=a4.a.c.gnR()
s=new D.e(a4.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=A.eae(a4,1)
q=y.Y
p=B.a([],q)
if(t.length===0)p.push(new A.lnj(a4))
for(o=t.length,n=0;n<t.length;t.length===o||(0,B.H)(t),++n)p.push(new A.lnk(a4,t[n]))
p.push(new A.lnl(a4,t))
m=new A.UE(s,r,p,AM.iT)
l=a4.a.c.god()
s=new D.e(a4.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
r=A.eae(a4,v?3:2)
p=B.a([],q)
if(l.length===0)p.push(new A.lnm(a4))
for(o=G.a_(l,0,y._),k=J.P(o.a),o=o.b,j=new G.a0(k,o);j.B();){i={}
h=j.c
h=h>=0?new B.v(o+h,k.gF()):B.M(B.X())
i.a=i.b=null
i.b=h.a
i.a=h.b
p.push(new A.lno(i,a4))}p.push(new A.lnp(a4))
g=new A.UE(s,r,p,A2.o9)
f=a4.a.c.gmX()
s=new D.e(a4.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
r=A.eae(a4,v?4:5)
p=B.a([],q)
if(f.length===0)p.push(new A.lnq(a4))
for(o=f.length,n=0;n<f.length;f.length===o||(0,B.H)(f),++n)p.push(new A.lnr(f[n],a4))
e=new A.UE(s,r,p,A2.oa)
s=new D.e(a4.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=A.eae(a4,v?2:3)
q=B.a([],q)
for(n=0;n<5;++n)q.push(new A.lns(H.bT[n],a4))
d=new A.UE(s,r,q,A2.n5)
s=a4.a.c.jF(H.iX)
a0=O.lr(new A.lnt(a4,v,u),a4.a.c.a.e.$0(),s,y.k)
s=new A.loq()
a1=new G.co(A.o8Q(a4),a4.w)
a2=new G.co(A.o99(a4),a4.y)
r=a4.a.c.b.b
q=$.du()
p=new D.e(r).gct()[B.b7(q)-1]
o=r===H.ao?"\u060c ":" \xb7 "
q=new D.e(r).hK(q)
r=a4.c
r.toString
r=E.dp(r)
if(r==null)r=$.dm()
k=a4.c
k.toString
k=E.dp(k)
if(k==null)k=$.dm()
k=B.d((p+o+q).toUpperCase(),a3,a3,a3,a3,a3,a3,a3,a3,a3,r.b.at.u(k.a.x),a3,a3,a3,a3,a3)
r=new D.e(a4.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a4.c
q.toString
q=E.dp(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a3,a3,a3,B.d(r,a3,a3,a3,a3,a3,a3,a3,a3,a3,(q==null?$.dm():q).b.c,a3,a3,a3,a3,a3),!1,a3,a3,a3,a3,a3,!1,a3,!1,a3,a3,!0,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.o,a3)],p),C.v,a3,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([X.lN(a3,B.a([new X.fn(a3,a3,B.a([a1,C.an,a2],p))],y.T),A1.nR,T.dB,T.fG),A.o87(a4,m,d,t.length!==0),F.B(B.a([F.R(s.$1(B.a([g,e],p)),1),F.R(a0,1)],p),C.v,a3,C.b,C.j,24,a3,a3)],p))
else C.d.D(q,B.a([a1,a2,B.jp(m,a4.x,a3,a3),g,d,a0,e],p))
return s.$1(q)},
$S:10}
A.lnj.prototype={
$1(d){var x=null
return E.us(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:55}
A.lnk.prototype={
$1(d){return A.o8k(this.a,this.b,d)},
$S:55}
A.lnl.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).oa(new B.aV(t,new A.lm3(),B.aM(t).l("aV<1>")).gag(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.us(I.fdG,new A.lm4(w),!1,d,v,u,x)},
$S:z+0}
A.lm3.prototype={
$1(d){return d.y},
$S:z+3}
A.lm4.prototype={
$0(){return this.a.bA(H.dd)},
$S:0}
A.lnm.prototype={
$1(d){var x=null
return E.us(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:55}
A.lno.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aX(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.us(new A.GG(new A.bhW(w,t),new G.aw("today-blocks-lead-"+r,y.O)),t,!1,d,B.d(new D.e(v).nQ(q)+A.mQB(s)+s.a.c.ca(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:55}
A.lnp.prototype={
$1(d){var x=null,w=this.a
return E.us(I.fdP,new A.lm2(w),!1,d,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+0}
A.lm2.prototype={
$0(){return this.a.bA(H.fm)},
$S:0}
A.lnq.prototype={
$1(d){var x=null
return E.us(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:55}
A.lnr.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aX(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.us(new A.GG(Ag.BQ,new G.aw("today-later-lead-"+w.a,y.O)),new A.lm0(v,w),!1,d,B.d(new D.e(u).gct()[B.b7(w.f)-1]+A.mQB(v)+v.a.c.ca(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+0}
A.lm0.prototype={
$0(){return this.a.dz(this.b)},
$S:0}
A.lns.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aX(u,q)
q=B.d(D.aX(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jq(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aX(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.us(new A.aPQ(x,new G.aw("today-team-lead-"+t,y.O)),v,!1,d,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+0}
A.lnt.prototype={
$2(d,e){var x,w,v,u,t,s,r=this.a,q=new D.e(r.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p=A.eae(r,this.b?5:4),o=B.a([],y.Y)
if(J.fd(r.a.c.z.a[0]))o.push(new A.llZ(r))
for(x=G.a_(r.a.c.z.a[0],0,y.m),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=this.c;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.X())
t.a=t.b=null
t.b=s.a
t.a=s.b
o.push(new A.lm_(t,r,u,e))}return new A.UE(q,p,o,B8.qj)},
$S:z+33}
A.llZ.prototype={
$1(d){var x=null
return E.us(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:55}
A.lm_.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=Y.cU
break
case 1:x=AH.lt
break
case 2:x=Ah.yW
break
case 3:x=Ab.kc
break
default:x=t}x=B.b2(x,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=u.b
v=w.a.c
p=B.d(new D.e(v.b.b).lf(q,v.d0(p[3])),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=w.a.c.b.b
s=s.a.a
v=D.aX(s[4],w)
s=s[0]
q=u.d.b
q.toString
q=new D.e(w).ph(s,q)
return E.us(new A.GG(x,new G.aw("today-feed-lead-"+r,y.O)),t,!1,d,B.d(v+u.c+B.kn(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t)},
$S:z+0}
A.loq.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:63}
A.lgr.prototype={
$3$level(d,e,f){var x=f?T.fG:T.mj
return X.lN(null,B.a([new X.fn(null,null,B.a([d,C.an,e],y.p))],y.T),A1.nR,T.dB,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:176}
A.lim.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+3}
A.liL.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.aTW(null,new A.ljl(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oe(u)
t.z=s.giY()
t.W()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.ljl.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=B.d(o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),m=q.b,l=B.a([E.Qw(B.d(new D.e(m.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,new A.liW(d))],y.p),k=new D.e(m.a.c.b.b).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"),j=q.c,i=C.i.H(j,1,1.6)
j=j>1.4?3:5
x=B.a([],y.c)
for(w=q.d,v=w.length,u=y.s,t=0;t<w.length;w.length===v||(0,B.H)(w),++t){s=w[t]
r=m.a.c
x.push(new S.bW(D.aX(s.b,r.b.b),p,p,p,p,B.a([r.ca(s.d)],u),p,!0,s.a))}return E.aY0(l,B.J(p,p,p,E.n2s(!0,x,k,52*i*j,new A.liX(d),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p),!1,p,n)},
$S:z+2}
A.liW.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.liX.prototype={
$1(d){var x=B.fL(d.x)
B.aC(this.a,!1).aQ(x)
return null},
$S:z+34}
A.lhR.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.e3(s.a)
x=new D.e(t).or(s)
u=new D.e(u.a.c.b.b).p6(x)
t=w.e
t=w.d?t.w:t.x
return new B.i5(B.J(v,v,v,AB.cL(C.F,B.d(x,K.ju,v,v,v,v,v,v,v,v,w.c.f.wZ(t,A4.a4,44,1.1),v,C.U,v,v,v),AC.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.lin.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lio.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.zY(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Aj.Fz,!1,A8.hN,s.goE())
s=u.b.length===0
x=s?t:u.c
w=E.jL(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.Fv,!1,A8.i0,x,t)
if(u.d)v=A7.tH(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.zY(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.Fu,!1,t,s)}s=e.d<1/0?C.a8:C.T
return B.h(B.a([new F.at(1,s,u.e,t),v],y.p),C.k,t,C.cQ,C.f,12,C.c)},
$S:16}
A.lkW.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gT()
x=(o==null?C.w:o).a1(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dI(v.gj9().length)
t=new D.e(o.a.c.b.b).aZ(this.b)
v=o.a.c.b.b
s=new A.cb0(AN.ls,new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lkP(o),Ad.xN)
r=new A.cb0(Ab.kc,new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lkQ(o),Ad.xO)
q=new A.djs(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new Ay.e6(F.B(B.a([F.R(s,1),F.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(F.R(q,1))
else o.push(new B.u(p,148*C.i.H(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lkP.prototype={
$0(){return this.a.bA(H.dd)},
$S:0}
A.lkQ.prototype={
$0(){return this.a.bA(H.fm)},
$S:0}
A.lgM.prototype={
$0(){var x=this.b
return this.a.a.c.iU(B.a([x.a],y.s),!x.y)},
$S:0}
A.jsZ.prototype={
$1(d){return d.a===this.a.c},
$S:104}
A.igy.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ifS.prototype={
$2(d,e){var x,w=null,v=this.b,u=A_.e_(v.f,-1,C.L,1),t=this.a,s=t.c
if(s<=0)t=B6.oB
else{x=e.d
x=C.i.H(x*s,14,x)
t=t.d?w:A_.e_(v.ax,-1,C.L,1.5)
t=new B.u(14,x,new B.ac(new B.ah(this.c,w,t,w,w,w,w,C.V),C.R,w,w),w)}return new B.ac(new B.ah(v.e,w,u,w,w,w,w,C.V),C.R,new B.a7(Ao.bh,w,w,t,w),w)},
$S:243}
A.lBk.prototype={
$1(d){return new E.a2_(d,null)},
$S:z+36}
A.lB2.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.aY0(B.a([E.Qw(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lAC(d)),E.jL(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lAD(d),x),E.zY(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lAE(d))],y.p),u,!1,x,v)},
$S:z+2}
A.lAC.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lAD.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.lAE.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.lBZ.prototype={
$0(){return this.a.bA(this.b)},
$S:0}
A.lzI.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="maya",i="Fieldwork Studio",h=this.a,g=h.a.c
if(!g.f){g=g.b.b
x=B.d(new D.e(g).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
return A.ame(E.mIb(E.zY(!1,B.d(new D.e(g).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,new A.lzh(h)),R.cdg,k,x),k,1040,!0,k)}g=B.a([],y.f)
for(x=G.a_(B.a([new B.v(h.w,L.aF),new B.v(h.x,L.br),new B.v(h.y,L.br),new B.v(h.z,L.aF)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.X())
t=u.a
s=u.b
u=h.a.c.b.b
g.push(new E.a20(s.a,new D.e(u).gkn()[t].a,new D.e(u).gkn()[t].b,s.b))}x=h.a.c
w=x.CW
v=B.a([],y.J)
for(r=0;r<4;++r){u=H.bK[r].a
q=Ai.r8[u]
p=new D.e(h.a.c.b.b)
v.push(new E.am9(new B.c1(q,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)))}u=h.a.c
q=u.r
p=u.as
o=new D.e(u.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
u=u.d0(j)
n=h.a.c.d0(j)
m=B.d(h.a.c.d0(j),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=h.a.c
u=B.J(k,!0,k,E.us(new A.aPQ(n,k),new A.lzi(h),!1,!1,B.d(new D.e(l.b.b).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k),!1,k,k,k,k,k,!0,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,o+", "+u,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,k)
switch(l.r.a){case 0:o=A.o9s(h)
break
case 1:o=A.o6_(h)
break
case 2:o=A.o6U(h)
break
case 3:o=A.o6H(h)
break
default:o=k}return E.n2O(E.ePD(new G.a6(new A.lzj(h),k),o,v,I.fgc,E.nAA(),new A.lzk(h),q.a,p==null,u),x.gpS(),w,g)},
$S:11}
A.lzh.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fg(H.bk)
return null},
$S:0}
A.lzk.prototype={
$1(d){return this.a.bA(H.bK[d])},
$S:2}
A.lzj.prototype={
$2(d,e){var x,w=null,v="Add entry",u="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",t="\u8a18\u9332\u3092\u8ffd\u52a0",s="Eintrag hinzuf\xfcgen",r=this.a,q=r.a
if(e.b<120){q=q.c.b.b
x=new D.e(q).j(v,u,t,s)
q=new D.e(q).j(v,u,t,s)
x=E.WU(E.rN(W.ed,w,A.l4H(r),!0,q,w),x)
r=x}else{r=A.l4H(r)
r=E.zY(!1,B.d(new D.e(q.c.b.b).j(v,u,t,s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),W.ed,!1,w,r)}return r},
$S:910}
A.lzi.prototype={
$0(){return this.a.bA(H.pe)},
$S:0}
A.krF.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfG().b,u=new A.krG(w),t=new A.krH(v),s=t.$1(C.ad),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ad
break
case 2:q=C.I
break}return E.n2n(q,new A.krC(w,v),r,!1,x,new B.lI(v.b.b,x,x),x,new A.krD(u),new A.krE(u),K.ib,s,"Stint")},
$S:z+37}
A.krG.prototype={
$1(d){var x=this.a
return new A.cfp(x.gfG(),x.e)},
$S:7}
A.krH.prototype={
$1(d){var x=this.a,w=E.nCf(x.r,x.f,d)
if(x.c){x=w.b
return E.QA(w.b_,w.c1,w.X,w.K,w.dM,w.cG,w.CW,w.at,w.rx,w.y1,w.c_,w.fP,w.k3,w.p1,w.x1,w.a,w.A,null,w.f,w.y2,w.aG,Bf.hK,w.b0,w.aa,w.am,w.U,w.e,w.dZ,w.as,w.k2,w.w,w.z,w.ah,w.ch,w.fy,w.dx,w.r,w.db,w.xr,w.x2,w.cu,w.ds,w.fx,w.RG,w.Q,w.cv,w.id,w.go,w.d9,w.cA,w.bo,w.ax,w.p4,w.k4,w.R8,w.bm,w.b9,w.bT,w.bN,w.cj,w.aB,w.p2,w.fr,w.x,w.d,w.ak,w.f7,w.p3,w.eG,w.cy,w.bf,w.cd,w.h8,w.cB,w.bF,w.ok,w.c0,w.aA,w.k1,w.b4,w.y,w.ay,w.dy,x,w.ry,w.bb,w.cD,w.cx,w.bP,w.bk,w.to)}return w},
$S:z+38}
A.krD.prototype={
$1(d){return B.a([A.mSX(this.a)],y.g)},
$S:149}
A.krE.prototype={
$1(d){return A.mSX(this.a)},
$S:97}
A.krC.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gT()
if(q==null)q=C.w}else q=new B.c4(q)
q=r.oX(!0,q)
r=this.a
x=B.ay(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a2(0,new B.cF(C.cX,!u,!1,!1,u,C.aO),new A.krA(r))}e.toString
return new O.ho(s,B.hm(Be.Ed(new AJ.hv(x,e,t),new A.krB(r)),q),t)},
$S:z+25}
A.krB.prototype={
$0(){var x=this.a.e.gba()
return x==null?null:x.ic()},
$S:0}
A.krA.prototype={
$0(){var x=this.a.e.gba()
return x==null?null:x.hz()},
$S:0}
A.lNJ.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:130};(function installTearOffs(){var x=a._instance_0u
x(A.bUW.prototype,"git","cf",5)
var w
x(w=A.bmU.prototype,"gij","hz",4)
x(w,"gis","eo",5)
x(w,"glc","ic",4)})();(function inheritance(){var x=a.inheritMany
x(B.j,[A.cwo,A.cvy,A.bm4,A.bSc,A.bfd,A.GG,A.bhW,A.c_6,A.cb0,A.UE,A.djs,A.djg,A.e3c,A.aPQ])
x(B.dS,[A.eQ5,A.eNF,A.i1h,A.i11,A.i0C,A.i0N,A.i0B,A.kSC,A.kWd,A.kWf,A.kWg,A.kWh,A.kWi,A.kNu,A.kNv,A.kNa,A.kNw,A.kMu,A.kM7,A.kMv,A.kMw,A.kTL,A.kTA,A.kT5,A.kTf,A.kSk,A.kOP,A.kOO,A.kON,A.kOL,A.kQq,A.kQr,A.lMA,A.l9e,A.l3x,A.l3z,A.l4T,A.l4a,A.l51,A.l8w,A.l8x,A.l2z,A.l25,A.l5M,A.l5L,A.l5K,A.l5J,A.l5I,A.jmh,A.iu0,A.iu_,A.itZ,A.lp2,A.lm4,A.lm2,A.lm0,A.liL,A.liW,A.lkP,A.lkQ,A.lgM,A.lAC,A.lAD,A.lAE,A.lBZ,A.lzh,A.lzi,A.krB,A.krA])
x(B.da,[A.eQ4,A.eNE,A.inc,A.ind,A.irR,A.ioL,A.ioM,A.ioN,A.inK,A.inL,A.ioO,A.ioP,A.ioQ,A.ioR,A.ioS,A.ioT,A.i1m,A.i15,A.i0V,A.i0W,A.jW8,A.kYU,A.kYT,A.kYH,A.kXB,A.kXA,A.kXy,A.kXz,A.kTZ,A.kVi,A.kWc,A.kUO,A.kUN,A.kUM,A.kUL,A.kMs,A.kMt,A.kTe,A.kQM,A.kPr,A.kPt,A.kPu,A.kPv,A.kQL,A.kQ_,A.lN4,A.lN3,A.lN5,A.lMz,A.l9d,A.l2T,A.l2S,A.l4n,A.l4m,A.l8R,A.l2G,A.l2d,A.l24,A.l2c,A.l7O,A.l7P,A.l7Q,A.l7R,A.l7S,A.l7T,A.l7U,A.l7V,A.l7W,A.l7Z,A.l8e,A.l8_,A.l80,A.l81,A.jmp,A.ius,A.iut,A.iuu,A.lnj,A.lnk,A.lnl,A.lm3,A.lnm,A.lno,A.lnp,A.lnq,A.lnr,A.lns,A.llZ,A.lm_,A.loq,A.lgr,A.lim,A.ljl,A.liX,A.lhR,A.jsZ,A.lBk,A.lB2,A.lzk,A.krG,A.krH,A.krD,A.krE,A.lNJ])
x(B.k,[A.bUG,A.aRU,A.aQD,A.bM8,A.cfp])
x(B.l,[A.bUW,A.c2M,A.bVo,A.bmU,A.e35])
x(B.dW,[A.imF,A.imG,A.irY,A.irC,A.ioW,A.ioV,A.irk,A.i19,A.kYt,A.kY0,A.kXw,A.kWV,A.kVd,A.kWj,A.kNU,A.kQp,A.kPZ,A.lFi,A.l8X,A.l3y,A.l7Y,A.l82,A.iuP,A.lo0,A.lnt,A.lin,A.lio,A.lkW,A.igy,A.ifS,A.lzI,A.lzj,A.krF,A.krC])})()
B.ct(b.typeUniverse,JSON.parse('{"bm4":{"j":[],"b":[]},"cwo":{"j":[],"b":[]},"cvy":{"j":[],"b":[]},"bUG":{"k":[],"b":[]},"bfd":{"j":[],"b":[]},"aRU":{"k":[],"b":[]},"aQD":{"k":[],"b":[]},"bVo":{"l":["aQD"]},"UE":{"j":[],"b":[]},"bmU":{"l":["cfp"]},"bM8":{"k":[],"b":[]},"cfp":{"k":[],"b":[]},"bUW":{"l":["bUG"]},"bSc":{"j":[],"b":[]},"c2M":{"l":["aRU<1>"]},"GG":{"j":[],"b":[]},"bhW":{"j":[],"b":[]},"c_6":{"j":[],"b":[]},"cb0":{"j":[],"b":[]},"djs":{"j":[],"b":[]},"djg":{"j":[],"b":[]},"e3c":{"j":[],"b":[]},"aPQ":{"j":[],"b":[]},"e35":{"l":["bM8"]}}'))
var y=(function rtii(){var x=B.L
return{Q:x("eQ"),u:x("aXZ"),q:x("MC<ep>"),W:x("B4<m>"),D:x("B4<em>"),n:x("B4<en>"),k:x("aW"),I:x("e5"),Z:x("o<f>"),J:x("o<am9>"),o:x("o<a1X>"),K:x("o<MC<ep>>"),a:x("o<B4<m>>"),x:x("o<B4<em>>"),d:x("o<B4<en>>"),V:x("o<Qz>"),f:x("o<a20>"),R:x("o<fC>"),e:x("o<cO>"),E:x("o<di>"),c:x("o<bW>"),C:x("o<er>"),U:x("o<+(dO<l<k>>,jv)>"),g:x("o<d6<@>>"),s:x("o<m>"),T:x("o<fn>"),p:x("o<b>"),L:x("o<b9?>"),Y:x("o<b(y)>"),r:x("ak<fk>"),z:x("ak<l<k>>"),F:x("ak<bVo>"),t:x("ak<bmU>"),w:x("eS"),j:x("ep"),G:x("eD"),b:x("+(dO<l<k>>,jv)"),P:x("+id,name(m,+(m,m,m,m))"),m:x("+at,kind,minutes,person,subject(aW,p6,x,m,+(m,m,m,m))"),_:x("+date,end,id,note,project,start(aW,x,m,+(m,m,m,m),m,x)"),cl:x("fY"),aa:x("eg"),N:x("m"),B:x("em"),A:x("en"),v:x("lO<m>"),O:x("aw<m>"),l:x("b"),h:x("b(y)"),y:x("y"),i:x("r"),S:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.b7g=new A3.pq(C.AI,C.p)
I.cda=new E.amf(null,56,null)
I.fds=new A.c_6(!0,10,AI.kZ)
I.fdy=new A.GG(At.wN,null)
I.fdG=new A.GG(Ae.uT,AO.pw)
I.fdP=new A.GG(Af.qS,null)
I.fgc=new A.e3c(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"oL4","nHr",()=>{var w,v,u,t,s=B.a([],B.L("o<oD>"))
for(w=$.mYC(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wy(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["qbu6+9fMllHIZV0VuNaA5ZfjmU0="]=a.current})($__dart_deferred_initializers__);