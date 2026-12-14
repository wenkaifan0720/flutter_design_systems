((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ae,Af,Ag,Ah,A4,Ai,G,Aj,U,Ak,Al,Am,An,Ao,Ap,Aq,Ar,As,A={
mZ0(d,e,f,g,h,i,j){return new A.bic(g,j,i,f,d,e,h,null)},
cr1:function cr1(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
eGZ:function eGZ(d,e){this.a=d
this.b=e},
eGY:function eGY(d){this.a=d},
cqb:function cqb(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
eEy:function eEy(d,e){this.a=d
this.b=e},
eEx:function eEx(d){this.a=d},
bic:function bic(d,e,f,g,h,i,j,k){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.a=k},
mWs(d){var x,w,v,u,t,s=null,r=Q.x5(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).b4(q)
w=new D.e(d.a.c.b.b).mu(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).b4(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=M.e8
break A}t=M.f2
break A}r=A.mjz(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).b4(o)
u=new D.e(d.a.c.b.b).mu(o)
return B.a([r,A.mjz(s,s,new D.e(d.a.c.b.b).ql(n),w,s,x,u)],y.V)},
nDb(d){var x,w,v,u=null,t=d.a.c.glI().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pF(x.gpX(),t)
x=A.mjz(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
mW8(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.x3(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).gkP()
s=Q.x4(s)
return B.i(B.a([E.a0U(x,B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.aUN(new E.br6(t.c,t.a,t.b,p,0,60,r,s,x),!1,x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
mVQ(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glI().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.dk(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dh():m).b.y,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.dk(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dh():m).b.y,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.x1(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bre(n,m,new A.jF1(d),new D.e(x.b.b).gkP(),Q.x2(x),e,w)],q))}p=B.i(p,C.k,w,C.b,C.j,12,C.c)
return B.i(B.a([E.a0U(w,B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),E.aUN(p,!1,w,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
nGp(d){var x=null
return AU.ww(B.J(x,x,x,B.uf(C.n,x,d.f,C.e4,B.vh(),new A.kEI(d),x,x,C.jm,!1,x,C.jA),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kEJ(d),y.H)},
nFV(d){return new A.kyX(d)},
mXW(d){var x
d.e.fX(L.dt)
x=d.a.c
new A.kAd().$1(x.c)
x.X()},
nGa(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.c,j=l.gjD(),i=J.hh(d.a.c.z.a[3])&&k.go6()
l=d.a.c
x=l.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.aUK(B.a([E.W4(E.rw(B.b2(AR.pJ,m,m,m,m,m,m,m,m,m,m,m,m,m),m,l.gea(),!1,x,m),x),d.gj2()],v),m,m,w)
t=new A.kBl()
w=d.a.c.b.b
x=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(m,m,m,E.mEu(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),m,new A.kCd(d)),!1,m,m,m,m,m,!1,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,x,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)
w=A.nFH(d)
l=k.gj8()
s=d.a
if(l===0)l=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{l=s.c.b.b
l=new D.e(l).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(l).dI(k.gj8())+")"}w=E.jz(B.d(l,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),U.F2,!1,m,w,m)
l=d.a.c
s=l.e
r=B.b2(s?Y.e7:Al.rV,m,m,m,m,m,m,m,m,m,m,m,m,m)
l=l.b.b
l=B.a([x,A7.up(w,m,m,8,E.jz(B.d(s?new D.e(l).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(l).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),r,!1,m,new A.kCe(d),m),8)],v)
if(k.gj8()>0){x=B.a([],v)
w=k.a
if(w!==K.fu)x.push(t.$2(new D.e(d.a.c.b.b).uv(w),new A.kCf(d)))
for(w=k.d,w=w.gaR(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.ci(s),new A.kCg(d,s)))}for(w=k.e,w=w.gaR(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.d6(s),new A.kCh(d,s)))}l.push(Aa.i2(x,L.au,8,8))}if(d.a.c.e)l.push(A.nEX(d))
x=d.a
if(i){w=B.b2(Am.yu,m,m,m,m,m,m,m,m,m,m,m,m,m)
s=x.c
r=s.b.b
q=B.d(new D.e(r).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
p=B.d(new D.e(r).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
o=A.nFV(d)
n=E.br4(E.jz(B.d(new D.e(r).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),m,!1,m,o,m),w,p,q)
w=s}else{w=B.b2(U.EW,m,m,m,m,m,m,m,m,m,m,m,m,m)
s=x.c
r=s.b.b
q=B.d(new D.e(r).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
n=E.br4(m,w,B.d(new D.e(r).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),q)
w=s}x.toString
if(w.y!==K.ex){l=B.aM(l,y.l)
l.push(d.kA(new A.kCi(n)))
return E.mjx(A.akt(B.i(l,C.k,m,C.b,C.j,16,C.c),m,1040,!0,u),w.gea())}l=B.aM(l,y.l)
x=j.length
if(x===0)l.push(n)
else l.push(E.a0U(m,B.d(new D.e(d.a.c.b.b).oP(x),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)))
return E.mjx(A.akt(B1.tC(0,m,C.n,m,C.u,m,L.h6,m,m,m,!1,m,C.y,!1,B.a([new B9.ob(B.i(l,C.k,m,C.b,C.j,16,C.c),m),Ba.NC(new A.kCj(j,d),j.length,m),Bb.Zg],v)),m,1040,!1,u),w.gea())},
nEX(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.mXx(d,V.fR(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.eH2(B.d(new D.e(m.b.b).oS(V.fR(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),R.atg),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bg(L.L,B.a([m,E.PG(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.goR())],w),L.aA,C.x,L.L,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mG(o)
q.D(0,r.d)
r=new V.lP(q,u).gag(0)===0?p:s.c
v.push(new E.BT(R.a_h,r,s.a,s.d,s.f,p,!1,p))}return B.i(B.a([x,E.mjs(v,!1,m)],w),C.k,p,C.b,C.j,8,C.c)},
nF8(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.ct([p],o),m=d.a.c
if(m.e)x=V.fR(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.G4(new E.W0(x,C.l,q,q),q):new A.aMO(o.d6(e.e),q)
m=d.a.c
w=B.d(D.b_(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.ci(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
v=B.d(m+u+new D.e(v).hP(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=f&&d.a.c.e
t=E.u6(new B.a2(!0,o,q),new A.kue(d,e),x,m,v,w,q)
o=d.a.c
if(o.e)t=new B.cY(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=o.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=E.mEy(t,B.a([new Ac.ey(m,q,new A.kug(d,n,e),!1,q),new Ac.ey(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.kuh(d,n),!0,q)],y.C))
if(d.a.c.e)return s
r=F.C(B.a([F.Q(s,1),new B.n(AQ.mp,A.nFi(d,n,p),q)],y.p),C.h,q,C.b,C.j,0,q,q)
if(!f)return r
p=d.c
p.toString
p=E.dk(p)
return new B.ac(new B.aj(q,q,new B.c6(C.p,C.p,new B.al((p==null?$.dh():p).a.f,1,C.K,-1),C.p),q,q,q,q,C.V),C.cB,r,q)},
mXx(d,e){var x,w,v,u,t=null,s=e.gfa(e)&&J.nk(d.a.c.z.a[3],new A.kti(e)).cI(0,new A.ktj()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
u=B.b2(s?Ak.JP:Y.cM,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new E.a0S(x,new A.ktk(d,e,s),u,!1),new E.a0S(B.d(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.ktl(d,e),B.b2(B3.uy,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.a0S(B.d(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.ktm(d,e),B.b2(AP.n6,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.o)},
nFi(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===H.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.mEo(new A.kuF(t+s+f),A.mXx(d,e),u)},
bhB(d,e,f){var x=0,w=B.aq(y.H),v,u,t
var $async$bhB=B.ar(function(g,h){if(g===1)return B.an(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cR(),$async$bhB)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$bhB,w)},
mXM(d,e){return A.bhB(d,e,new A.kA0(d,e))},
e_K(d,e){var x=0,w=B.aq(y.H),v,u,t
var $async$e_K=B.ar(function(f,g){if(f===1)return B.an(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.lqc(null,new A.kzw(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$e_K)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bhB(d,e,new A.kzx(d,e,u)),$async$e_K)
case 5:case 4:return B.ao(null,w)}})
return B.ap($async$e_K,w)},
kva(d){return A.nFs(d)},
nFs(d){var x=0,w=B.aq(y.H),v,u,t,s
var $async$kva=B.ar(function(e,f){if(e===1)return B.an(f,w)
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
return B.ae(A.lqc(new A.kx7(u,d),new A.kx8(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$kva)
case 2:return B.ao(null,w)}})
return B.ap($async$kva,w)},
nFH(d){return new A.kyG(d)},
nLO(d){return new G.a6(new A.ljg(d),null)},
lqc(d,e,f,g,h,i){var x,w,v,u=null
if(B.a4(g,C.af,y.w).w.a.a<600){x=B.aD(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.lqM(x,i))
if(v==null)v=C.aE
return E.mbF(new A.lqN(e),g,v,u,w,i)}return E.aQP(u,new A.lqP(d,h,e,f,i),g,i)},
kJK(d,e,f){var x,w,v,u,t=null,s=E.a0U(t,B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=G.a0(f,0,y.h),w=J.P(x.a),x=x.b,v=new G.a1(w,x);v.B();){u=v.c
u=u>=0?new B.w(x+u,w.gF()):B.M(B.X())
q.push(u.b.$1(u.a<f.length-1))}return B.i(B.a([s,E.br2(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
nHf(d){var x,w,v,u,t,s,r=null,q="Zeiterfassung",p=d.a.c,o=p.w
p=new D.e(p.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q)
x=y.p
w=B.a([],x)
for(v=0;v<2;++v){u=A6.eS[v]
t=new D.e(d.a.c.b.b)
w.push(new B.O([t.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),t.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][u.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}s=E.mjB(new A.kPi(d),o.a,p,w)
p=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=E.aUK(B.a([d.gj2()],x),r,r,p)
return A.akt(d.kA(new A.kPj(s,d,o)),r,1136,!0,p)},
mYj(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qN(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.W4(E.rw(B.b2(AV.qD,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.kK2(d),!1,x,v),x)
w=F.Q(B.J(v,v,v,new B.a2(!0,new G.a6(new A.kK3(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.C(B.a([x,w,E.W4(E.rw(B.b2(AW.qC,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.kK4(d),!1,u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
nGJ(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
a5.toString
a5=E.dk(a5)
if(a5==null)a5=$.dh()
x=a6.c
x.toString
x=E.dk(x)
w=(x==null?$.dh():x).a
x=a6.a.c
v=x.Q
u=x.n2(v)
if(u.length===0)return E.br4(a4,Ar.rW,a4,B.d(new D.e(a6.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))
x=a6.a.c.pQ(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nE(v),q=r.length,a5=a5.b.ch,p=w.w,o=y.R,n=w.x,m=0;m<r.length;r.length===q||(0,B.H)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).oc(l)
j=a6.a.c
i=j.b.b
h=i===H.ao?"\u060c ":" \xb7 "
j=new D.e(i).b4(j.hD(v)[B.b8(l)-1])
j=B.a([new B.bQ(h+j,a4,a4,C.a2,a4,a4,a4,a4,a4,a4,new B.aC(!0,n,a4,a4,a4,a4,a4,C.aF,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaR(u),g=new B.ma(h,new A.kJr(l));g.B();){f=h.gF().a
e=f[4]
d=a6.a.c.b.b
a0=D.b_(f[3],d)
d=new D.e(d).h2(f[5])
a1=new D.e(a6.a.c.b.b).h2(f[1])
a2=a6.a.c
a3=a2.b.b===H.ao?"\u060c ":" \xb7 "
i.push(new E.a0R(new B.O(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.O(d+"\u2013"+a1+a3+a2.ci(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.G4(new A.be6(e,a4),a4),new B.O(new D.e(a6.a.c.b.b).b4(f[1]-f[5]),a4,a5.u(p),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,!1,a4))}s.push(new E.a0O(new B.O(a4,new B.bQ(k,j,a4,C.a2,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),B.i(i,C.k,a4,C.b,C.j,0,C.c),!1,l,a4))}return E.mEa(s,x,B5.dL,!0,new A.kJs(a6,v),y.k)},
nHn(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kx(7,f)
for(x=0;x<7;++x)e[x]=B.T(B.am(a0),B.aw(a0),B.aF(a0)+x,0,0,0,0)
w=d.a.c.hD(a0)
v=y.s
u=B.a([],v)
for(f=G.a0(e,0,f),t=J.P(f.a),f=f.b,s=new G.a1(t,f);s.B();){r=s.c
r=r>=0?new B.w(f+r,t.gF()):B.M(B.X())
q=d.a.c.b.b
u.push(new D.e(q).gcw()[B.b8(r.b)-1]+" "+new D.e(q).b4(w[r.a]))}f=d.c
f.toString
f=B.U(f,C.A)
f=f==null?k:f.gT()
f=(f==null?C.w:f).a7(12)
t=d.a.c.b.b
s=new D.e(t).j(j,i,h,g)
t=C.d.aF(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===H.ao?H.cq[B.b8(o)-1]:new D.e(u).gcw()[B.b8(o)-1])}u=new D.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=G.a0(w,0,y.S),n=J.P(q.a),q=q.b,m=new G.a1(n,q);m.B();){l=m.c
l=l>=0?new B.w(q+l,n.gF()):B.M(B.X())
r.push(new N.cR(l.a,l.b/60))}u=B.a([new N.dr(u,r)],y.E)
r=new D.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a2(!0,E.mEc(v,180*C.i.H(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
kKu(d){var x=0,w=B.aq(y.H),v,u,t
var $async$kKu=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=new B.ak(null,y.F)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.lqc(new A.kKO(u,d),new A.kKP(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$kKu)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.mbN(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ao(null,w)}})
return B.ap($async$kKu,w)},
kL6(d){return new A.kLh(d)},
nGS(d){return new A.kLq(d)},
kOy(d){var x=0,w=B.aq(y.H),v
var $async$kOy=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.aQP(null,new A.kOZ(d),v,y.y),$async$kOy)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fm(H.bm)}return B.ao(null,w)}})
return B.ap($async$kOy,w)},
kIF(d,e,f,g,h,i,j){return new A.kJh(e,f,i,d,h,g,j)},
nH3(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.dk(i)
if(i==null)i=$.dh()
x=y.Y
w=A.kJK(d,new D.e(d.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.kNS(d),new A.kNT(d,i.a.fy)],x))
i=d.a.c.b.b
v=new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.kIF(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gHs(),new A.kNU(j),K.iO,j.a,y.Q)
t=new D.e(i).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.kJK(d,v,B.a([u,A.kIF(d,t,new A.kNV(d),new A.kNW(j),Bc.BR,s,y.i),A.kIF(d,new D.e(i).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.kNX(),new A.kNY(j),H.ik,j.b,y.aa),A.kIF(d,new D.e(i).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.kO_(d),new A.kO0(j),Bd.FS,j.c,y.y)],x))
i=d.a.c.b.b
s=E.a0U(n,B.d(new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=y.p
q=B.i(B.a([s,B.R(E.mEl(new A.kO1(d),n,60,5,new A.kO2(j),new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),1,t/60),n,n)],u),C.k,n,C.b,C.j,0,C.c)
t=new A.kOq(P.eP())
p=A.kJK(d,new D.e(d.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.kO3(d,t),new A.kO4(d,t)],x))
o=A.kJK(d,new D.e(d.a.c.b.b).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.kO5(d)],x))
x=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.akt(new G.a6(new A.kO6(w,q,o,r,p,d),n),n,1136,!0,E.aUK(B.a([d.gj2()],u),n,n,x))},
mrA(d){var x=d.c
x.toString
x=B.U(x,C.A)
x=x==null?null:x.gT()
if((x==null?C.w:x).a7(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
e1y(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).dI(0)+new D.e(d.a.c.b.b).dI(e):new D.e(x.c.b.b).dI(e)},
nJJ(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.aUK(B.a([E.W4(E.rw(B.b2(AL.o8,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.giz(),!1,w,x),w),new G.cp(d.gj2(),d.z)],y.p),x,x,v)
return A.akt(d.kA(new A.l3N(d)),x,1136,!0,v)},
nIt(d,e,f,g){var x,w=null,v=new A.kWu(),u=B.d(e.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
u=E.a0U(B.d(e.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),u)
x=B.d(f.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return B.i(B.a([v.$2(u,E.a0U(B.d(f.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x)),v.$3$level(B.jO(e.wU(),d.x,w,w),f.wU(),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
nJ8(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jA("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj9()
v=B.aO(w).l("aV<1>")
u=B.aM(new B.aV(w,new A.kYj(k),v),v.l("b4.E"))
w=d.c
w.toString
w=E.dk(w)
t=(w==null?$.dh():w).a
w=d.c
w.toString
w=E.dk(w)
s=(w==null?$.dh():w).b
r=B.iB(d.a.c.z.a[0])
w=d.c
w.toString
w=B.U(w,C.A)
w=w==null?m:w.gT()
q=(w==null?C.w:w).a7(1)
w=new A.kXR(d,k,s,x,t)
v=C.i.H(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.w:t.x
n=y.p
o=F.C(B.a([new A.bVg(x,10*v,AF.nj),new F.au(1,C.S,B.d(p.toUpperCase(),AG.mT,m,m,m,m,m,m,m,m,s.at.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=d.a
if(x){v=v.c.b.b
v=D.b_(j.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
p=x?t.w:t.x
p=B.a([o,B.d(v,K.jC,m,m,m,m,m,m,m,m,s.r.u(p),m,m,m,m,m)],n)
if(x)p.push(B.d(d.a.c.ci(j.d)+A.mrA(d)+new D.e(d.a.c.b.b).oT(k.a),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))
else{if(r!=null){v=r.a
v=v[1]===H.lL&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
p.push(B.d(new D.e(v.b.b).lv(r,v.d6(r.a[3])),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}v=B.i(p,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.e.$0())
else{l=p.c.jG(C.eB)
l=O.lz(new A.kYk(w),d.a.c.a.e.$0(),l,y.k)}return new G.a6(new A.kYl(d,u,new A.kYH(x,d,q,u),x,E.aUN(B.i(B.a([v,l],n),C.k,m,C.cO,C.j,8,C.c),!0,AE.lJ,m,m,m)),K.j2)},
nJr(d){var x=$.dz(),w=B.T(B.am(x),B.aw(x),B.aF(x)+(1-B.b8(x)),0,0,0,0)
return new G.a6(new A.l_R(d,d.a.c.jc(w),d.a.c.hD(w)),null)},
nIP(d,e,f){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.z.a[4]
p=p==null?r:p.b
x=e.a
w=q.ci(e.d)
v=D.b_(e.b,d.a.c.b.b)
q=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.dk(t)
t=B.dp(r,r,(t==null?$.dh():t).a.x,r,C.kB,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r)}else t=r
t=B.d(v,r,r,r,r,r,r,r,r,r,t,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=p===x?B.J(r,r,r,I.f6h,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cY(B.J(r,r,u,E.u6(new B.a2(!0,new A.G4(new E.W0(u,C.l,r,r),new G.ax("today-plan-lead-"+x,q)),r),new A.kWN(d,e),!1,f,s,t,p),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new G.ax("plan-"+x,q))},
nPy(d){var x,w=C.z.lc(C.z.ca(d),B.f5("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.nS(new B.nX(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.nS(new B.nX(C.d.gb8(w)).gai(0))},
m91(d){var x=0,w=B.aq(y.l),v
var $async$m91=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.n7n(),$async$m91)
case 3:v=new A.bHC(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$m91,w)},
mtT(d){return Aw.B_(new A.lrs(d),C.ad,null,C.ad,y.H)},
bQ_:function bQ_(d,e,f){this.c=d
this.d=e
this.a=f},
bQe:function bQe(){var _=this
_.e=_.d=$
_.c=_.a=null},
i8x:function i8x(d){this.a=d},
i8y:function i8y(d){this.a=d},
i91:function i91(d){this.a=d},
i93:function i93(d){this.a=d},
idw:function idw(d){this.a=d},
idb:function idb(d,e){this.a=d
this.b=e},
idq:function idq(){},
iau:function iau(d){this.a=d},
iaj:function iaj(d){this.a=d},
iak:function iak(d,e){this.a=d
this.b=e},
iam:function iam(d,e){this.a=d
this.b=e},
iat:function iat(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
icV:function icV(){},
i9w:function i9w(d,e){this.a=d
this.b=e},
i9x:function i9x(d,e){this.a=d
this.b=e},
ian:function ian(d,e){this.a=d
this.b=e},
iao:function iao(d,e){this.a=d
this.b=e},
iap:function iap(d,e){this.a=d
this.b=e},
iaq:function iaq(d,e){this.a=d
this.b=e},
iar:function iar(d,e){this.a=d
this.b=e},
ias:function ias(d){this.a=d},
bNB:function bNB(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
hOK:function hOK(d,e){this.a=d
this.b=e},
hOP:function hOP(d,e){this.a=d
this.b=e},
hOC:function hOC(d,e){this.a=d
this.b=e},
hOy:function hOy(d,e){this.a=d
this.b=e},
hOu:function hOu(d,e){this.a=d
this.b=e},
hOn:function hOn(d,e){this.a=d
this.b=e},
hO4:function hO4(d,e){this.a=d
this.b=e},
hOo:function hOo(d,e,f){this.a=d
this.b=e
this.c=f},
hOf:function hOf(d){this.a=d},
hO3:function hO3(d,e){this.a=d
this.b=e},
jF1:function jF1(d){this.a=d},
kEJ:function kEJ(d){this.a=d},
kEI:function kEI(d){this.a=d},
kEx:function kEx(d){this.a=d},
kEk:function kEk(d){this.a=d},
kDU:function kDU(d){this.a=d},
kDu:function kDu(d){this.a=d},
kDt:function kDt(d,e){this.a=d
this.b=e},
kDr:function kDr(){},
kDq:function kDq(d,e){this.a=d
this.b=e},
kCT:function kCT(d,e){this.a=d
this.b=e},
kDs:function kDs(d){this.a=d},
kyX:function kyX(d){this.a=d},
kAd:function kAd(){},
kBl:function kBl(){},
kBq:function kBq(d){this.a=d},
kCd:function kCd(d){this.a=d},
kAV:function kAV(d){this.a=d},
kCe:function kCe(d){this.a=d},
kCf:function kCf(d){this.a=d},
kAU:function kAU(){},
kCg:function kCg(d,e){this.a=d
this.b=e},
kAT:function kAT(d){this.a=d},
kCh:function kCh(d,e){this.a=d
this.b=e},
kAS:function kAS(d){this.a=d},
kCi:function kCi(d){this.a=d},
kCj:function kCj(d,e){this.a=d
this.b=e},
kue:function kue(d,e){this.a=d
this.b=e},
kug:function kug(d,e,f){this.a=d
this.b=e
this.c=f},
ku_:function ku_(d,e,f){this.a=d
this.b=e
this.c=f},
kuh:function kuh(d,e){this.a=d
this.b=e},
kti:function kti(d){this.a=d},
ktj:function ktj(){},
ktk:function ktk(d,e,f){this.a=d
this.b=e
this.c=f},
ksY:function ksY(d,e,f){this.a=d
this.b=e
this.c=f},
ktl:function ktl(d,e){this.a=d
this.b=e},
ktm:function ktm(d,e){this.a=d
this.b=e},
kuF:function kuF(d){this.a=d},
kA0:function kA0(d,e){this.a=d
this.b=e},
kzR:function kzR(d,e){this.a=d
this.b=e},
kzw:function kzw(d){this.a=d},
kzp:function kzp(d,e){this.a=d
this.b=e},
kzx:function kzx(d,e,f){this.a=d
this.b=e
this.c=f},
kyG:function kyG(d){this.a=d},
kx8:function kx8(d,e){this.a=d
this.b=e},
kwN:function kwN(d,e){this.a=d
this.b=e},
kwp:function kwp(d,e,f){this.a=d
this.b=e
this.c=f},
kw_:function kw_(d,e){this.a=d
this.b=e},
kvt:function kvt(d,e){this.a=d
this.b=e},
kw0:function kw0(d,e){this.a=d
this.b=e},
kvs:function kvs(d,e){this.a=d
this.b=e},
kw1:function kw1(d,e){this.a=d
this.b=e},
kvr:function kvr(d,e){this.a=d
this.b=e},
kw2:function kw2(d,e){this.a=d
this.b=e},
kvp:function kvp(d,e){this.a=d
this.b=e},
kx7:function kx7(d,e){this.a=d
this.b=e},
kwO:function kwO(d,e){this.a=d
this.b=e},
kwP:function kwP(d,e,f){this.a=d
this.b=e
this.c=f},
kwq:function kwq(d){this.a=d},
ljg:function ljg(d){this.a=d},
bbs:function bbs(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lqN:function lqN(d){this.a=d},
lqM:function lqM(d,e){this.a=d
this.b=e},
lqP:function lqP(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lqk:function lqk(d,e){this.a=d
this.b=e},
lql:function lql(d){this.a=d},
kPi:function kPi(d){this.a=d},
kPj:function kPj(d,e,f){this.a=d
this.b=e
this.c=f},
kPc:function kPc(d,e,f){this.a=d
this.b=e
this.c=f},
kK2:function kK2(d){this.a=d},
kK3:function kK3(d,e){this.a=d
this.b=e},
kK4:function kK4(d){this.a=d},
kJs:function kJs(d,e){this.a=d
this.b=e},
kJr:function kJr(d){this.a=d},
kLh:function kLh(d){this.a=d},
kKP:function kKP(d,e){this.a=d
this.b=e},
kKO:function kKO(d,e){this.a=d
this.b=e},
kKE:function kKE(d,e){this.a=d
this.b=e},
kLq:function kLq(d){this.a=d},
kOZ:function kOZ(d){this.a=d},
kOF:function kOF(d){this.a=d},
kOG:function kOG(d){this.a=d},
kJh:function kJh(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
kJa:function kJa(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
kIS:function kIS(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
kIL:function kIL(d,e){this.a=d
this.b=e},
kJ1:function kJ1(d,e,f){this.a=d
this.b=e
this.c=f},
kIM:function kIM(d,e){this.a=d
this.b=e},
kNS:function kNS(d){this.a=d},
kNT:function kNT(d,e){this.a=d
this.b=e},
kNU:function kNU(d){this.a=d},
kM6:function kM6(d,e){this.a=d
this.b=e},
kNV:function kNV(d){this.a=d},
kNW:function kNW(d){this.a=d},
kM5:function kM5(d,e){this.a=d
this.b=e},
kNX:function kNX(){},
kNY:function kNY(d){this.a=d},
kM4:function kM4(d,e){this.a=d
this.b=e},
kO_:function kO_(d){this.a=d},
kO0:function kO0(d){this.a=d},
kM2:function kM2(d,e){this.a=d
this.b=e},
kO1:function kO1(d){this.a=d},
kO2:function kO2(d){this.a=d},
kM1:function kM1(d,e){this.a=d
this.b=e},
kOq:function kOq(d){this.a=d},
kO3:function kO3(d,e){this.a=d
this.b=e},
kO4:function kO4(d,e){this.a=d
this.b=e},
kO5:function kO5(d){this.a=d},
kO6:function kO6(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aOP:function aOP(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
bYR:function bYR(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
j6u:function j6u(d){this.a=d},
j6n:function j6n(d,e){this.a=d
this.b=e},
aNA:function aNA(d,e){this.c=d
this.a=e},
bQG:function bQG(){this.d=$
this.c=this.a=null},
ige:function ige(d){this.a=d},
ifS:function ifS(d){this.a=d},
ift:function ift(d,e){this.a=d
this.b=e},
ifT:function ifT(d){this.a=d},
ifs:function ifs(d,e){this.a=d
this.b=e},
ifU:function ifU(d){this.a=d},
ifr:function ifr(d,e){this.a=d
this.b=e},
l3N:function l3N(d){this.a=d},
l2M:function l2M(d){this.a=d},
l25:function l25(d){this.a=d},
l26:function l26(d,e){this.a=d
this.b=e},
l27:function l27(d,e){this.a=d
this.b=e},
l0Q:function l0Q(){},
l0R:function l0R(d){this.a=d},
l28:function l28(d){this.a=d},
l2a:function l2a(d,e){this.a=d
this.b=e},
l2b:function l2b(d){this.a=d},
l0P:function l0P(d){this.a=d},
l2c:function l2c(d){this.a=d},
l2d:function l2d(d,e){this.a=d
this.b=e},
l0N:function l0N(d,e){this.a=d
this.b=e},
l2e:function l2e(d,e){this.a=d
this.b=e},
l2f:function l2f(d,e,f){this.a=d
this.b=e
this.c=f},
l0L:function l0L(d){this.a=d},
l0M:function l0M(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
l3b:function l3b(){},
kWu:function kWu(){},
kYj:function kYj(d){this.a=d},
kYH:function kYH(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kZg:function kZg(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kYS:function kYS(d){this.a=d},
kYT:function kYT(d){this.a=d},
kXR:function kXR(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
kYk:function kYk(d){this.a=d},
kYl:function kYl(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
l_R:function l_R(d,e,f){this.a=d
this.b=e
this.c=f},
l_E:function l_E(d){this.a=d},
l_F:function l_F(d){this.a=d},
kWN:function kWN(d,e){this.a=d
this.b=e},
G4:function G4(d,e){this.c=d
this.a=e},
be6:function be6(d,e){this.c=d
this.a=e},
jcL:function jcL(d){this.a=d},
bVg:function bVg(d,e,f){this.c=d
this.d=e
this.a=f},
c5P:function c5P(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
TQ:function TQ(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
dcr:function dcr(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
i2G:function i2G(){},
dcf:function dcf(d,e,f){this.c=d
this.d=e
this.a=f},
i2_:function i2_(d,e,f){this.a=d
this.b=e
this.c=f},
biZ:function biZ(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lfn:function lfn(){},
lf6:function lf6(d){this.a=d},
leH:function leH(d){this.a=d},
leI:function leI(d){this.a=d},
leJ:function leJ(d){this.a=d},
lg0:function lg0(d,e){this.a=d
this.b=e},
ldP:function ldP(d){this.a=d},
ldo:function ldo(d){this.a=d},
lds:function lds(d){this.a=d},
ldr:function ldr(d){this.a=d},
ldq:function ldq(d){this.a=d},
dVI:function dVI(d){this.a=d},
aMO:function aMO(d,e){this.d=d
this.a=e},
bHC:function bHC(d,e){this.c=d
this.a=e},
dVB:function dVB(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
k8U:function k8U(d){this.a=d},
k8V:function k8V(d){this.a=d},
k8W:function k8W(d){this.a=d},
k8S:function k8S(d){this.a=d},
k8T:function k8T(d){this.a=d},
k8R:function k8R(d,e){this.a=d
this.b=e},
k8Q:function k8Q(d){this.a=d},
k8P:function k8P(d){this.a=d},
lrs:function lrs(d){this.a=d},
ca7:function ca7(d,e){this.c=d
this.a=e},
akt(d,e,f,g,h){return new E.LU(d,h,e,g,f,null)},
mjz(d,e,f,g,h,i,j){return new E.PJ(g,i,j,d,h,!0,e,null,null,f,null)}},I,E,R,At,V,A5,W,Au,Av,Aw,O,Ax,K,D,Ay,Az,AA,P,Z,AB,S,H,AC,Q,A6,A_,AD,A7,A0,AE,AF,AG,AH,A8,AI,AJ,N,AK,X,T,AL,AM,AN,AO,A9,AP,AQ,Aa,AR,AS,F,L,AT,M,AU,AV,AW,AX,AY,AZ,B_,B0,B1,Ab,B2,B3,Ac,B4,B5,B6,B7,A1,Ad,A2,B8,B9,Ba,Bb,Y,Bc,Bd,Be,Bf,A3
J=c[1]
B=c[0]
C=c[2]
Ae=c[983]
Af=c[984]
Ag=c[985]
Ah=c[986]
A4=c[353]
Ai=c[994]
G=c[343]
Aj=c[1002]
U=c[999]
Ak=c[1005]
Al=c[1000]
Am=c[1004]
An=c[991]
Ao=c[764]
Ap=c[390]
Aq=c[997]
Ar=c[1008]
As=c[438]
A=a.updateHolder(c[36],A)
I=c[1029]
E=c[60]
R=c[669]
At=c[957]
V=c[342]
A5=c[175]
W=c[401]
Au=c[715]
Av=c[579]
Aw=c[336]
O=c[226]
Ax=c[171]
K=c[921]
D=c[233]
Ay=c[306]
Az=c[310]
AA=c[364]
P=c[181]
Z=c[268]
AB=c[207]
S=c[309]
H=c[918]
AC=c[332]
Q=c[206]
A6=c[924]
A_=c[276]
AD=c[923]
A7=c[165]
A0=c[195]
AE=c[953]
AF=c[950]
AG=c[951]
AH=c[337]
A8=c[952]
AI=c[725]
AJ=c[929]
N=c[328]
AK=c[164]
X=c[325]
T=c[354]
AL=c[949]
AM=c[927]
AN=c[979]
AO=c[974]
A9=c[247]
AP=c[861]
AQ=c[605]
Aa=c[297]
AR=c[941]
AS=c[194]
F=c[341]
L=c[363]
AT=c[255]
M=c[346]
AU=c[223]
AV=c[945]
AW=c[946]
AX=c[215]
AY=c[1017]
AZ=c[205]
B_=c[937]
B0=c[938]
B1=c[298]
Ab=c[962]
B2=c[954]
B3=c[967]
Ac=c[252]
B4=c[960]
B5=c[618]
B6=c[830]
B7=c[969]
A1=c[970]
Ad=c[973]
A2=c[971]
B8=c[972]
B9=c[203]
Ba=c[148]
Bb=c[975]
Y=c[595]
Bc=c[976]
Bd=c[977]
Be=c[163]
Bf=c[932]
A3=c[128]
A.cr1.prototype={
h(d){var x,w=this,v=null,u=E.dk(d)
u=E.ye(B.a([null,(u==null?$.dh():u).x2],y.L))
x=w.w
return N.bL(v,!1,new A.eGY(w),x,v,!0,v,!1,v,v,!1,v,!0,C.r,!1,u,v,v,new A.eGZ(w,w.x),v,M.hN,x,v,v,v,v,v,v)}}
A.cqb.prototype={
h(d){var x=this,w=null,v=E.dk(d)
v=E.ye(B.a([null,(v==null?$.dh():v).x2],y.L))
return N.bL(w,!1,new A.eEx(x),x.w,w,!0,w,!1,w,w,!1,w,!0,C.r,!1,v,w,w,new A.eEy(x,x.x),w,M.ag,!1,w,w,w,w,w,w)}}
A.bic.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.dk(d)
if(h==null)h=$.dh()
x=h.a
w=j.c
v=new Ay.v(B.a([j.x,h.x2],y.L),w)
u=w.k(0,C.I)
t=w.k(0,C.U)
s=v.gO()
if(s==null)s=x.w.C(0)
r=N.iL(E.me(d,v.ghW()).a,!1,M.a8)
q=N.lM(E.me(d,v.ghW()).a,!1,M.a8)
p=E.Gn(v,1/0,1/0,56)
w=E.tX(v,w,s,t?B.dB(x.w.C(0.05),s):s)
o=v.V(d.q(y.I).w)
if(o==null){o=d.q(y.u)==null?0:16
o=new B.K(o,8,o,8)}n=y.p
m=B.a([],n)
if(u)l=x.y
else{l=v.gP()
if(l==null)l=x.w}l=h.b.x.u(l)
k=v.gG()
l=k==null?l:l.I(k)
n=B.a([F.bG(j.d,i,i,i,i,l,i,i,i)],n)
m.push(F.Q(B.i(n,C.v,i,C.b,C.f,0,C.c),1))
m.push(AA.aT)
m.push(j.w)
return A5.kW(i,F.C(m,C.h,i,C.b,C.j,0,i,i),w,p,q,i,r,i,i,i,i,o,i,i,i)}}
A.bQ_.prototype={
p(){return new A.bQe()}}
A.bQe.prototype={
geo(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.b_(x.as.b.b,w)
v=this.d=new F.cB(new B.dC(w,C.cJ,C.bF),$.a3())}return v},
gj0(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.b_(x.as.b.c,w)
v=this.e=new F.cB(new B.dC(w,C.cJ,C.bF),$.a3())}return v},
m(){var x=this.geo(),w=$.a3()
x.k1$=w
x.id$=0
x=this.gj0()
x.k1$=w
x.id$=0
this.R()},
cbt(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jS(u.d).length===0)return E.br4(v,An.ww,v,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.dk(u)
if(x==null)x=$.dh()
u=w.a
return new O.re(u.c.a.c,u.d,new A.i8x(x),new A.i8y(w),K.kZ,v)},
cbu(){return new AS.tz(new A.i91(this),new A.i93(this),null)},
cj(){var x=0,w=B.aq(y.H),v=this
var $async$cj=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cR(),$async$cj)
case 2:if(e&&v.c!=null)v.a.c.a.c.fv(null)
return B.ao(null,w)}})
return B.ap($async$cj,w)},
h(d){return new B.bx(new A.idw(this),null,this.a.c.a.c,null)}}
A.bNB.prototype={
h(d){var x,w,v=this,u=null,t=E.dk(d)
if(t==null)t=$.dh()
x=v.c.h2(v.e)
w=v.d
return B.J(u,!0,u,E.u6(u,new A.hOK(v,d),!1,!1,u,B.d(w,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(x,u,u,u,u,u,u,u,u,u,t.b.ch.u(t.a.w),u,u,u,u,u)),!1,u,u,u,u,u,!0,u,!1,u,u,u,u,u,u,u,u,u,u,u,u,u,w,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.o,x)}}
A.bbs.prototype={
h(d){var x,w,v,u,t,s,r,q,p=null,o=E.dk(d)
if(o==null)o=$.dh()
x=o.a
w=o.d
v=w.a.hB(Av.ap)
u=this.c
t=u?0:-48
s=this.d
r=s?0:-48
q=x.r.C(0.7)
w=w.b
if(w==null)w=1
t=B.dH(r,new B.ac(new F.bj(x.c,p,p,p,new A3.pa(B.fa(new B.aB(v,v)),new B.al(q,w,C.K,-1))),C.R,p,p),p,p,0,0,t,p)
w=u?4:0
return B.e7(new B.ad(C.N,p,C.a0,C.B,B.a([t,new B.n(new B.K(0,w,0,s?4:0),this.e,p)],y.p),p),C.n,p)}}
A.aOP.prototype={
p(){return new A.bYR(this.$ti.l("bYR<1>"))}}
A.bYR.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.i(B.a([E.mEt(t,w.e,new A.j6u(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aNA.prototype={
p(){return new A.bQG()}}
A.bQG.prototype={
gcn(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dz()
v=O.uG(x.i(0,B.T(B.am(w),B.aw(w),B.aF(w)+(1-B.b8(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aJ()
u.d=v
t=v}return t},
m(){var x=this.gcn()
x.k1$=$.a3()
x.id$=0
this.R()},
h(d){return new B.bx(new A.ige(this),null,this.gcn(),null)}}
A.G4.prototype={
h(d){return B.bi(B.R(B.bB(this.c,B7.JX),null,null),24,null)}}
A.be6.prototype={
h(d){var x=null,w=E.dk(d),v=(w==null?$.dh():w).a,u=C.q.a5(C.d.eN(H.bn,new A.jcL(this)),3)
A:{if(0===u){w=v.as
break A}if(1===u){w=v.ay
break A}w=v.CW
break A}return B.bi(new B.ac(new F.bj(w,x,x,x,new A3.pa(C.nm,new B.al(v.r,1,C.K,-1))),C.R,x,x),14,x)}}
A.bVg.prototype={
h(d){var x,w,v,u=null,t=E.dk(d),s=(t==null?$.dh():t).a
if(N.bP(d)!==M.a8)t=C.ad
else{t=E.dk(d)
t=N.iL((t==null?$.dh():t).Q.b,!1,M.a8)}x=this.d
w=this.c
v=w?s.as:s.e
return A5.kW(u,u,u,u,C.aI,new B.aj(v,u,A_.dY(w?s.ax:s.r,-1,C.K,1),u,u,u,u,C.V),t,u,x,u,u,u,u,u,x)}}
A.c5P.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.dk(d)
if(q==null)q=$.dh()
x=q.b
w=s.d
v=s.e
u=q.a.x
t=y.p
return E.aUN(B.i(B.a([F.C(B.a([B.b2(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new F.au(1,C.S,B.d(w.toUpperCase(),r,r,r,r,r,r,r,r,r,x.at.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.d.d4(A4.a5),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),!1,r,s.f,w+", "+v,r)}}
A.TQ.prototype={
wV(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=G.a0(x,0,y.h),v=J.P(w.a),w=w.b,u=new G.a1(v,w);u.B();){t=u.c
t=t>=0?new B.w(w+t,v.gF()):B.M(B.X())
r.push(t.b.$1(t.a<x.length-1))}return E.br2(r,null,s)},
wU(){return this.wV(!0)},
h(d){var x=null,w=B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return B.i(B.a([E.a0U(B.d(this.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),w),this.wV(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.dcr.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.dk(a9)
if(a8==null)a8=$.dh()
x=a8.a
w=$.dz()
v=B.T(B.am(w),B.aw(w),B.aF(w)+(1-B.b8(w)),0,0,0,0)
u=this.d
t=C.d.aL(u,0,new A.i2G())
s=t<=0?60:C.i.a4(N.Rw(1,!0,t/60,0,0,2).d*60)
r=this.c
q=a8.b
p=x.x
o=B.d(r.b4(s),a7,a7,a7,a7,a7,a7,a7,a7,a7,q.ch.u(p),a7,a7,a7,a7,a7)
n=y.p
m=B.a([],n)
for(u=G.a0(u,0,y.S),l=J.P(u.a),u=u.b,k=new G.a1(l,u),j=y.O,q=q.at,i=this.e,h=x.w,g=r.a===H.ao,f=w.a,e=w.b,w=w.c;k.B();){d=k.c
d=d>=0?new B.w(u+d,l.gF()):B.M(B.X())
a0=d.a
a1=d.b
d=B.T(B.am(v),B.aw(v),B.aF(v)+a0,0,0,0,0)
d=r.gcw()[B.b8(d)-1]
a2=r.b4(a1)
a3=""+a0
a4=B.T(B.am(v),B.aw(v),B.aF(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.T(B.am(v),B.aw(v),B.aF(v)+a0,0,0,0,0)
a5=(g?H.cq[B.b8(a5)-1]:r.gcw()[B.b8(a5)-1])[0]}else{a5=B.T(B.am(v),B.aw(v),B.aF(v)+a0,0,0,0,0)
a5=g?H.cq[B.b8(a5)-1]:r.gcw()[B.b8(a5)-1]}a6=B.T(B.am(v),B.aw(v),B.aF(v)+a0,0,0,0,0)
a3=B.i(B.a([new F.bv(1,C.a9,new A.dcf(a1/s,a4,new G.ax("today-day-slot-"+a3,j)),a7),new B.O(a5,a7,q.ER(a6.a===f&&a6.b===e&&a6.c===w?h:p,0),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new G.ax("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new F.bv(1,C.a9,new B.dg(new B.hj(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.aUN(B.i(B.a([o,F.Q(F.C(m,C.k,A1.zU,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),!1,K.j3,a7,a7,a7)}}
A.dcf.prototype={
h(d){var x=null,w=E.dk(d),v=(w==null?$.dh():w).a
return B.R(new B.u(14,x,new G.a6(new A.i2_(this,v,this.d?AK.r6(v.cx,B.a([v.e],y.Z),3.1):v.as),x),x),x,x)}}
A.biZ.prototype={
gfL(){var x=this.d
return x===$?this.d=Ax.B1(new A.lfn()):x},
m(){var x=this.e
x.k1$=$.a3()
x.id$=0
this.R()},
cR(){var x=0,w=B.aq(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cR=B.ar(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.gi8())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.aQP(null,new A.lf6(r),p,y.y),$async$cR)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jI()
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
return B.ap($async$cR,w)},
bJ(d){return this.bhE(d)},
bhE(d){var x=0,w=B.aq(y.H),v,u=this,t
var $async$bJ=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cR(),$async$bJ)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fv(null)
x=6
return B.ae($.aE.gpH(),$async$bJ)
case 6:case 5:if(u.c!=null)u.a.c.fm(d)
case 1:return B.ao(v,w)}})
return B.ap($async$bJ,w)},
dE(d){return this.czh(d)},
czh(d){var x=0,w=B.aq(y.H),v=this,u,t
var $async$dE=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cR(),$async$dE)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fv(d)
return B.ao(null,w)}})
return B.ap($async$dE,w)},
hC(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===H.dg){v=v.as
v=(v==null?w:v.gi8())===!0&&x.a.c.jI()}else v=u
else v=u
else v=u
if(v){AB.xl()
v=x.gfL()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.mbN(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
eK(){var x=0,w=B.aq(y.H),v=this,u
var $async$eK=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bJ(H.bm),$async$eK)
case 2:if(v.c!=null&&v.a.c.r===H.bm){u=v.a.c
u.fm(H.bm)
u.CW=0
u.X()}return B.ao(null,w)}})
return B.ap($async$eK,w)},
ig(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.CW!=null)return
x=q.c
x.toString
o=new D.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.c)
for(v=0;v<4;++v){u=H.bN[v]
t=new D.e(q.a.c.b.b)
w.push(new S.bY([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],p,p,new A.lg0(q,u),p,C.ar,p,!0,p))}w.push(new S.bY(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,A.kL6(q),p,C.ar,p,!0,p))
w.push(new S.bY(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,q.giz(),p,C.ar,p,!0,p))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.eP()
w.push(new S.bY(t,p,p,q.giq(),p,C.ar,Z.iG(s,new B.cI(C.cZ,!P.eP(),!1,!1,r,C.aO),!0),!0,p))}E.nbE(w,x,o)},
gj2(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a4(r,C.af,y.w).w
x=u.glm()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.W4(E.rw(B.b2(Y.fJ,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.eP()
v=r+"  "+Z.iG(w,new B.cI(C.fd,!P.eP(),!1,!1,v,C.aO),!0)
v=E.W4(E.rw(B.b2(AD.qA,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,v,t),v)
r=v}return r},
kA(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.mjA(E.jz(B.d(N.S(v).gi4(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B2.uC,!1,t,s.gea(),t),R.ate,x,w)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.c9s)
s=B.J(t,t,t,B.i(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bx(new A.ldP(this),null,this.a.c,null)}}
A.dVI.prototype={
h(d){var x,w=null,v=E.dk(d)
if(v==null)v=$.dh()
x=v.a
return B.J(w,w,w,F.C(B.a([B.bi(new B.ac(new F.bj(x.as,w,w,w,I.b4U),C.R,B.R(B.b2(B0.qB,w,w,x.at,w,w,w,w,w,w,w,18,w,w),w,w),w),36,w),new F.au(1,C.S,B.d("STINT",w,w,w,w,w,w,w,w,w,v.b.d,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,12,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aMO.prototype={
h(d){return new B.a2(!0,E.mjr(A.nPy(this.d),null,36,null),null)}}
A.bHC.prototype={
p(){return new A.dVB(new B.ak(null,y.t))}}
A.dVB.prototype={
gfZ(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pd()
w=O.v6(x,v.a.c,$.nh9())
w.dt()
v.d!==$&&B.aJ()
v.d=w
u=w}return u},
m(){this.gfZ().m()
this.R()},
h(d){return new B.bx(new A.k8U(this),null,this.gfZ().b,null)}}
A.ca7.prototype={
p(){var x=null,w=y.z
return new A.biZ(new F.cB(L.bt,$.a3()),new B.ak(x,y.r),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
var z=a.updateTypes(["a0R(z)","~(ki)","PH(c)","z(h7)","~()","bI<~>()","ev(c,E)","bic(c,W<V>,b?)","a6()","W2<~>(b(c))","ba(c,cB,~()?)","a6(c,b?)","kz<l>(c,E)","ky<a8?>(c,b?)","LU(c)","akr(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dV?,l,+(l,l,l,l)),z,ji))","aUS()","bbs(c,x)","~(ep)","aV2(c,cx)","aUO(c)","fg(c)","~(eo)","~(en)","hz(c,E)","hr(c,b?)","aV0(c,~(~()))","aNA(c)","~(eN?)","~(eR)","l(ek)","~(ek)","l(r,fz)","TQ(c,iI<aX>)","~(bY)","BT(c)","a0V(b)","akj(c,b?)","W3(dE)","hz(c)"])
A.eGZ.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.eGY.prototype={
$3(d,e,f){var x=null
return A.mZ0(x,new E.bro(e,x,x),x,e,x,x,this.a.d)},
$S:z+7}
A.eEy.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.eEx.prototype={
$3(d,e,f){var x=null,w=this.a
return A.mZ0(x,new E.W0(w.w,e,x,x),x,e,x,x,w.d)},
$S:z+7}
A.i8x.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,w.b.at.u(w.a.x),C.a1,x,x,x,x)},
$S:61}
A.i8y.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.b_(t[5],u)
x=t[2]
w=x==="maya"?M.cC:M.fp
x=v.d6(x)
v=t[0]
return E.nn8(null,e.c,x,w,t[3],u,v)},
$S:z+15}
A.i91.prototype={
$1(d){var x=this.a.a
return x.c.a.c.ms(x.d,d)},
$S:1}
A.i93.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.Q(E.LX(!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.rw(At.pK,x,f,!1,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.ct,x,C.b,C.j,8,x,x)},
$S:z+10}
A.idw.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.idb(x,v),null,v,null)},
$S:11}
A.idb.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Task details",f="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",e="Estimate (minutes)",d="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a0="Sch\xe4tzung (Minuten)",a1="Priority",a2="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a3="Priorit\xe4t",a4=this.a,a5=this.b,a6=a4.a.c.a.c.jS(a5.b.a),a7=a4.a.c.a.c,a8=a7.x===H.h8,a9=a5.b,b0=a5.c?a5.jB(new D.e(a7.b.b)):C.dI,b1=new A.idq()
a7=B.d(new D.e(a4.a.c.a.c.b.b).j(g,f,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
a7=E.aUK(C.aE,N.S(b2).gdB(),a4.gik(),a7)
if(a8)x=a4.cbu()
else{x=a4.a.c.c
x.toString
w=P.eP()
w=Z.iG(x,new B.cI(C.cZ,!P.eP(),!1,!1,w,C.aO),!0)
x=a5.gi8()?a4.a.c.giq():h
w=E.W4(E.zw(!1,B.d(new D.e(a4.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),Aq.oS,!1,h,x),w)
x=w}w=a4.a.c.a.c
v=w.b.b
u=new D.e(v).j(g,f,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
t=y.p
v=B.a([E.mjB(new A.iaj(a4),w.x.a,u,B.a([B.d(new D.e(v).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new D.e(v).q8(a6.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],t))],t)
if(a8)v.push(a4.cbt())
else{w=E.eH2(B.d(a9.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),R.a4m)
u=new D.e(a4.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.LX(!1,a4.geo(),!0,h,b0.v(0,"title"),h,h,h,h,h,h,u,h,1,h,!1,new A.iak(a4,a5),h,h,h,h,h)
s=new D.e(a4.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
s=E.LX(!1,a4.gj0(),!0,h,h,h,h,h,h,h,h,s,h,7,3,!1,new A.iam(a4,a5),h,h,h,h,h)
r=new D.e(a4.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
q=B.T(2020,1,1,0,0,0,0)
p=B.T(2040,12,31,0,0,0,0)
p=E.mEj(b0.v(0,"due"),q,r,p,a5.grr(),a9.f)
r=new D.e(a4.a.c.a.c.b.b).j(e,d,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a0)
q=b0.v(0,"estimate")
o=C.q.H(a9.r,5,480)
q=b1.$3$error(r,new B.a7(C.F,h,h,new B.u(220,h,E.mEp(480,5,new A.ian(a5,a9),new D.e(a4.a.c.a.c.b.b).j(e,d,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a0),5,o),h),h),q)
o=a4.a.c.a.c.b.b
r=new D.e(o).j(a1,a2,"\u512a\u5148\u5ea6",a3)
o=new D.e(o).j(a1,a2,"\u512a\u5148\u5ea6",a3)
n=B.a([],y.K)
for(m=y.q,l=0;l<3;++l){k=K.jn[l]
j=new D.e(a4.a.c.a.c.b.b)
n.push(new E.LV(k,new B.O([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=b1.$2(r,E.mEv(new A.iao(a5,a9),n,o,a9.w,y.j))
o=new D.e(a4.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
n=B.a([],t)
for(m=a9.x.a,l=0;l<3;++l){i=H.i_[l]
j=new D.e(a4.a.c.a.c.b.b)
n.push(new E.br0(new B.O([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iap(a5,i),h))}o=b1.$2(o,new B.a7(C.F,h,h,Aa.i2(n,L.au,8,8),h))
n=a4.a.c.a.c.b.b
m=a9.z
n=B.a([new A.cqb(B.d(new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),a9.y,new A.iaq(a5,a9),h),new A.cr1(B.d(new D.e(n).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m,new A.iar(a5,a9),h)],t)
if(m){m=a4.a.c.a.c.b.b
n.push(new A.bNB(new D.e(m),new D.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a9.Q,!1,new A.ias(a5),h))}C.d.D(v,B.a([new B.a7(C.F,h,h,w,h),u,s,new G.a6(new A.iat(a4,b0,a9,a5),h),p,q,r,o,E.br2(n,h,h)],t))}return F.q4(!1,A.akt(B.i(v,C.k,h,C.b,C.j,24,C.c),x,720,!0,a7),new A.iau(a4),y.X)},
$S:z+13}
A.idq.prototype={
$3$error(d,e,f){var x=null,w=f!=null,v=B.a([new B.a2(!0,new E.D5(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!0,w,x),x),e],y.p)
if(w)v.push(new E.GO(x,f,x,x,x))
return B.i(v,C.k,x,C.b,C.j,0,C.c)},
$2(d,e){return this.$3$error(d,e,null)},
$S:324}
A.iau.prototype={
$2(d,e){if(!d)this.a.cj()},
$S:83}
A.iaj.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B4.lX[d]
x.X()
return null},
$S:2}
A.iak.prototype={
$1(d){return this.b.pq(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iam.prototype={
$1(d){return this.b.pm(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iat.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=this,k=null,j=e.b
if(j>=560){x=B.U(d,C.A)
x=x==null?k:x.gT()
w=(x==null?C.w:x).a7(1)<1.5}else w=!1
if(w)j=(j-16)/2
v=new A.icV()
x=l.b
u=x.v(0,"project")
t=l.a
s=new D.e(t.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
r=l.c
q=y.s
p=B.a([],q)
for(o=0;o<3;++o)p.push(H.bn[o].a)
n=l.d
m=y.N
p=v.$2(u,E.mju(t.a.c.a.c.gl3(),k,s,new A.i9w(n,r),p,r.d,m))
x=x.v(0,"assignee")
s=t.a.c.a.c.b.b
u=new D.e(s).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
s=new D.e(s).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
q=B.a([],q)
for(o=0;o<5;++o)q.push(H.bX[o].a)
return F.bg(L.L,B.a([new B.u(j,k,p,k),new B.u(j,k,v.$2(x,E.mju(t.a.c.a.c.gl2(),s,u,new A.i9x(n,r),q,r.e,m)),k)],y.p),L.au,C.x,L.L,24,16,k)},
$S:z+6}
A.icV.prototype={
$2(d,e){var x=null
return d==null?e:B.i(B.a([e,new E.GO(x,d,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
$S:901}
A.i9w.prototype={
$1(d){var x=this.a
x.b=this.b.p7(d)
x.X()
return null},
$S:1}
A.i9x.prototype={
$1(d){var x=this.a
x.b=this.b.p0(d)
x.X()
return null},
$S:1}
A.ian.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.p5(C.i.a4(d))
x.X()}},
$S:97}
A.iao.prototype={
$1(d){var x=this.a
x.b=this.b.p6(d)
x.X()
return null},
$S:z+18}
A.iap.prototype={
$1(d){return this.a.o2(this.b)},
$S:3}
A.iaq.prototype={
$1(d){var x=this.a
x.b=this.b.nR(d)
x.X()
return null},
$S:26}
A.iar.prototype={
$1(d){var x=this.a
x.b=this.b.ob(d)
x.X()
return null},
$S:3}
A.ias.prototype={
$1(d){var x=this.a
x.b=x.b.p8(d)
x.X()
return null},
$S:2}
A.hOK.prototype={
$0(){return this.bgM()},
bgM(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new N.eN(C.q.cs(o,60),C.q.a5(o,60),0)
o=new A.hOP(q,p)
u=v.b
t=y.G
x=B.a4(u,C.af,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.ae(E.mbF(o,u,B.a([new B.aH(new A.hOn(q,p),null)],y.p),null,s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.ae(E.aQP(null,new A.hOo(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.r.$1(r.a*60+r.b)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.hOP.prototype={
$1(d){return new A9.fg(new A.hOC(this.a,this.b),null)},
$S:7}
A.hOC.prototype={
$2(d,e){var x=this.a
return E.mEB(this.b.d,new A.hOy(x,e),x.a)},
$S:z+26}
A.hOy.prototype={
$1(d){if(d!=null)this.b.$1(new A.hOu(this.a,d))},
$S:z+28}
A.hOu.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.hOn.prototype={
$1(d){var x=null
return E.zw(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.hO4(this.a,d))},
$S:z+35}
A.hO4.prototype={
$0(){var x=this.a.a
B.aD(this.b,!1).aU(x)
return null},
$S:0}
A.hOo.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.aUR(B.a([E.PG(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.hOf(d)),E.zw(!1,B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.hO3(this.a,d))],y.p),u,!1,x,v)},
$S:z+2}
A.hOf.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.hO3.prototype={
$0(){var x=this.a.a
B.aD(this.b,!1).aU(x)
return null},
$S:0}
A.jF1.prototype={
$1(d){return new D.e(this.a.a.c.b.b).b4(C.i.a4(d))},
$S:4}
A.kEJ.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iN()},
$S:95}
A.kEI.prototype={
$1(d){return A.mtT(new A.kEx(this.a))},
$S:93}
A.kEx.prototype={
$1(d){var x=this.a
return new B.bx(new A.kEk(x),null,x.a.c,null)},
$S:136}
A.kEk.prototype={
$2(d,e){return new G.a6(new A.kDU(this.a),null)},
$S:z+11}
A.kDU.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.wK(new A.kDq(w,x),new A.kDr(),new A.kDs(w),new A.kDt(w,x),462,new A.kDu(w),v,null,y.N)},
$S:z+12}
A.kDu.prototype={
$1(d){if(d==null)this.a.a.c.fv(null)},
$S:63}
A.kDt.prototype={
$1(d){var x=this.a
return x.gfL().tz(A.nGa(x),this.b)},
$S:7}
A.kDr.prototype={
$1(d){return E.mjw(d,null,y.H)},
$S:z+9}
A.kDq.prototype={
$2(d,e){var x=this.a
return x.gfL().tm(new G.a6(new A.kCT(e,x),null),this.b)},
$S:92}
A.kCT.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bQ_(this.b,x,new G.ax(x,y.O))}return x},
$S:10}
A.kDs.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.aUK(C.aE,v,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===K.ex&&t.gjD().length!==0
x=B.b2(B_.ux,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.akt(A.nLO(AT.pM(E.br4(v,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,1040,!1,s)},
$S:z+14}
A.kyX.prototype={
$0(){return A.mXW(this.a)},
$S:0}
A.kAd.prototype={
$1(d){return d.lp()},
$S:z+1}
A.kBl.prototype={
$2(d,e){var x=null
return E.mEf(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kBq(e),!0)},
$S:285}
A.kBq.prototype={
$1(d){return this.a.$0()},
$S:3}
A.kCd.prototype={
$1(d){var x=this.a.a.c
new A.kAV(d).$1(x.c)
x.X()
return null},
$S:1}
A.kAV.prototype={
$1(d){return d.c=this.a},
$S:z+1}
A.kCe.prototype={
$0(){return this.a.a.c.pt()},
$S:0}
A.kCf.prototype={
$0(){var x=this.a.a.c
new A.kAU().$1(x.c)
x.X()
return null},
$S:0}
A.kAU.prototype={
$1(d){return d.a=K.fu},
$S:z+1}
A.kCg.prototype={
$0(){var x=this.a.a.c
new A.kAT(this.b).$1(x.c)
x.X()
return null},
$S:0}
A.kAT.prototype={
$1(d){return d.d=d.d.e3(B.ct([this.a],y.X))},
$S:z+1}
A.kCh.prototype={
$0(){var x=this.a.a.c
new A.kAS(this.b).$1(x.c)
x.X()
return null},
$S:0}
A.kAS.prototype={
$1(d){return d.e=d.e.e3(B.ct([this.a],y.X))},
$S:z+1}
A.kCi.prototype={
$0(){return this.a},
$S:z+16}
A.kCj.prototype={
$2(d,e){var x=this.a,w=x[e]
x=x.length-1
return new A.bbs(e===0,e===x,A.nF8(this.b,w,e<x),new G.ax("task-frame-row-"+w.a,y.O))},
$S:z+17}
A.kue.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mR(v.a):x.dE(v)},
$S:0}
A.kug.prototype={
$0(){var x=this.a,w=this.b
return A.bhB(x,w,new A.ku_(x,w,this.c))},
$S:0}
A.ku_.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c.y)},
$S:0}
A.kuh.prototype={
$0(){return A.mXM(this.a,this.b)},
$S:0}
A.kti.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+3}
A.ktj.prototype={
$1(d){return d.y},
$S:z+3}
A.ktk.prototype={
$0(){var x=this.a,w=this.b
return A.bhB(x,w,new A.ksY(x,w,this.c))},
$S:0}
A.ksY.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c)},
$S:0}
A.ktl.prototype={
$0(){return A.e_K(this.a,this.b)},
$S:0}
A.ktm.prototype={
$0(){return A.mXM(this.a,this.b)},
$S:0}
A.kuF.prototype={
$2(d,e){var x=this.a
return E.W4(E.rw(Ao.nA,null,e.e,!1,x,null),x)},
$S:z+19}
A.kA0.prototype={
$0(){var x=null,w=this.a,v=w.a.c.pf(this.b),u=w.gfL(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.mbN(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kzR(w,v))},
$S:0}
A.kzR.prototype={
$0(){var x=this.a.a.c,w=x.a
w.po(this.b)
x.z=w.giV()
x.X()
return null},
$S:0}
A.kzw.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=B.a([],y.p)
for(x=G.a0(H.bn,0,y.P),w=J.P(x.a),x=x.b,v=new G.a1(w,x),u=this.a;v.B();){t={}
s=v.c
s=s>=0?new B.w(x+s,w.gF()):B.M(B.X())
t.a=null
r=t.a=s.b
p.push(new E.a0R(new B.O(D.b_(r.b,u.a.c.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,new A.G4(new A.be6(r.a,q),q),q,new A.kzp(t,d),!1,s.a<2,q))}return E.br2(p,q,q)},
$S:z+20}
A.kzp.prototype={
$0(){var x=this.a.a
B.aD(this.b,!1).aU(x.a)
return null},
$S:0}
A.kzx.prototype={
$0(){return this.a.a.c.oY(this.b,this.c)},
$S:0}
A.kyG.prototype={
$0(){return A.kva(this.a)},
$S:8}
A.kx8.prototype={
$1(d){return new A9.fg(new A.kwN(this.a,this.b),null)},
$S:z+21}
A.kwN.prototype={
$2(d,e){return B.i(B.a([new G.a6(new A.kwp(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:128}
A.kwp.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a4(d,C.af,y.w).w.a.a>=600){x=B.U(d,C.A)
x=x==null?j:x.gT()
w=e.b/(x==null?C.w:x).a7(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.d)
for(q=y.n,p=0;p<3;++p){o=K.jg[p]
n=new D.e(x.a.c.b.b)
r.push(new E.AF(o,new B.O([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.eGF(r,u,new A.kw_(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.x)
for(m=y.D,p=0;p<3;++p){o=K.jk[p]
l=new D.e(x.a.c.b.b)
n.push(new E.AF(o,new B.O([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.eGF(n,u,new A.kw0(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bn[p].a)
l=x.a.c
k=y.N
m=E.mjt(j,j,l.gl3(),r,new A.kw1(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bX[p].a)
return F.bg(L.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.mjt(j,j,x.a.c.gl2(),l,new A.kw2(t,q),n,j,t.d,k),j)],y.p),L.au,C.x,L.L,16,24,j)},
$S:z+6}
A.kw_.prototype={
$1(d){return this.b.$1(new A.kvt(this.a,d))},
$S:z+22}
A.kvt.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kw0.prototype={
$1(d){return this.b.$1(new A.kvs(this.a,d))},
$S:z+23}
A.kvs.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kw1.prototype={
$1(d){return this.b.$1(new A.kvr(this.a,d))},
$S:19}
A.kvr.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kw2.prototype={
$1(d){return this.b.$1(new A.kvp(this.a,d))},
$S:19}
A.kvp.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.kx7.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.PG(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.kwO(w,d)),E.zw(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.kwP(this.a,w,d))],y.p)},
$S:222}
A.kwO.prototype={
$0(){A.mXW(this.a)
this.b.$0()},
$S:0}
A.kwP.prototype={
$0(){var x=this.b.a.c
new A.kwq(this.a).$1(x.c)
x.X()
this.c.$0()},
$S:0}
A.kwq.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+1}
A.ljg.prototype={
$2(d,e){var x=null
return F.a5(new B.t(new B.E(0,1/0,e.d,1/0),B.R(this.a,x,x),x),C.n,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+24}
A.lqN.prototype={
$1(d){var x=null
return F.a5(this.a.$1(d),C.n,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+39}
A.lqM.prototype={
$1(d){return this.a.aU(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lqP.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.lqk(d,u.e))
if(r==null)r=C.aE
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a5(u.c.$1(d),C.n,t,C.u,t,t,t,t,t,t,!1,C.y)
w=B.a([],y.p)
v=J.cM(r)
if(v.gag(r)>1)C.d.D(w,v.rg(r,v.gag(r)-1))
w.push(E.PG(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.lql(d)))
if(v.gfa(r))w.push(v.gb8(r))
return E.aUR(w,x,!1,t,s)},
$S:z+2}
A.lqk.prototype={
$1(d){B.aD(this.a,!1).aU(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lql.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.kPi.prototype={
$1(d){var x=this.a.a.c
x.w=A6.eS[d]
x.X()
return null},
$S:2}
A.kPj.prototype={
$0(){return new G.a6(new A.kPc(this.a,this.b,this.c),null)},
$S:z+8}
A.kPc.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(F.C(B.a([F.Q(i,1),new B.u(280,n,A.mYj(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.mYj(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.dk(m)
x=(m==null?$.dh():m).b
m=h.c
m.toString
m=E.dk(m)
if(m==null)m=$.dh()
i=h.a.c
w=i.jc(i.Q)
i=h.a.c
v=i.b.e
u=AX.vT(i)
i=h.c
i.toString
i=B.U(i,C.A)
i=i==null?n:i.gT()
t=(i==null?C.w:i).a7(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gnq()
q=E.mEn(n,s,n,u.b,n,new D.e(i).pO(w,v),160*C.i.H(t,1,1.6),u.a,r)
p=B.i(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),n,n,n,n,n,n,n,n,n,x.at.u(m.a.x),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).b4(v),n,n,n,n,n,n,n,n,n,x.r,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).ps(w,v),n,n,n,n,n,n,n,n,n,x.y,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.R(q,n,n),p],k))
else m.push(F.C(B.a([q,F.Q(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.nHn(h,h.a.c.Q))
i=A.kL6(h)
m.push(E.zw(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),W.e3,!1,n,i))
m=B.i(m,C.k,n,C.b,C.j,12,C.c)
h=A.nGJ(h,l)
m=l?F.C(B.a([F.Q(m,2),F.Q(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.i(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.nDb(h)
if(m==null){m=B.a([new A0.id(A.mWs(h),150,8,n),A.mW8(h)],k)
if(o!=null)m.push(o)
m.push(A.mVQ(h,220))}else{i=B.aM(A.mWs(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A0.id(i,150,8,n),new A0.id(B.a([A.mW8(h),A.mVQ(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.i(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.i(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.kK2.prototype={
$0(){return this.a.a.c.k9(-1)},
$S:0}
A.kK3.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.dk(p)
x=(p==null?$.dh():p).b.z
p=this.b
w=B.b9(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.U(d,C.A)
u=u==null?r:u.gT()
t=AZ.jU(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).pw(q.Q,!0)
return B.d(t<=e.b?p:C.z.k7(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:99}
A.kK4.prototype={
$0(){return this.a.a.c.k9(1)},
$S:0}
A.kJs.prototype={
$1(d){var x=this.a.a.c
x.cx.a1(0,this.b,d)
x.X()
return null},
$S:118}
A.kJr.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:88}
A.kLh.prototype={
$0(){return A.kKu(this.a)},
$S:8}
A.kKP.prototype={
$1(d){return new A.aNA(this.a.a.c,this.b)},
$S:z+27}
A.kKO.prototype={
$1(d){var x=null
return B.a([E.zw(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),W.e3,!1,x,new A.kKE(this.a,d))],y.p)},
$S:223}
A.kKE.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.oW(x.gcn())
if(x===!0)this.b.$1(!0)},
$S:0}
A.kLq.prototype={
$0(){return A.kOy(this.a)},
$S:8}
A.kOZ.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.aUR(B.a([E.PG(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.kOF(d)),E.zw(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.kOG(d))],y.p),x,!0,x,v)},
$S:z+2}
A.kOF.prototype={
$0(){B.aD(this.a,!1).aU(!1)
return null},
$S:0}
A.kOG.prototype={
$0(){B.aD(this.a,!1).aU(!0)
return null},
$S:0}
A.kJh.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t),r=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),q=u.$1(t),p=x.d,o=p.c
o.toString
o=E.dk(o)
return B.J(w,!0,w,E.u6(w,new A.kJa(t,p,v,x.e,u,x.f,x.r),!1,d,w,r,B.d(q,w,w,w,w,w,w,w,w,w,(o==null?$.dh():o).b.y,w,w,w,w,w)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:216}
A.kJa.prototype={
$0(){return this.bgU()},
bgU(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.lqc(new A.kJ1(p,u,r),new A.kIS(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.kIS.prototype={
$1(d){var x=this,w=x.f
return new A.aOP(x.b,x.c,x.d,x.e,new A.kIL(x.a,w),null,w.l("aOP<0>"))},
$S(){return this.f.l("aOP<0>(c)")}}
A.kIL.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.kJ1.prototype={
$1(d){var x=null
return B.a([E.zw(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.kIM(this.a,d))],y.p)},
$S(){return this.c.l("Y<b>(~([0?]))")}}
A.kIM.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.kNS.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.d6("maya"),t=B.d(v.a.c.d6("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.u6(new A.aMO(u,x),x,!1,d,B.d(new D.e(v.a.c.b.b).j(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+0}
A.kNT.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=this.b,p=B.b2(AY.qE,x,x,q,x,x,x,x,x,x,x,x,x,x)
q=B.d(new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,B.dp(x,x,q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x),x,x,x,x,x)
return B.J(x,!0,x,E.u6(new A.G4(p,x),A.nGS(t),!1,d,x,q,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:216}
A.kNU.prototype={
$1(d){var x=this.a
new A.kM6(x,d).$0()
x.X()
return null},
$S:z+29}
A.kM6.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kNV.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).x9(d)},
$S:4}
A.kNW.prototype={
$1(d){var x=this.a
new A.kM5(x,d).$0()
x.X()
return null},
$S:9}
A.kM5.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.kNX.prototype={
$1(d){return d.c},
$S:z+30}
A.kNY.prototype={
$1(d){var x=this.a
new A.kM4(x,d).$0()
x.X()
return null},
$S:z+31}
A.kM4.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kO_.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:276}
A.kO0.prototype={
$1(d){var x=this.a
new A.kM2(x,d).$0()
x.X()
return null},
$S:3}
A.kM2.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kO1.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).b4(C.i.a4(d*60))},
$S:z+32}
A.kO2.prototype={
$1(d){var x=this.a
new A.kM1(x,d).$0()
x.X()
return null},
$S:9}
A.kM1.prototype={
$0(){return this.a.e=C.i.a4(this.b*60)},
$S:0}
A.kOq.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,new E.aUV(B.a([w?"Cmd":"Ctrl",d],y.s),x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:169}
A.kO3.prototype={
$1(d){var x=null
return E.u6(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"))},
$S:z+0}
A.kO4.prototype={
$1(d){var x=null
return E.u6(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"))},
$S:z+0}
A.kO5.prototype={
$1(d){var x=null
return E.u6(I.f6n,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,8,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+0}
A.kO6.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.C(B.a([F.Q(B.i(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.Q(B.i(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a4(u,C.af,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.i(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:44}
A.j6u.prototype={
$1(d){var x=this.a
x.n(new A.j6n(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.j6n.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.ige.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gcn(),p=q.f?q.jB(r):C.dI,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.rk(q.a,q.b),m=B.T(2020,1,1,0,0,0,0),l=B.T(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.mEk($.dz(),p.v(0,"start"),m,u,o,l,q.gq1(),n),E.br2(B.a([new A.bNB(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,!1,new A.ifS(t),u)],k),u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(new E.GO(u,x,u,u,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.a)
for(m=y.W,w=0;w<3;++w){v=H.bn[w]
n.push(new E.AF(v.a,new B.O(D.b_(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.eGF(n,o,new A.ifT(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.LX(!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,s,u,5,2,!1,new A.ifU(t),u,u,u,u,u))
return B.i(k,C.k,u,C.b,C.f,16,C.c)},
$S:85}
A.ifS.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.ift(x,d).$0()
w.X()
return null},
$S:2}
A.ift.prototype={
$0(){return this.a.gcn().c=this.b},
$S:0}
A.ifT.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.ifs(x,d).$0()
w.X()
return null},
$S:1}
A.ifs.prototype={
$0(){return this.a.gcn().d=this.b},
$S:0}
A.ifU.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.ifr(x,d).$0()
w.X()
return null},
$S:1}
A.ifr.prototype={
$0(){return this.a.gcn().e=this.b},
$S:0}
A.l3N.prototype={
$0(){return new G.a6(new A.l2M(this.a),null)},
$S:z+8}
A.l2M.prototype={
$2(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=B.U(a5,C.A)
a4=a4==null?a3:a4.gT()
x=(a4==null?C.w:a4).a7(1)
w=a6.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===H.ao?"\u060c ":" \xb7 "
a4=this.a
t=a4.a.c.go1()
s=new D.e(a4.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=A.e1y(a4,1)
q=y.Y
p=B.a([],q)
if(t.length===0)p.push(new A.l25(a4))
for(o=t.length,n=0;n<t.length;t.length===o||(0,B.H)(t),++n)p.push(new A.l26(a4,t[n]))
p.push(new A.l27(a4,t))
m=new A.TQ(s,r,p,AM.jD)
l=a4.a.c.goq()
s=new D.e(a4.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
r=A.e1y(a4,v?3:2)
p=B.a([],q)
if(l.length===0)p.push(new A.l28(a4))
for(o=G.a0(l,0,y._),k=J.P(o.a),o=o.b,j=new G.a1(k,o);j.B();){i={}
h=j.c
h=h>=0?new B.w(o+h,k.gF()):B.M(B.X())
i.a=i.b=null
i.b=h.a
i.a=h.b
p.push(new A.l2a(i,a4))}p.push(new A.l2b(a4))
g=new A.TQ(s,r,p,A2.oy)
f=a4.a.c.gn6()
s=new D.e(a4.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
r=A.e1y(a4,v?4:5)
p=B.a([],q)
if(f.length===0)p.push(new A.l2c(a4))
for(o=f.length,n=0;n<f.length;f.length===o||(0,B.H)(f),++n)p.push(new A.l2d(f[n],a4))
e=new A.TQ(s,r,p,A2.oz)
s=new D.e(a4.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=A.e1y(a4,v?2:3)
q=B.a([],q)
for(n=0;n<5;++n)q.push(new A.l2e(H.bX[n],a4))
d=new A.TQ(s,r,q,A2.nY)
s=a4.a.c.jG(H.ja)
a0=O.lz(new A.l2f(a4,v,u),a4.a.c.a.e.$0(),s,y.k)
s=new A.l3b()
a1=new G.cp(A.nJ8(a4),a4.w)
a2=new G.cp(A.nJr(a4),a4.y)
r=a4.a.c.b.b
q=$.dz()
p=new D.e(r).gcw()[B.b8(q)-1]
o=r===H.ao?"\u060c ":" \xb7 "
q=new D.e(r).hP(q)
r=a4.c
r.toString
r=E.dk(r)
if(r==null)r=$.dh()
k=a4.c
k.toString
k=E.dk(k)
if(k==null)k=$.dh()
k=B.d((p+o+q).toUpperCase(),a3,a3,a3,a3,a3,a3,a3,a3,a3,r.b.at.u(k.a.x),a3,a3,a3,a3,a3)
r=new D.e(a4.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a4.c
q.toString
q=E.dk(q)
p=y.p
q=B.a([B.i(B.a([k,B.J(a3,a3,a3,B.d(r,a3,a3,a3,a3,a3,a3,a3,a3,a3,(q==null?$.dh():q).b.c,a3,a3,a3,a3,a3),!1,a3,a3,a3,a3,a3,!1,a3,!1,a3,a3,!0,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.o,a3)],p),C.v,a3,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([X.lA(a3,B.a([new X.fo(a3,a3,B.a([a1,C.an,a2],p))],y.T),A1.nF,T.dz,T.fC),A.nIt(a4,m,d,t.length!==0),F.C(B.a([F.Q(s.$1(B.a([g,e],p)),1),F.Q(a0,1)],p),C.v,a3,C.b,C.j,24,a3,a3)],p))
else C.d.D(q,B.a([a1,a2,B.jO(m,a4.x,a3,a3),g,d,a0,e],p))
return s.$1(q)},
$S:10}
A.l25.prototype={
$1(d){var x=null
return E.u6(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:56}
A.l26.prototype={
$1(d){return A.nIP(this.a,this.b,d)},
$S:56}
A.l27.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).oo(new B.aV(t,new A.l0Q(),B.aO(t).l("aV<1>")).gag(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.u6(I.f6u,new A.l0R(w),!1,d,v,u,x)},
$S:z+0}
A.l0Q.prototype={
$1(d){return d.y},
$S:z+3}
A.l0R.prototype={
$0(){return this.a.bJ(H.dg)},
$S:0}
A.l28.prototype={
$1(d){var x=null
return E.u6(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:56}
A.l2a.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.b_(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.u6(new A.G4(new A.be6(w,t),new G.ax("today-blocks-lead-"+r,y.O)),t,!1,d,B.d(new D.e(v).o0(q)+A.mrA(s)+s.a.c.ci(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:56}
A.l2b.prototype={
$1(d){var x=null,w=this.a
return E.u6(I.f6C,new A.l0P(w),!1,d,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+0}
A.l0P.prototype={
$0(){return this.a.bJ(H.fz)},
$S:0}
A.l2c.prototype={
$1(d){var x=null
return E.u6(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:56}
A.l2d.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.b_(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.u6(new A.G4(Ag.Br,new G.ax("today-later-lead-"+w.a,y.O)),new A.l0N(v,w),!1,d,B.d(new D.e(u).gcw()[B.b8(w.f)-1]+A.mrA(v)+v.a.c.ci(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+0}
A.l0N.prototype={
$0(){return this.a.dE(this.b)},
$S:0}
A.l2e.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.b_(u,q)
q=B.d(D.b_(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jA(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.b_(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.u6(new A.aMO(x,new G.ax("today-team-lead-"+t,y.O)),v,!1,d,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+0}
A.l2f.prototype={
$2(d,e){var x,w,v,u,t,s,r=this.a,q=new D.e(r.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p=A.e1y(r,this.b?5:4),o=B.a([],y.Y)
if(J.fd(r.a.c.z.a[0]))o.push(new A.l0L(r))
for(x=G.a0(r.a.c.z.a[0],0,y.m),w=J.P(x.a),x=x.b,v=new G.a1(w,x),u=this.c;v.B();){t={}
s=v.c
s=s>=0?new B.w(x+s,w.gF()):B.M(B.X())
t.a=t.b=null
t.b=s.a
t.a=s.b
o.push(new A.l0M(t,r,u,e))}return new A.TQ(q,p,o,B8.rf)},
$S:z+33}
A.l0L.prototype={
$1(d){var x=null
return E.u6(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:56}
A.l0M.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=Y.cM
break
case 1:x=AI.lc
break
case 2:x=Ah.ys
break
case 3:x=Ab.jS
break
default:x=t}x=B.b2(x,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=u.b
v=w.a.c
p=B.d(new D.e(v.b.b).lv(q,v.d6(p[3])),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=w.a.c.b.b
s=s.a.a
v=D.b_(s[4],w)
s=s[0]
q=u.d.b
q.toString
q=new D.e(w).pp(s,q)
return E.u6(new A.G4(x,new G.ax("today-feed-lead-"+r,y.O)),t,!1,d,B.d(v+u.c+B.kp(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t)},
$S:z+0}
A.l3b.prototype={
$1(d){return B.i(d,C.k,null,C.b,C.j,24,C.c)},
$S:71}
A.kWu.prototype={
$3$level(d,e,f){var x=f?T.fC:T.mR
return X.lA(null,B.a([new X.fo(null,null,B.a([d,C.an,e],y.p))],y.T),A1.nF,T.dz,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:196}
A.kYj.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+3}
A.kYH.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.aQP(null,new A.kZg(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.or(u)
t.z=s.giV()
t.X()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.kZg.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=B.d(o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),m=q.b,l=B.a([E.PG(B.d(new D.e(m.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,new A.kYS(d))],y.p),k=new D.e(m.a.c.b.b).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"),j=q.c,i=C.i.H(j,1,1.6)
j=j>1.4?3:5
x=B.a([],y.c)
for(w=q.d,v=w.length,u=y.s,t=0;t<w.length;w.length===v||(0,B.H)(w),++t){s=w[t]
r=m.a.c
x.push(new S.bY(D.b_(s.b,r.b.b),p,p,p,p,B.a([r.ci(s.d)],u),p,!0,s.a))}return E.aUR(l,B.J(p,p,p,E.mEg(!0,x,k,52*i*j,new A.kYT(d),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p),!1,p,n)},
$S:z+2}
A.kYS.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.kYT.prototype={
$1(d){var x=B.fC(d.x)
B.aD(this.a,!1).aU(x)
return null},
$S:z+34}
A.kXR.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ad:d.e3(s.a)
x=new D.e(t).oH(s)
u=new D.e(u.a.c.b.b).ph(x)
t=w.e
t=w.d?t.w:t.x
return new B.hV(B.J(v,v,v,AC.cO(C.F,B.d(x,K.jE,v,v,v,v,v,v,v,v,w.c.f.wO(t,A4.a5,44,1.1),v,C.T,v,v,v),As.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.kYk.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.kYl.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.zw(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Aj.F3,!1,A8.hQ,s.goV())
s=u.b.length===0
x=s?t:u.c
w=E.jz(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.F_,!1,A8.i8,x,t)
if(u.d)v=A7.up(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.zw(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.EZ,!1,t,s)}s=e.d<1/0?C.a9:C.S
return B.i(B.a([new F.au(1,s,u.e,t),v],y.p),C.k,t,C.cO,C.f,12,C.c)},
$S:16}
A.l_R.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.U(d,C.A)
o=o==null?p:o.gT()
x=(o==null?C.w:o).a7(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dI(v.gj9().length)
t=new D.e(o.a.c.b.b).b4(this.b)
v=o.a.c.b.b
s=new A.c5P(AN.lb,new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.l_E(o),Ad.zT)
r=new A.c5P(Ab.jS,new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.l_F(o),Ad.zV)
q=new A.dcr(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.i(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new Az.e4(F.C(B.a([F.Q(s,1),F.Q(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(F.Q(q,1))
else o.push(new B.u(p,148*C.i.H(x,1,1.5),q,p))
return B.i(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.l_E.prototype={
$0(){return this.a.bJ(H.dg)},
$S:0}
A.l_F.prototype={
$0(){return this.a.bJ(H.fz)},
$S:0}
A.kWN.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.jcL.prototype={
$1(d){return d.a===this.a.c},
$S:111}
A.i2G.prototype={
$2(d,e){return d>e?d:e},
$S:37}
A.i2_.prototype={
$2(d,e){var x,w=null,v=this.b,u=A_.dY(v.f,-1,C.K,1),t=this.a,s=t.c
if(s<=0)t=B6.or
else{x=e.d
x=C.i.H(x*s,14,x)
t=t.d?w:A_.dY(v.ax,-1,C.K,1.5)
t=new B.u(14,x,new B.ac(new B.aj(this.c,w,t,w,w,w,w,C.V),C.R,w,w),w)}return new B.ac(new B.aj(v.e,w,u,w,w,w,w,C.V),C.R,new B.a7(Ap.bj,w,w,t,w),w)},
$S:237}
A.lfn.prototype={
$1(d){return new E.a0V(d,null)},
$S:z+36}
A.lf6.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.aUR(B.a([E.PG(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.leH(d)),E.jz(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.leI(d),x),E.zw(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.leJ(d))],y.p),u,!1,x,v)},
$S:z+2}
A.leH.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.leI.prototype={
$0(){B.aD(this.a,!1).aU(!1)
return null},
$S:0}
A.leJ.prototype={
$0(){B.aD(this.a,!1).aU(!0)
return null},
$S:0}
A.lg0.prototype={
$0(){return this.a.bJ(this.b)},
$S:0}
A.ldP.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="maya",i="Fieldwork Studio",h=this.a,g=h.a.c
if(!g.f){g=g.b.b
x=B.d(new D.e(g).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
return A.akt(E.mjA(E.zw(!1,B.d(new D.e(g).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,new A.ldo(h)),R.c9y,k,x),k,1040,!0,k)}g=B.a([],y.f)
for(x=G.a0(B.a([new B.w(h.w,M.aH),new B.w(h.x,M.bs),new B.w(h.y,M.bs),new B.w(h.z,M.aH)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a1(w,x);v.B();){u=v.c
u=u>=0?new B.w(x+u,w.gF()):B.M(B.X())
t=u.a
s=u.b
u=h.a.c.b.b
g.push(new E.a0W(s.a,new D.e(u).gku()[t].a,new D.e(u).gku()[t].b,s.b))}x=h.a.c
w=x.CW
v=B.a([],y.J)
for(r=0;r<4;++r){u=H.bN[r].a
q=Ai.qT[u]
p=new D.e(h.a.c.b.b)
v.push(new E.ako(new B.bZ(q,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.O([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)))}u=h.a.c
q=u.r
p=u.as
o=new D.e(u.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
u=u.d6(j)
n=h.a.c.d6(j)
m=B.d(h.a.c.d6(j),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=h.a.c
u=B.J(k,!0,k,E.u6(new A.aMO(n,k),new A.ldq(h),!1,!1,B.d(new D.e(l.b.b).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k),!1,k,k,k,k,k,!0,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,o+", "+u,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,k)
switch(l.r.a){case 0:o=A.nJJ(h)
break
case 1:o=A.nGp(h)
break
case 2:o=A.nHf(h)
break
case 3:o=A.nH3(h)
break
default:o=k}return E.mEC(E.eGw(new G.a6(new A.ldr(h),k),o,v,I.f9_,E.nan(),new A.lds(h),q.a,p==null,u),x.gq3(),w,g)},
$S:11}
A.ldo.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fm(H.bm)
return null},
$S:0}
A.lds.prototype={
$1(d){return this.a.bJ(H.bN[d])},
$S:2}
A.ldr.prototype={
$2(d,e){var x,w=null,v="Add entry",u="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",t="\u8a18\u9332\u3092\u8ffd\u52a0",s="Eintrag hinzuf\xfcgen",r=this.a,q=r.a
if(e.b<120){q=q.c.b.b
x=new D.e(q).j(v,u,t,s)
q=new D.e(q).j(v,u,t,s)
x=E.W4(E.rw(W.e3,w,A.kL6(r),!0,q,w),x)
r=x}else{r=A.kL6(r)
r=E.zw(!1,B.d(new D.e(q.c.b.b).j(v,u,t,s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),W.e3,!1,w,r)}return r},
$S:906}
A.ldq.prototype={
$0(){return this.a.bJ(H.qZ)},
$S:0}
A.k8U.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfZ().b,u=new A.k8V(w),t=new A.k8W(v),s=t.$1(C.ae),r=t.$1(C.H),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.H
break}return E.mEb(q,new A.k8R(w,v),r,!1,x,new B.lu(v.b.b,x,x),x,new A.k8S(u),new A.k8T(u),K.io,s,"Stint")},
$S:z+37}
A.k8V.prototype={
$1(d){var x=this.a
return new A.ca7(x.gfZ(),x.e)},
$S:7}
A.k8W.prototype={
$1(d){var x=this.a,w=E.nbY(x.r,x.f,d)
if(x.c){x=w.b
return E.PK(w.b_,w.c1,w.W,w.J,w.dR,w.cC,w.CW,w.at,w.rx,w.y1,w.c_,w.fN,w.k3,w.p1,w.x1,w.a,w.A,null,w.f,w.y2,w.aG,Bf.hA,w.aZ,w.aa,w.ak,w.U,w.e,w.e0,w.as,w.k2,w.w,w.z,w.ah,w.ch,w.fy,w.dx,w.r,w.db,w.xr,w.x2,w.cr,w.dg,w.fx,w.RG,w.Q,w.cz,w.id,w.go,w.d5,w.cv,w.bq,w.ax,w.p4,w.k4,w.R8,w.bl,w.b7,w.bQ,w.bK,w.cd,w.az,w.p2,w.fr,w.x,w.d,w.al,w.f4,w.p3,w.eA,w.cy,w.be,w.c8,w.h6,w.cA,w.bE,w.ok,w.c0,w.aw,w.k1,w.b3,w.y,w.ay,w.dy,x,w.ry,w.ba,w.cJ,w.cx,w.bP,w.bj,w.to)}return w},
$S:z+38}
A.k8S.prototype={
$1(d){return B.a([A.mtT(this.a)],y.g)},
$S:145}
A.k8T.prototype={
$1(d){return A.mtT(this.a)},
$S:93}
A.k8R.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a4(d,t,y.w).w,q=s.d
if(q==null){q=B.U(d,C.A)
q=q==null?t:q.gT()
if(q==null)q=C.w}else q=new B.c9(q)
q=r.pa(!0,q)
r=this.a
x=B.ay(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a1(0,new B.cI(C.cZ,!u,!1,!1,u,C.aO),new A.k8P(r))}e.toString
return new O.hr(s,B.hq(Be.FA(new AH.hu(x,e,t),new A.k8Q(r)),q),t)},
$S:z+25}
A.k8Q.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.ig()},
$S:0}
A.k8P.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hC()},
$S:0}
A.lrs.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127};(function installTearOffs(){var x=a._instance_0u
x(A.bQe.prototype,"gik","cj",5)
var w
x(w=A.biZ.prototype,"giq","hC",4)
x(w,"giz","eK",5)
x(w,"glm","ig",4)})();(function inheritance(){var x=a.inheritMany
x(B.j,[A.cr1,A.cqb,A.bic,A.bNB,A.bbs,A.G4,A.be6,A.bVg,A.c5P,A.TQ,A.dcr,A.dcf,A.dVI,A.aMO])
x(B.dR,[A.eGZ,A.eEy,A.hOK,A.hOu,A.hO4,A.hOf,A.hO3,A.kyX,A.kCe,A.kCf,A.kCg,A.kCh,A.kCi,A.kue,A.kug,A.ku_,A.kuh,A.ktk,A.ksY,A.ktl,A.ktm,A.kA0,A.kzR,A.kzp,A.kzx,A.kyG,A.kvt,A.kvs,A.kvr,A.kvp,A.kwO,A.kwP,A.lql,A.kPj,A.kK2,A.kK4,A.kLh,A.kKE,A.kLq,A.kOF,A.kOG,A.kJa,A.kIM,A.kM6,A.kM5,A.kM4,A.kM2,A.kM1,A.j6n,A.ift,A.ifs,A.ifr,A.l3N,A.l0R,A.l0P,A.l0N,A.kYH,A.kYS,A.l_E,A.l_F,A.kWN,A.leH,A.leI,A.leJ,A.lg0,A.ldo,A.ldq,A.k8Q,A.k8P])
x(B.db,[A.eGY,A.eEx,A.i91,A.i93,A.idq,A.iaj,A.iak,A.iam,A.i9w,A.i9x,A.ian,A.iao,A.iap,A.iaq,A.iar,A.ias,A.hOP,A.hOy,A.hOn,A.hOo,A.jF1,A.kEJ,A.kEI,A.kEx,A.kDu,A.kDt,A.kDr,A.kDs,A.kAd,A.kBq,A.kCd,A.kAV,A.kAU,A.kAT,A.kAS,A.kti,A.ktj,A.kzw,A.kx8,A.kw_,A.kw0,A.kw1,A.kw2,A.kx7,A.kwq,A.lqN,A.lqM,A.lqP,A.lqk,A.kPi,A.kJs,A.kJr,A.kKP,A.kKO,A.kOZ,A.kJh,A.kIS,A.kIL,A.kJ1,A.kNS,A.kNT,A.kNU,A.kNV,A.kNW,A.kNX,A.kNY,A.kO_,A.kO0,A.kO2,A.kOq,A.kO3,A.kO4,A.kO5,A.j6u,A.ifS,A.ifT,A.ifU,A.l25,A.l26,A.l27,A.l0Q,A.l28,A.l2a,A.l2b,A.l2c,A.l2d,A.l2e,A.l0L,A.l0M,A.l3b,A.kWu,A.kYj,A.kZg,A.kYT,A.kXR,A.jcL,A.lfn,A.lf6,A.lds,A.k8V,A.k8W,A.k8S,A.k8T,A.lrs])
x(B.k,[A.bQ_,A.aOP,A.aNA,A.bHC,A.ca7])
x(B.m,[A.bQe,A.bYR,A.bQG,A.biZ,A.dVB])
x(B.dX,[A.i8x,A.i8y,A.idw,A.idb,A.iau,A.iat,A.icV,A.hOC,A.kEk,A.kDU,A.kDq,A.kCT,A.kBl,A.kCj,A.kuF,A.kwN,A.kwp,A.ljg,A.kPc,A.kK3,A.kO1,A.kO6,A.ige,A.l2M,A.l2f,A.kYk,A.kYl,A.l_R,A.i2G,A.i2_,A.ldP,A.ldr,A.k8U,A.k8R])})()
B.cy(b.typeUniverse,JSON.parse('{"bic":{"j":[],"b":[]},"cr1":{"j":[],"b":[]},"cqb":{"j":[],"b":[]},"bQ_":{"k":[],"b":[]},"bbs":{"j":[],"b":[]},"aOP":{"k":[],"b":[]},"aNA":{"k":[],"b":[]},"bQG":{"m":["aNA"]},"TQ":{"j":[],"b":[]},"biZ":{"m":["ca7"]},"bHC":{"k":[],"b":[]},"ca7":{"k":[],"b":[]},"bQe":{"m":["bQ_"]},"bNB":{"j":[],"b":[]},"bYR":{"m":["aOP<1>"]},"G4":{"j":[],"b":[]},"be6":{"j":[],"b":[]},"bVg":{"j":[],"b":[]},"c5P":{"j":[],"b":[]},"dcr":{"j":[],"b":[]},"dcf":{"j":[],"b":[]},"dVI":{"j":[],"b":[]},"aMO":{"j":[],"b":[]},"dVB":{"m":["bHC"]}}'))
var y=(function rtii(){var x=B.L
return{Q:x("eR"),u:x("aUP"),q:x("LV<ep>"),W:x("AF<l>"),D:x("AF<en>"),n:x("AF<eo>"),k:x("aX"),I:x("e3"),Z:x("o<f>"),J:x("o<ako>"),o:x("o<a0S>"),K:x("o<LV<ep>>"),a:x("o<AF<l>>"),x:x("o<AF<en>>"),d:x("o<AF<eo>>"),V:x("o<PJ>"),f:x("o<a0W>"),R:x("o<fx>"),e:x("o<cR>"),E:x("o<dr>"),c:x("o<bY>"),C:x("o<ey>"),U:x("o<+(dP<m<k>>,jw)>"),g:x("o<d5<@>>"),s:x("o<l>"),T:x("o<fo>"),p:x("o<b>"),L:x("o<b7?>"),Y:x("o<b(z)>"),r:x("ak<fh>"),z:x("ak<m<k>>"),F:x("ak<bQG>"),t:x("ak<biZ>"),w:x("eU"),j:x("ep"),G:x("eN"),b:x("+(dP<m<k>>,jw)"),P:x("+id,name(l,+(l,l,l,l))"),m:x("+at,kind,minutes,person,subject(aX,p8,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),cl:x("fZ"),aa:x("ek"),N:x("l"),B:x("en"),A:x("eo"),v:x("lP<l>"),O:x("ax<l>"),l:x("b"),h:x("b(z)"),y:x("z"),i:x("r"),S:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.b4U=new A3.pa(C.Ad,C.p)
I.c9s=new E.aku(null,56,null)
I.f6h=new A.bVg(!0,10,AJ.l3)
I.f6n=new A.G4(Au.wv,null)
I.f6u=new A.G4(Ae.uB,AO.q7)
I.f6C=new A.G4(Af.qF,null)
I.f9_=new A.dVI(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"ojY","nh9",()=>{var w,v,u,t,s=B.a([],B.L("o<oF>"))
for(w=$.mzq(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.x0(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["pDnxExN8IPHNgRvBnrITPTYFftk="]=a.current})($__dart_deferred_initializers__);