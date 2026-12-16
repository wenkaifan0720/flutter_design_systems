((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Z,Ae,Af,Ag,Ah,A4,G,U,Ai,Aj,V,Ak,Al,Am,An,Ao,Ap,Aq,Ar,W,A={
nPT(d,e,f,g,h,i,j){return new A.bqg(g,j,i,f,d,e,h,null)},
cCs:function cCs(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
f_F:function f_F(d,e){this.a=d
this.b=e},
f_E:function f_E(d){this.a=d},
cBC:function cBC(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
eYe:function eYe(d,e){this.a=d
this.b=e},
eYd:function eYd(d){this.a=d},
bqg:function bqg(d,e,f,g,h,i,j,k){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.a=k},
nN8(d){var x,w,v,u,t,s=null,r=Q.we(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aW(q)
w=new D.e(d.a.c.b.b).mF(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aW(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=L.dS
break A}t=L.eR
break A}r=A.n82(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aW(o)
u=new D.e(d.a.c.b.b).mF(o)
return B.a([r,A.n82(s,s,new D.e(d.a.c.b.b).pX(n),w,s,x,u)],y.V)},
ovv(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpy(),t)
x=A.n82(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nMO(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wc(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).gl9()
s=Q.wd(s)
return B.h(B.a([E.a3d(x,B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.b0f(new E.bzo(t.c,t.a,t.b,p,0,60,r,s,x),!1,x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nMu(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.dq(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dn():m).b.y,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.dq(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dn():m).b.y,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wa(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bzw(n,m,new A.keR(d),new D.e(x.b.b).gl9(),Q.wb(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.a3d(w,B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),E.b0f(p,!1,w,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
oyR(d){var x=null
return AU.vG(B.J(x,x,x,B.tS(C.m,x,d.f,C.dZ,B.uK(),new A.lkM(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lkO(d),y.H)},
oys(d){return new A.le_(d)},
nOJ(d){var x
d.e.fJ(M.ds)
x=d.a.c
new A.lft().$1(x.c)
x.W()},
oyN(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.c,j=l.gjo(),i=J.hg(d.a.c.z.a[3])&&k.gne()
l=d.a.c
x=l.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b0c(B.a([E.Y1(E.t8(B.b6(AR.qb,m,m,m,m,m,m,m,m,m,m,m,m,m),m,l.gdU(),!1,x,m),x),d.giB()],v),m,m,w)
t=new A.lgO()
w=d.a.c.b.b
x=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(m,m,m,E.nu9(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),m,new A.lhV(d)),!1,m,m,m,m,m,!1,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,x,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)
w=A.oyb(d)
l=k.gj_()
s=d.a
if(l===0)l=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{l=s.c.b.b
l=new D.e(l).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(l).dI(k.gj_())+")"}w=E.k2(B.d(l,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),V.G0,!1,m,w,m)
l=d.a.c
s=l.e
r=B.b6(s?U.es:Al.tw,m,m,m,m,m,m,m,m,m,m,m,m,m)
l=l.b.b
l=B.a([x,A7.tq(w,m,m,8,E.k2(B.d(s?new D.e(l).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(l).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),r,!1,m,new A.lhW(d),m),8)],v)
if(k.gj_()>0){x=B.a([],v)
w=k.a
if(w!==K.fl)x.push(t.$2(new D.e(d.a.c.b.b).tk(w),new A.lhX(d)))
for(w=k.d,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.c4(s),new A.lhY(d,s)))}for(w=k.e,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.cW(s),new A.lhZ(d,s)))}l.push(Aa.i3(x,M.av,8,8))}if(d.a.c.e)l.push(A.oxl(d))
x=d.a
if(i){w=B.b6(Am.ze,m,m,m,m,m,m,m,m,m,m,m,m,m)
s=x.c
r=s.b.b
q=B.d(new D.e(r).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
p=B.d(new D.e(r).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
o=A.oys(d)
n=E.bzm(E.k2(B.d(new D.e(r).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),m,!1,m,o,m),w,p,q)
w=s}else{w=B.b6(V.FU,m,m,m,m,m,m,m,m,m,m,m,m,m)
s=x.c
r=s.b.b
q=B.d(new D.e(r).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
n=E.bzm(m,w,B.d(new D.e(r).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),q)
w=s}x.toString
if(w.y!==K.ep){l=B.aL(l,y.l)
l.push(d.jR(new A.li0(n)))
return E.n80(A.aoc(B.h(l,C.k,m,C.b,C.j,16,C.c),m,1040,!0,u),w.gdU())}l=B.aL(l,y.l)
x=j.length
if(x===0)l.push(n)
else l.push(E.a3d(m,B.d(new D.e(d.a.c.b.b).oi(x),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)))
return E.n80(A.aoc(B1.t7(0,m,C.m,m,C.u,m,M.h5,m,m,m,!1,m,C.x,!1,B.a([new B9.ob(B.h(l,C.k,m,C.b,C.j,16,C.c),m),Ba.Je(new A.li1(j,d),j.length,m),Bb.a08],v)),m,1040,!1,u),w.gdU())},
oxl(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nOd(d,W.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.f_J(B.d(new D.e(m.b.b).om(W.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),R.awh),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bc(M.K,B.a([m,E.Rz(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.gol())],w),M.ax,C.y,M.K,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.my(o)
q.D(0,r.d)
r=new W.lE(q,u).gaf(0)===0?p:s.c
v.push(new E.CU(R.a1e,r,s.a,s.d,s.f,p,!1,p))}return B.h(B.a([x,E.n7W(v,!1,m)],w),C.k,p,C.b,C.j,8,C.c)},
oxz(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cs([p],o),m=d.a.c
if(m.e)x=W.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.Hm(new E.XY(x,C.n,q,q),q):new A.aSV(o.cW(e.e),q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c4(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
v=B.d(m+u+new D.e(v).hH(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=f&&d.a.c.e
t=E.uT(new B.a6(!0,o,q),new A.l8q(d,e),x,m,v,w,q)
o=d.a.c
if(o.e)t=new B.cU(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=o.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=E.nud(t,B.a([new Ac.ej(m,q,new A.l8r(d,n,e),!1,q),new Ac.ej(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.l8s(d,n),!0,q)],y.C))
if(d.a.c.e)return s
r=F.C(B.a([F.R(s,1),new B.n(AQ.mh,A.oxJ(d,n,p),q)],y.p),C.h,q,C.b,C.j,0,q,q)
if(!f)return r
p=d.c
p.toString
p=E.dq(p)
return new B.ad(new B.ah(q,q,new B.c6(C.p,C.p,new B.at((p==null?$.dn():p).a.f,1,C.O,-1),C.p),q,q,q,q,C.V),C.cM,r,q)},
nOd(d,e){var x,w,v,u,t=null,s=e.gf6(e)&&J.n8(d.a.c.z.a[3],new A.l7j(e)).cJ(0,new A.l7k()),r=d.a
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
return B.a([new E.a3b(x,new A.l7l(d,e,s),u,!1),new E.a3b(B.d(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.l7m(d,e),B.b6(B3.v3,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.a3b(B.d(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.l7n(d,e),B.b6(AP.nj,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.o)},
oxJ(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===H.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.nu3(new A.l8Q(t+s+f),A.nOd(d,e),u)},
bpC(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpC=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cH(),$async$bpC)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpC,w)},
nOx(d,e){return A.bpC(d,e,new A.lfe(d,e))},
eiK(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$eiK=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.m9W(null,new A.leF(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$eiK)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpC(d,e,new A.leG(d,e,u)),$async$eiK)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$eiK,w)},
l9z(d){return A.oxV(d)},
oxV(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$l9z=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.m9W(new A.lc5(u,d),new A.lc6(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$l9z)
case 2:return B.ap(null,w)}})
return B.aq($async$l9z,w)},
oyb(d){return new A.ldG(d)},
oEN(d){return new G.a5(new A.m2O(d),null)},
m9W(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.ab,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.maM(x,i))
if(v==null)v=C.aC
return E.n_w(new A.maN(e),g,v,u,w,i)}return E.aXa(u,new A.maO(d,h,e,f,i),g,i)},
lqc(d,e,f){var x,w,v,u,t=null,s=E.a3d(t,B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=G.a_(f,0,y.h),w=J.O(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
q.push(u.b.$1(u.a<f.length-1))}return B.h(B.a([s,E.bzk(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
oA0(d){var x,w,v,u,t,s,r=null,q="Zeiterfassung",p=d.a.c,o=p.w
p=new D.e(p.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q)
x=y.p
w=B.a([],x)
for(v=0;v<2;++v){u=A6.eL[v]
t=new D.e(d.a.c.b.b)
w.push(new B.N([t.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),t.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][u.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}s=E.n84(new A.lwI(d),o.a,p,w)
p=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=E.b0c(B.a([d.giB()],x),r,r,p)
return A.aoc(d.jR(new A.lwJ(s,d,o)),r,1136,!0,p)},
nPb(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qf(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Y1(E.t8(B.b6(AV.r9,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lqB(d),!1,x,v),x)
w=F.R(B.J(v,v,v,new B.a6(!0,new G.a5(new A.lqC(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.C(B.a([x,w,E.Y1(E.t8(B.b6(AW.r8,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lqD(d),!1,u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
ozo(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
a5.toString
a5=E.dq(a5)
if(a5==null)a5=$.dn()
x=a6.c
x.toString
x=E.dq(x)
w=(x==null?$.dn():x).a
x=a6.a.c
v=x.Q
u=x.ml(v)
if(u.length===0)return E.bzm(a4,Ar.tx,a4,B.d(new D.e(a6.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))
x=a6.a.c.pt(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nj(v),q=r.length,a5=a5.b.ch,p=w.w,o=y.R,n=w.x,m=0;m<r.length;r.length===q||(0,B.H)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).ni(l)
j=a6.a.c
i=j.b.b
h=i===H.ao?"\u060c ":" \xb7 "
j=new D.e(i).aW(j.hq(v)[B.b5(l)-1])
j=B.a([new B.bP(h+j,a4,a4,C.a2,a4,a4,a4,a4,a4,a4,new B.aD(!0,n,a4,a4,a4,a4,a4,C.aF,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaO(u),g=new B.mb(h,new A.lpS(l));g.B();){f=h.gF().a
e=f[4]
d=a6.a.c.b.b
a0=D.aW(f[3],d)
d=new D.e(d).fN(f[5])
a1=new D.e(a6.a.c.b.b).fN(f[1])
a2=a6.a.c
a3=a2.b.b===H.ao?"\u060c ":" \xb7 "
i.push(new E.a3a(new B.N(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.N(d+"\u2013"+a1+a3+a2.c4(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.Hm(new A.bm0(e,a4),a4),new B.N(new D.e(a6.a.c.b.b).aW(f[1]-f[5]),a4,a5.u(p),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,!1,a4))}s.push(new E.a37(new B.N(a4,new B.bP(k,j,a4,C.a2,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),B.h(i,C.k,a4,C.b,C.j,0,C.c),!1,l,a4))}return E.ntQ(s,x,B5.dF,!0,new A.lpU(a6,v),y.k)},
oA8(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kz(7,f)
for(x=0;x<7;++x)e[x]=B.U(B.an(a0),B.av(a0),B.aF(a0)+x,0,0,0,0)
w=d.a.c.hq(a0)
v=y.s
u=B.a([],v)
for(f=G.a_(e,0,f),t=J.O(f.a),f=f.b,s=new G.a0(t,f);s.B();){r=s.c
r=r>=0?new B.v(f+r,t.gF()):B.M(B.Z())
q=d.a.c.b.b
u.push(new D.e(q).gcr()[B.b5(r.b)-1]+" "+new D.e(q).aW(w[r.a]))}f=d.c
f.toString
f=B.S(f,C.z)
f=f==null?k:f.gR()
f=(f==null?C.w:f).Z(12)
t=d.a.c.b.b
s=new D.e(t).j(j,i,h,g)
t=C.d.aC(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===H.ao?H.cd[B.b5(o)-1]:new D.e(u).gcr()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=G.a_(w,0,y.S),n=J.O(q.a),q=q.b,m=new G.a0(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gF()):B.M(B.Z())
r.push(new N.cF(l.a,l.b/60))}u=B.a([new N.dd(u,r)],y.E)
r=new D.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a6(!0,E.ntS(v,180*C.i.G(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
lr6(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lr6=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.F)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.m9W(new A.lru(u,d),new A.lrv(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lr6)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n_E(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$lr6,w)},
lrQ(d){return new A.ls3(d)},
ozx(d){return new A.lsc(d)},
lvM(d){var x=0,w=B.ar(y.H),v
var $async$lvM=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.aXa(null,new A.lwi(d),v,y.y),$async$lvM)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fd(H.bj)}return B.ap(null,w)}})
return B.aq($async$lvM,w)},
loS(d,e,f,g,h,i,j){return new A.lpE(e,f,i,d,h,g,j)},
ozN(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.dq(i)
if(i==null)i=$.dn()
x=y.Y
w=A.lqc(d,new D.e(d.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.lvi(d),new A.lvk(d,i.a.fy)],x))
i=d.a.c.b.b
v=new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.loS(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gD2(),new A.lvl(j),K.iw,j.a,y.Q)
t=new D.e(i).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.lqc(d,v,B.a([u,A.loS(d,t,new A.lvm(d),new A.lvn(j),Bc.xn,s,y.i),A.loS(d,new D.e(i).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lvo(),new A.lvp(j),H.i7,j.b,y.aa),A.loS(d,new D.e(i).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.lvq(d),new A.lvr(j),Bd.GQ,j.c,y.y)],x))
i=d.a.c.b.b
s=E.a3d(n,B.d(new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=y.p
q=B.h(B.a([s,B.Q(E.nu0(new A.lvs(d),n,60,5,new A.lvt(j),new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),1,t/60),n,n)],u),C.k,n,C.b,C.j,0,C.c)
t=new A.lvC(P.et())
p=A.lqc(d,new D.e(d.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.ltq(d,t),new A.ltr(d,t)],x))
o=A.lqc(d,new D.e(d.a.c.b.b).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.lts(d)],x))
x=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.aoc(new G.a5(new A.ltt(w,q,o,r,p,d),n),n,1136,!0,E.b0c(B.a([d.giB()],u),n,n,x))},
ngO(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
ekA(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).dI(0)+new D.e(d.a.c.b.b).dI(e):new D.e(x.c.b.b).dI(e)},
oCE(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b0c(B.a([E.Y1(E.t8(B.b6(AL.ow,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.gip(),!1,w,x),w),new G.co(d.giB(),d.z)],y.p),x,x,v)
return A.aoc(d.jR(new A.lMX(d)),x,1136,!0,v)},
oBe(d,e,f,g){var x,w=null,v=new A.lE2(),u=B.d(e.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
u=E.a3d(B.d(e.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),u)
x=B.d(f.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return B.h(B.a([v.$2(u,E.a3d(B.d(f.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x)),v.$3$level(B.iy(e.xl(),d.x,w,w),f.xl(),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
oC_(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jk("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj6()
v=B.aM(w).l("aU<1>")
u=B.aL(new B.aU(w,new A.lG3(k),v),v.l("b7.E"))
w=d.c
w.toString
w=E.dq(w)
t=(w==null?$.dn():w).a
w=d.c
w.toString
w=E.dq(w)
s=(w==null?$.dn():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?m:w.gR()
q=(w==null?C.w:w).Z(1)
w=new A.lFv(d,k,s,x,t)
v=C.i.G(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.w:t.x
n=y.p
o=F.C(B.a([new A.c4p(x,10*v,AF.ny),new F.au(1,C.R,B.d(p.toUpperCase(),AH.m7,m,m,m,m,m,m,m,m,s.at.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=d.a
if(x){v=v.c.b.b
v=D.aW(j.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
p=x?t.w:t.x
p=B.a([o,B.d(v,K.jg,m,m,m,m,m,m,m,m,s.r.u(p),m,m,m,m,m)],n)
if(x)p.push(B.d(d.a.c.c4(j.d)+A.ngO(d)+new D.e(d.a.c.b.b).on(k.a),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))
else{if(r!=null){v=r.a
v=v[1]===H.lc&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
p.push(B.d(new D.e(v.b.b).l3(r,v.cW(r.a[3])),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}v=B.h(p,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.e.$0())
else{l=p.c.jw(C.eI)
l=O.lm(new A.lG4(w),d.a.c.a.e.$0(),l,y.k)}return new G.a5(new A.lG5(d,u,new A.lGu(x,d,q,u),x,E.b0f(B.h(B.a([v,l],n),C.k,m,C.cU,C.j,8,C.c),!0,AE.lb,m,m,m)),K.iL)},
oCl(d){var x=$.dl(),w=B.U(B.an(x),B.av(x),B.aF(x)+(1-B.b5(x)),0,0,0,0)
return new G.a5(new A.lIO(d,d.a.c.jb(w),d.a.c.hq(w)),null)},
oBs(d,e,f){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.z.a[4]
p=p==null?r:p.b
x=e.a
w=q.c4(e.d)
v=D.aW(e.b,d.a.c.b.b)
q=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.dq(t)
t=B.dj(r,r,(t==null?$.dn():t).a.x,r,C.ki,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r)}else t=r
t=B.d(v,r,r,r,r,r,r,r,r,r,t,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=p===x?B.J(r,r,r,I.fnj,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cU(B.J(r,r,u,E.uT(new B.a6(!0,new A.Hm(new E.XY(u,C.n,r,r),new G.aw("today-plan-lead-"+x,q)),r),new A.lEp(d,e),!1,f,s,t,p),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new G.aw("plan-"+x,q))},
oIF(d){var x,w=C.A.lu(C.A.c7(d),B.f_("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.mi(new B.nW(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.mi(new B.nW(C.d.gb5(w)).gai(0))},
mXL(d){var x=0,w=B.ar(y.l),v
var $async$mXL=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.nZV(),$async$mXL)
case 3:v=new A.bQy(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mXL,w)},
njf(d){return Av.zF(new A.mbr(d),C.ac,null,C.ac,y.H)},
bZK:function bZK(d,e,f){this.c=d
this.d=e
this.a=f},
c_0:function c_0(){var _=this
_.e=_.d=$
_.c=_.a=null},
iDG:function iDG(d){this.a=d},
iDH:function iDH(d){this.a=d},
iEf:function iEf(d){this.a=d},
iEg:function iEg(d){this.a=d},
iJi:function iJi(d){this.a=d},
iIW:function iIW(d,e){this.a=d
this.b=e},
iJa:function iJa(){},
iGf:function iGf(d){this.a=d},
iG4:function iG4(d){this.a=d},
iG5:function iG5(d,e){this.a=d
this.b=e},
iG6:function iG6(d,e){this.a=d
this.b=e},
iGe:function iGe(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iID:function iID(){},
iEQ:function iEQ(d,e){this.a=d
this.b=e},
iER:function iER(d,e){this.a=d
this.b=e},
iG7:function iG7(d,e){this.a=d
this.b=e},
iG8:function iG8(d,e){this.a=d
this.b=e},
iG9:function iG9(d,e){this.a=d
this.b=e},
iGb:function iGb(d,e){this.a=d
this.b=e},
iGc:function iGc(d,e){this.a=d
this.b=e},
iGd:function iGd(d){this.a=d},
bXe:function bXe(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
ihx:function ihx(d,e){this.a=d
this.b=e},
ihC:function ihC(d,e){this.a=d
this.b=e},
ihp:function ihp(d,e){this.a=d
this.b=e},
ihl:function ihl(d,e){this.a=d
this.b=e},
ihh:function ihh(d,e){this.a=d
this.b=e},
iha:function iha(d,e){this.a=d
this.b=e},
igS:function igS(d,e){this.a=d
this.b=e},
ihb:function ihb(d,e,f){this.a=d
this.b=e
this.c=f},
ih2:function ih2(d){this.a=d},
igR:function igR(d,e){this.a=d
this.b=e},
keR:function keR(d){this.a=d},
lkO:function lkO(d){this.a=d},
lkM:function lkM(d){this.a=d},
lkz:function lkz(d){this.a=d},
lkk:function lkk(d){this.a=d},
ljQ:function ljQ(d){this.a=d},
ljp:function ljp(d){this.a=d},
ljo:function ljo(d,e){this.a=d
this.b=e},
ljm:function ljm(){},
ljl:function ljl(d,e){this.a=d
this.b=e},
liF:function liF(d,e){this.a=d
this.b=e},
ljn:function ljn(d){this.a=d},
le_:function le_(d){this.a=d},
lft:function lft(){},
lgO:function lgO(){},
lgT:function lgT(d){this.a=d},
lhV:function lhV(d){this.a=d},
lgp:function lgp(d){this.a=d},
lhW:function lhW(d){this.a=d},
lhX:function lhX(d){this.a=d},
lgo:function lgo(){},
lhY:function lhY(d,e){this.a=d
this.b=e},
lgm:function lgm(d){this.a=d},
lhZ:function lhZ(d,e){this.a=d
this.b=e},
lgl:function lgl(d){this.a=d},
li0:function li0(d){this.a=d},
li1:function li1(d,e){this.a=d
this.b=e},
l8q:function l8q(d,e){this.a=d
this.b=e},
l8r:function l8r(d,e,f){this.a=d
this.b=e
this.c=f},
l82:function l82(d,e,f){this.a=d
this.b=e
this.c=f},
l8s:function l8s(d,e){this.a=d
this.b=e},
l7j:function l7j(d){this.a=d},
l7k:function l7k(){},
l7l:function l7l(d,e,f){this.a=d
this.b=e
this.c=f},
l6Z:function l6Z(d,e,f){this.a=d
this.b=e
this.c=f},
l7m:function l7m(d,e){this.a=d
this.b=e},
l7n:function l7n(d,e){this.a=d
this.b=e},
l8Q:function l8Q(d){this.a=d},
lfe:function lfe(d,e){this.a=d
this.b=e},
lf2:function lf2(d,e){this.a=d
this.b=e},
leF:function leF(d){this.a=d},
leu:function leu(d,e){this.a=d
this.b=e},
leG:function leG(d,e,f){this.a=d
this.b=e
this.c=f},
ldG:function ldG(d){this.a=d},
lc6:function lc6(d,e){this.a=d
this.b=e},
lbI:function lbI(d,e){this.a=d
this.b=e},
lbe:function lbe(d,e,f){this.a=d
this.b=e
this.c=f},
laB:function laB(d,e){this.a=d
this.b=e},
l9S:function l9S(d,e){this.a=d
this.b=e},
laC:function laC(d,e){this.a=d
this.b=e},
l9R:function l9R(d,e){this.a=d
this.b=e},
laD:function laD(d,e){this.a=d
this.b=e},
l9Q:function l9Q(d,e){this.a=d
this.b=e},
laE:function laE(d,e){this.a=d
this.b=e},
l9O:function l9O(d,e){this.a=d
this.b=e},
lc5:function lc5(d,e){this.a=d
this.b=e},
lbJ:function lbJ(d,e){this.a=d
this.b=e},
lbK:function lbK(d,e,f){this.a=d
this.b=e
this.c=f},
lbf:function lbf(d){this.a=d},
m2O:function m2O(d){this.a=d},
bjc:function bjc(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
maN:function maN(d){this.a=d},
maM:function maM(d,e){this.a=d
this.b=e},
maO:function maO(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
maf:function maf(d,e){this.a=d
this.b=e},
mag:function mag(d){this.a=d},
lwI:function lwI(d){this.a=d},
lwJ:function lwJ(d,e,f){this.a=d
this.b=e
this.c=f},
lwq:function lwq(d,e,f){this.a=d
this.b=e
this.c=f},
lqB:function lqB(d){this.a=d},
lqC:function lqC(d,e){this.a=d
this.b=e},
lqD:function lqD(d){this.a=d},
lpU:function lpU(d,e){this.a=d
this.b=e},
lpS:function lpS(d){this.a=d},
ls3:function ls3(d){this.a=d},
lrv:function lrv(d,e){this.a=d
this.b=e},
lru:function lru(d,e){this.a=d
this.b=e},
lrh:function lrh(d,e){this.a=d
this.b=e},
lsc:function lsc(d){this.a=d},
lwi:function lwi(d){this.a=d},
lvX:function lvX(d){this.a=d},
lvY:function lvY(d){this.a=d},
lpE:function lpE(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lpn:function lpn(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lp8:function lp8(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
loY:function loY(d,e){this.a=d
this.b=e},
lp7:function lp7(d,e,f){this.a=d
this.b=e
this.c=f},
loZ:function loZ(d,e){this.a=d
this.b=e},
lvi:function lvi(d){this.a=d},
lvk:function lvk(d,e){this.a=d
this.b=e},
lvl:function lvl(d){this.a=d},
lt1:function lt1(d,e){this.a=d
this.b=e},
lvm:function lvm(d){this.a=d},
lvn:function lvn(d){this.a=d},
lt_:function lt_(d,e){this.a=d
this.b=e},
lvo:function lvo(){},
lvp:function lvp(d){this.a=d},
lsZ:function lsZ(d,e){this.a=d
this.b=e},
lvq:function lvq(d){this.a=d},
lvr:function lvr(d){this.a=d},
lsY:function lsY(d,e){this.a=d
this.b=e},
lvs:function lvs(d){this.a=d},
lvt:function lvt(d){this.a=d},
lsX:function lsX(d,e){this.a=d
this.b=e},
lvC:function lvC(d){this.a=d},
ltq:function ltq(d,e){this.a=d
this.b=e},
ltr:function ltr(d,e){this.a=d
this.b=e},
lts:function lts(d){this.a=d},
ltt:function ltt(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aV1:function aV1(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c8f:function c8f(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jFn:function jFn(d){this.a=d},
jFe:function jFe(d,e){this.a=d
this.b=e},
aTJ:function aTJ(d,e){this.c=d
this.a=e},
c_u:function c_u(){this.d=$
this.c=this.a=null},
iMi:function iMi(d){this.a=d},
iLV:function iLV(d){this.a=d},
iLq:function iLq(d,e){this.a=d
this.b=e},
iLW:function iLW(d){this.a=d},
iLp:function iLp(d,e){this.a=d
this.b=e},
iLX:function iLX(d){this.a=d},
iLo:function iLo(d,e){this.a=d
this.b=e},
lMX:function lMX(d){this.a=d},
lLU:function lLU(d){this.a=d},
lLb:function lLb(d){this.a=d},
lLc:function lLc(d,e){this.a=d
this.b=e},
lLd:function lLd(d,e){this.a=d
this.b=e},
lJW:function lJW(){},
lJX:function lJX(d){this.a=d},
lLe:function lLe(d){this.a=d},
lLg:function lLg(d,e){this.a=d
this.b=e},
lLh:function lLh(d){this.a=d},
lJV:function lJV(d){this.a=d},
lLi:function lLi(d){this.a=d},
lLj:function lLj(d,e){this.a=d
this.b=e},
lJT:function lJT(d,e){this.a=d
this.b=e},
lLk:function lLk(d,e){this.a=d
this.b=e},
lLl:function lLl(d,e,f){this.a=d
this.b=e
this.c=f},
lJR:function lJR(d){this.a=d},
lJS:function lJS(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lMj:function lMj(){},
lE2:function lE2(){},
lG3:function lG3(d){this.a=d},
lGu:function lGu(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lH5:function lH5(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lGE:function lGE(d){this.a=d},
lGF:function lGF(d){this.a=d},
lFv:function lFv(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lG4:function lG4(d){this.a=d},
lG5:function lG5(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lIO:function lIO(d,e,f){this.a=d
this.b=e
this.c=f},
lIE:function lIE(d){this.a=d},
lIF:function lIF(d){this.a=d},
lEp:function lEp(d,e){this.a=d
this.b=e},
Hm:function Hm(d,e){this.c=d
this.a=e},
bm0:function bm0(d,e){this.c=d
this.a=e},
jMb:function jMb(d){this.a=d},
c4p:function c4p(d,e,f){this.c=d
this.d=e
this.a=f},
cgJ:function cgJ(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
VI:function VI(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
dra:function dra(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ixc:function ixc(){},
dqZ:function dqZ(d,e,f){this.c=d
this.d=e
this.a=f},
iwt:function iwt(d,e,f){this.a=d
this.b=e
this.c=f},
br8:function br8(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lZL:function lZL(){},
lZs:function lZs(d){this.a=d},
lZ0:function lZ0(d){this.a=d},
lZ1:function lZ1(d){this.a=d},
lZ3:function lZ3(d){this.a=d},
m_q:function m_q(d,e){this.a=d
this.b=e},
lY3:function lY3(d){this.a=d},
lXC:function lXC(d){this.a=d},
lXF:function lXF(d){this.a=d},
lXE:function lXE(d){this.a=d},
lXD:function lXD(d){this.a=d},
edg:function edg(d){this.a=d},
aSV:function aSV(d,e){this.d=d
this.a=e},
bQy:function bQy(d,e){this.c=d
this.a=e},
ed9:function ed9(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kMW:function kMW(d){this.a=d},
kMX:function kMX(d){this.a=d},
kMY:function kMY(d){this.a=d},
kMU:function kMU(d){this.a=d},
kMV:function kMV(d){this.a=d},
kMT:function kMT(d,e){this.a=d
this.b=e},
kMS:function kMS(d){this.a=d},
kMR:function kMR(d){this.a=d},
mbr:function mbr(d){this.a=d},
clj:function clj(d,e){this.c=d
this.a=e},
aoc(d,e,f,g,h){return new E.Ny(d,h,e,g,f,null)},
n82(d,e,f,g,h,i,j){return new E.RC(g,i,j,d,h,!0,e,null,null,f,null)}},I,E,R,As,A5,X,At,Au,Av,D,O,Aw,Ax,K,Ay,Az,P,A_,AA,S,H,AB,AC,Q,A6,A0,AD,A7,A1,AE,AF,AG,AH,A8,AI,AJ,N,AK,Y,T,AL,AM,AN,AO,A9,AP,AQ,Aa,AR,AS,L,F,M,AT,AU,AV,AW,AX,AY,AZ,B_,B0,B1,Ab,B2,B3,Ac,B4,B5,B6,B7,A2,Ad,A3,B8,B9,Ba,Bb,Bc,Bd,Be,Bf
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
A=a.updateHolder(c[38],A)
I=c[1098]
E=c[64]
R=c[691]
As=c[1025]
A5=c[184]
X=c[419]
At=c[738]
Au=c[598]
Av=c[354]
D=c[245]
O=c[240]
Aw=c[185]
Ax=c[306]
K=c[989]
Ay=c[326]
Az=c[382]
P=c[192]
A_=c[279]
AA=c[221]
S=c[331]
H=c[986]
AB=c[352]
AC=c[456]
Q=c[220]
A6=c[992]
A0=c[284]
AD=c[991]
A7=c[178]
A1=c[210]
AE=c[1021]
AF=c[1018]
AG=c[355]
AH=c[1019]
A8=c[1020]
AI=c[749]
AJ=c[997]
N=c[347]
AK=c[171]
Y=c[330]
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
B1=c[320]
Ab=c[1030]
B2=c[1022]
B3=c[1035]
Ac=c[273]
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
A.cCs.prototype={
h(d){var x,w=this,v=null,u=E.dq(d)
u=E.z9(B.a([null,(u==null?$.dn():u).x2],y.L))
x=w.w
return N.bA(v,!1,new A.f_E(w),x,v,!0,v,!1,v,v,!1,v,!0,C.r,!1,u,v,v,new A.f_F(w,w.x),v,L.hE,x,v,v,v,v,v,v)}}
A.cBC.prototype={
h(d){var x=this,w=null,v=E.dq(d)
v=E.z9(B.a([null,(v==null?$.dn():v).x2],y.L))
return N.bA(w,!1,new A.eYd(x),x.w,w,!0,w,!1,w,w,!1,w,!0,C.r,!1,v,w,w,new A.eYe(x,x.x),w,L.ad,!1,w,w,w,w,w,w)}}
A.bqg.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.dq(d)
if(h==null)h=$.dn()
x=h.a
w=j.c
v=new Ax.w(B.a([j.x,h.x2],y.L),w)
u=w.k(0,C.G)
t=w.k(0,C.T)
s=v.gO()
if(s==null)s=x.w.C(0)
r=N.j7(E.mW(d,v.gic()).a,!1,L.aa)
q=N.ml(E.mW(d,v.gic()).a,!1,L.aa)
p=E.HF(v,1/0,1/0,56)
w=E.uI(v,w,s,t?B.dE(x.w.C(0.05),s):s)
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
m.push(Az.aW)
m.push(j.w)
return A5.ls(i,F.C(m,C.h,i,C.b,C.j,0,i,i),w,p,q,i,r,i,i,i,i,o,i,i,i)}}
A.bZK.prototype={
p(){return new A.c_0()}}
A.c_0.prototype={
gec(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cC(new B.dD(w,C.cK,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cC(new B.dD(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.gec(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
ci7(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return E.bzm(v,An.x9,v,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.dq(u)
if(x==null)x=$.dn()
u=w.a
return new O.qI(u.c.a.c,u.d,new A.iDG(x),new A.iDH(w),K.lt,v)},
ci8(){return new AS.t6(new A.iEf(this),new A.iEg(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cH(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iJi(this),null,this.a.c.a.c,null)}}
A.bXe.prototype={
h(d){var x,w,v=this,u=null,t=E.dq(d)
if(t==null)t=$.dn()
x=v.c.fN(v.e)
w=v.d
return B.J(u,!0,u,E.uT(u,new A.ihx(v,d),!1,!1,u,B.d(w,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(x,u,u,u,u,u,u,u,u,u,t.b.ch.u(t.a.w),u,u,u,u,u)),!1,u,u,u,u,u,!0,u,!1,u,u,u,u,u,u,u,u,u,u,u,u,u,w,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.o,x)}}
A.bjc.prototype={
h(d){var x,w,v,u,t,s,r,q,p=null,o=E.dq(d)
if(o==null)o=$.dn()
x=o.a
w=o.d
v=w.a.hG(Au.aq)
u=this.c
t=u?0:-48
s=this.d
r=s?0:-48
q=x.r.C(0.7)
w=w.b
if(w==null)w=1
t=B.dG(r,new B.ad(new F.bl(x.c,p,p,p,new Z.pE(B.fo(new B.aj(v,v)),new B.at(q,w,C.O,-1))),C.S,p,p),p,p,0,0,t,p)
w=u?4:0
return B.e7(new B.ac(C.N,p,C.a0,C.C,B.a([t,new B.n(new B.K(0,w,0,s?4:0),this.e,p)],y.p),p),C.m,p)}}
A.aV1.prototype={
p(){return new A.c8f(this.$ti.l("c8f<1>"))}}
A.c8f.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nu8(t,w.e,new A.jFn(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aTJ.prototype={
p(){return new A.c_u()}}
A.c_u.prototype={
gc_(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dl()
v=O.ui(x.i(0,B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc_()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bv(new A.iMi(this),null,this.gc_(),null)}}
A.Hm.prototype={
h(d){return B.b9(B.Q(B.bs(this.c,B7.La),null,null),24,null)}}
A.bm0.prototype={
h(d){var x=null,w=E.dq(d),v=(w==null?$.dn():w).a,u=C.q.a5(C.d.eh(H.bh,new A.jMb(this)),3)
A:{if(0===u){w=v.as
break A}if(1===u){w=v.ay
break A}w=v.CW
break A}return B.b9(new B.ad(new F.bl(w,x,x,x,new Z.pE(C.nD,new B.at(v.r,1,C.O,-1))),C.S,x,x),14,x)}}
A.c4p.prototype={
h(d){var x,w,v,u=null,t=E.dq(d),s=(t==null?$.dn():t).a
if(N.bS(d)!==L.aa)t=C.ac
else{t=E.dq(d)
t=N.j7((t==null?$.dn():t).Q.b,!1,L.aa)}x=this.d
w=this.c
v=w?s.as:s.e
return A5.ls(u,u,u,u,C.aJ,new B.ah(v,u,A0.e3(w?s.ax:s.r,-1,C.O,1),u,u,u,u,C.V),t,u,x,u,u,u,u,u,x)}}
A.cgJ.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.dq(d)
if(q==null)q=$.dn()
x=q.b
w=s.d
v=s.e
u=q.a.x
t=y.p
return E.b0f(B.h(B.a([F.C(B.a([B.b6(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new F.au(1,C.R,B.d(w.toUpperCase(),r,r,r,r,r,r,r,r,r,x.at.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.d.d5(A4.a5),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),!1,r,s.f,w+", "+v,r)}}
A.VI.prototype={
xm(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=G.a_(x,0,y.h),v=J.O(w.a),w=w.b,u=new G.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.Z())
r.push(t.b.$1(t.a<x.length-1))}return E.bzk(r,null,s)},
xl(){return this.xm(!0)},
h(d){var x=null,w=B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return B.h(B.a([E.a3d(B.d(this.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),w),this.xm(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.dra.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.dq(a9)
if(a8==null)a8=$.dn()
x=a8.a
w=$.dl()
v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.ixc())
s=t<=0?60:C.i.a2(N.Tq(1,!0,t/60,0,0,2).d*60)
r=this.c
q=a8.b
p=x.x
o=B.d(r.aW(s),a7,a7,a7,a7,a7,a7,a7,a7,a7,q.ch.u(p),a7,a7,a7,a7,a7)
n=y.p
m=B.a([],n)
for(u=G.a_(u,0,y.S),l=J.O(u.a),u=u.b,k=new G.a0(l,u),j=y.O,q=q.at,i=this.e,h=x.w,g=r.a===H.ao,f=w.a,e=w.b,w=w.c;k.B();){d=k.c
d=d>=0?new B.v(u+d,l.gF()):B.M(B.Z())
a0=d.a
a1=d.b
d=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
d=r.gcr()[B.b5(d)-1]
a2=r.aW(a1)
a3=""+a0
a4=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a5=(g?H.cd[B.b5(a5)-1]:r.gcr()[B.b5(a5)-1])[0]}else{a5=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a5=g?H.cd[B.b5(a5)-1]:r.gcr()[B.b5(a5)-1]}a6=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a3=B.h(B.a([new F.bn(1,C.a8,new A.dqZ(a1/s,a4,new G.aw("today-day-slot-"+a3,j)),a7),new B.N(a5,a7,q.yz(a6.a===f&&a6.b===e&&a6.c===w?h:p,0),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new G.aw("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new F.bn(1,C.a8,new B.dh(new B.fZ(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.b0f(B.h(B.a([o,F.R(F.C(m,C.k,A2.AG,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),!1,K.iM,a7,a7,a7)}}
A.dqZ.prototype={
h(d){var x=null,w=E.dq(d),v=(w==null?$.dn():w).a
return B.Q(new B.u(14,x,new G.a5(new A.iwt(this,v,this.d?AK.rK(v.cx,B.a([v.e],y.Z),3.1):v.as),x),x),x,x)}}
A.br8.prototype={
gfi(){var x=this.d
return x===$?this.d=Aw.zI(new A.lZL()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.S()},
cH(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cH=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghS())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.aXa(null,new A.lZs(r),p,y.y),$async$cH)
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
return B.aq($async$cH,w)},
bv(d){return this.bm8(d)},
bm8(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bv=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cH(),$async$bv)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fh(null)
x=6
return B.ae($.aE.gpl(),$async$bv)
case 6:case 5:if(u.c!=null)u.a.c.fd(d)
case 1:return B.ap(v,w)}})
return B.aq($async$bv,w)},
dt(d){return this.cGz(d)},
cGz(d){var x=0,w=B.ar(y.H),v=this,u,t
var $async$dt=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cH(),$async$dt)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fh(d)
return B.ap(null,w)}})
return B.aq($async$dt,w)},
hl(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===H.d7){v=v.as
v=(v==null?w:v.ghS())===!0&&x.a.c.jz()}else v=u
else v=u
else v=u
if(v){AA.wp()
v=x.gfi()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.n_E(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
eb(){var x=0,w=B.ar(y.H),v=this,u
var $async$eb=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(H.bj),$async$eb)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fd(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$eb,w)},
i5(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.CW!=null)return
x=q.c
x.toString
o=new D.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.c)
for(v=0;v<4;++v){u=H.bJ[v]
t=new D.e(q.a.c.b.b)
w.push(new S.bV([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],p,p,new A.m_q(q,u),p,C.ap,p,!0,p))}w.push(new S.bV(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,A.lrQ(q),p,C.ap,p,!0,p))
w.push(new S.bV(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,q.gip(),p,C.ap,p,!0,p))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.et()
w.push(new S.bV(t,p,p,q.gi9(),p,C.ap,A_.id(s,new B.cG(C.cT,!P.et(),!1,!1,r,C.aO),!0),!0,p))}E.o3l(w,x,o)},
giB(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.ab,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Y1(E.t8(B.b6(U.h3,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.et()
v=r+"  "+A_.id(w,new B.cG(C.f8,!P.et(),!1,!1,v,C.aO),!0)
v=E.Y1(E.t8(B.b6(AD.r6,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,v,t),v)
r=v}return r},
jR(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.n83(E.k2(B.d(N.T(v).ghP(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B2.v7,!1,t,s.gdU(),t),R.awf,x,w)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.ciD)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bv(new A.lY3(this),null,this.a.c,null)}}
A.edg.prototype={
h(d){var x,w=null,v=E.dq(d)
if(v==null)v=$.dn()
x=v.a
return B.J(w,w,w,F.C(B.a([B.b9(new B.ad(new F.bl(x.as,w,w,w,I.b9P),C.S,B.Q(B.b6(B0.r7,w,w,x.at,w,w,w,w,w,w,w,18,w,w),w,w),w),36,w),new F.au(1,C.R,B.d("STINT",w,w,w,w,w,w,w,w,w,v.b.d,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,12,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aSV.prototype={
h(d){return new B.a6(!0,E.n7V(A.oIF(this.d),null,36,null),null)}}
A.bQy.prototype={
p(){return new A.ed9(new B.al(null,y.t))}}
A.ed9.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oF()
w=O.uy(x,v.a.c,$.o97())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bv(new A.kMW(this),null,this.gfw().b,null)}}
A.clj.prototype={
p(){var x=null,w=y.z
return new A.br8(new F.cC(M.bv,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["a3a(A)","~(k0)","RA(c)","A(ha)","~()","bX<~>()","eH(c,D)","bqg(c,Y<V>,b?)","a5()","Y_<~>(b(c))","b8(c,cC,~()?)","a5(c,b?)","ka<l>(c,D)","k9<a8?>(c,b?)","Ny(c)","aoa(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j5))","b0k()","bjc(c,x)","~(en)","b0v(c,ck)","b0g(c)","fg(c)","~(el)","~(ek)","hu(c,D)","ho(c,b?)","b0t(c,~(~()))","aTJ(c)","~(ew?)","~(eS)","l(ef)","~(ef)","l(r,ff)","VI(c,iF<aX>)","~(bV)","CU(c)","a3e(b)","ao2(c,b?)","Y0(dB)","hu(c)"])
A.f_F.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.f_E.prototype={
$3(d,e,f){var x=null
return A.nPT(x,new E.bzG(e,x,x),x,e,x,x,this.a.d)},
$S:z+7}
A.eYe.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.eYd.prototype={
$3(d,e,f){var x=null,w=this.a
return A.nPT(x,new E.XY(w.w,e,x,x),x,e,x,x,w.d)},
$S:z+7}
A.iDG.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,w.b.at.u(w.a.x),C.a1,x,x,x,x)},
$S:59}
A.iDH.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?L.cf:L.eZ
x=v.cW(x)
v=t[0]
return E.of7(null,e.c,x,w,t[3],u,v)},
$S:z+15}
A.iEf.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iEg.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.R(E.NB(!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.t8(As.qc,x,f,!1,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+10}
A.iJi.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iIW(x,v),null,v,null)},
$S:11}
A.iIW.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Task details",f="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",e="Estimate (minutes)",d="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a0="Sch\xe4tzung (Minuten)",a1="Priority",a2="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a3="Priorit\xe4t",a4=this.a,a5=this.b,a6=a4.a.c.a.c.jG(a5.b.a),a7=a4.a.c.a.c,a8=a7.x===H.h7,a9=a5.b,b0=a5.c?a5.jl(new D.e(a7.b.b)):C.dE,b1=new A.iJa()
a7=B.d(new D.e(a4.a.c.a.c.b.b).j(g,f,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
a7=E.b0c(C.aC,N.T(b2).gdv(),a4.giv(),a7)
if(a8)x=a4.ci8()
else{x=a4.a.c.c
x.toString
w=P.et()
w=A_.id(x,new B.cG(C.cT,!P.et(),!1,!1,w,C.aO),!0)
x=a5.ghS()?a4.a.c.gi9():h
w=E.Y1(E.Av(!1,B.d(new D.e(a4.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),Aq.pk,!1,h,x),w)
x=w}w=a4.a.c.a.c
v=w.b.b
u=new D.e(v).j(g,f,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
t=y.p
v=B.a([E.n84(new A.iG4(a4),w.x.a,u,B.a([B.d(new D.e(v).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new D.e(v).pH(a6.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],t))],t)
if(a8)v.push(a4.ci7())
else{w=E.f_J(B.d(a9.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),R.a6p)
u=new D.e(a4.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.NB(!1,a4.gec(),!0,h,b0.v(0,"title"),h,h,h,h,h,h,u,h,1,h,!1,new A.iG5(a4,a5),h,h,h,h,h)
s=new D.e(a4.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
s=E.NB(!1,a4.giP(),!0,h,h,h,h,h,h,h,h,s,h,7,3,!1,new A.iG6(a4,a5),h,h,h,h,h)
r=new D.e(a4.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
q=B.U(2020,1,1,0,0,0,0)
p=B.U(2040,12,31,0,0,0,0)
p=E.ntZ(b0.v(0,"due"),q,r,p,a5.gqF(),a9.f)
r=new D.e(a4.a.c.a.c.b.b).j(e,d,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a0)
q=b0.v(0,"estimate")
o=C.q.G(a9.r,5,480)
q=b1.$3$error(r,new B.a7(C.F,h,h,new B.u(220,h,E.nu4(480,5,new A.iG7(a5,a9),new D.e(a4.a.c.a.c.b.b).j(e,d,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a0),5,o),h),h),q)
o=a4.a.c.a.c.b.b
r=new D.e(o).j(a1,a2,"\u512a\u5148\u5ea6",a3)
o=new D.e(o).j(a1,a2,"\u512a\u5148\u5ea6",a3)
n=B.a([],y.K)
for(m=y.q,l=0;l<3;++l){k=K.j3[l]
j=new D.e(a4.a.c.a.c.b.b)
n.push(new E.Nz(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=b1.$2(r,E.nua(new A.iG8(a5,a9),n,o,a9.w,y.j))
o=new D.e(a4.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
n=B.a([],t)
for(m=a9.x.a,l=0;l<3;++l){i=H.hP[l]
j=new D.e(a4.a.c.a.c.b.b)
n.push(new E.bzi(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iG9(a5,i),h))}o=b1.$2(o,new B.a7(C.F,h,h,Aa.i3(n,M.av,8,8),h))
n=a4.a.c.a.c.b.b
m=a9.z
n=B.a([new A.cBC(B.d(new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),a9.y,new A.iGb(a5,a9),h),new A.cCs(B.d(new D.e(n).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m,new A.iGc(a5,a9),h)],t)
if(m){m=a4.a.c.a.c.b.b
n.push(new A.bXe(new D.e(m),new D.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a9.Q,!1,new A.iGd(a5),h))}C.d.D(v,B.a([new B.a7(C.F,h,h,w,h),u,s,new G.a5(new A.iGe(a4,b0,a9,a5),h),p,q,r,o,E.bzk(n,h,h)],t))}return F.pL(!1,A.aoc(B.h(v,C.k,h,C.b,C.j,24,C.c),x,720,!0,a7),new A.iGf(a4),y.X)},
$S:z+13}
A.iJa.prototype={
$3$error(d,e,f){var x=null,w=f!=null,v=B.a([new B.a6(!0,new E.Ed(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!0,w,x),x),e],y.p)
if(w)v.push(new E.I3(x,f,x,x,x))
return B.h(v,C.k,x,C.b,C.j,0,C.c)},
$2(d,e){return this.$3$error(d,e,null)},
$S:345}
A.iGf.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iG4.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B4.ln[d]
x.W()
return null},
$S:2}
A.iG5.prototype={
$1(d){return this.b.oS(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iG6.prototype={
$1(d){return this.b.oO(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGe.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=this,k=null,j=e.b
if(j>=560){x=B.S(d,C.z)
x=x==null?k:x.gR()
w=(x==null?C.w:x).Z(1)<1.5}else w=!1
if(w)j=(j-16)/2
v=new A.iID()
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
p=v.$2(u,E.n7Y(t.a.c.a.c.gkX(),k,s,new A.iEQ(n,r),p,r.d,m))
x=x.v(0,"assignee")
s=t.a.c.a.c.b.b
u=new D.e(s).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
s=new D.e(s).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
q=B.a([],q)
for(o=0;o<5;++o)q.push(H.bT[o].a)
return F.bc(M.K,B.a([new B.u(j,k,p,k),new B.u(j,k,v.$2(x,E.n7Y(t.a.c.a.c.gkU(),s,u,new A.iER(n,r),q,r.e,m)),k)],y.p),M.av,C.y,M.K,24,16,k)},
$S:z+6}
A.iID.prototype={
$2(d,e){var x=null
return d==null?e:B.h(B.a([e,new E.I3(x,d,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
$S:905}
A.iEQ.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iER.prototype={
$1(d){var x=this.a
x.b=this.b.ox(d)
x.W()
return null},
$S:1}
A.iG7.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oy(C.i.a2(d))
x.W()}},
$S:92}
A.iG8.prototype={
$1(d){var x=this.a
x.b=this.b.oB(d)
x.W()
return null},
$S:z+18}
A.iG9.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iGb.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d)
x.W()
return null},
$S:22}
A.iGc.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iGd.prototype={
$1(d){var x=this.a
x.b=x.b.oD(d)
x.W()
return null},
$S:2}
A.ihx.prototype={
$0(){return this.blb()},
blb(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new N.ew(C.q.cs(o,60),C.q.a5(o,60),0)
o=new A.ihC(q,p)
u=v.b
t=y.G
x=B.a2(u,C.ab,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.ae(E.n_w(o,u,B.a([new B.aI(new A.iha(q,p),null)],y.p),null,s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.ae(E.aXa(null,new A.ihb(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.r.$1(r.a*60+r.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.ihC.prototype={
$1(d){return new A9.fg(new A.ihp(this.a,this.b),null)},
$S:7}
A.ihp.prototype={
$2(d,e){var x=this.a
return E.nug(this.b.d,new A.ihl(x,e),x.a)},
$S:z+26}
A.ihl.prototype={
$1(d){if(d!=null)this.b.$1(new A.ihh(this.a,d))},
$S:z+28}
A.ihh.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.iha.prototype={
$1(d){var x=null
return E.Av(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.igS(this.a,d))},
$S:z+35}
A.igS.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.ihb.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.b0j(B.a([E.Rz(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.ih2(d)),E.Av(!1,B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.igR(this.a,d))],y.p),u,!1,x,v)},
$S:z+2}
A.ih2.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.igR.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.keR.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d))},
$S:4}
A.lkO.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iS()},
$S:96}
A.lkM.prototype={
$1(d){return A.njf(new A.lkz(this.a))},
$S:103}
A.lkz.prototype={
$1(d){var x=this.a
return new B.bv(new A.lkk(x),null,x.a.c,null)},
$S:136}
A.lkk.prototype={
$2(d,e){return new G.a5(new A.ljQ(this.a),null)},
$S:z+11}
A.ljQ.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vX(new A.ljl(w,x),new A.ljm(),new A.ljn(w),new A.ljo(w,x),462,new A.ljp(w),v,null,y.N)},
$S:z+12}
A.ljp.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:63}
A.ljo.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.oyN(x),this.b)},
$S:7}
A.ljm.prototype={
$1(d){return E.n8_(d,null,y.H)},
$S:z+9}
A.ljl.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new G.a5(new A.liF(e,x),null),this.b)},
$S:88}
A.liF.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bZK(this.b,x,new G.aw(x,y.O))}return x},
$S:9}
A.ljn.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.b0c(C.aC,v,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===K.ep&&t.gjo().length!==0
x=B.b6(B_.v2,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.aoc(A.oEN(AT.oY(E.bzm(v,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,1040,!1,s)},
$S:z+14}
A.le_.prototype={
$0(){return A.nOJ(this.a)},
$S:0}
A.lft.prototype={
$1(d){return d.lm()},
$S:z+1}
A.lgO.prototype={
$2(d,e){var x=null
return E.ntV(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lgT(e),!0)},
$S:300}
A.lgT.prototype={
$1(d){return this.a.$0()},
$S:3}
A.lhV.prototype={
$1(d){var x=this.a.a.c
new A.lgp(d).$1(x.c)
x.W()
return null},
$S:1}
A.lgp.prototype={
$1(d){return d.c=this.a},
$S:z+1}
A.lhW.prototype={
$0(){return this.a.a.c.oV()},
$S:0}
A.lhX.prototype={
$0(){var x=this.a.a.c
new A.lgo().$1(x.c)
x.W()
return null},
$S:0}
A.lgo.prototype={
$1(d){return d.a=K.fl},
$S:z+1}
A.lhY.prototype={
$0(){var x=this.a.a.c
new A.lgm(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lgm.prototype={
$1(d){return d.d=d.d.dW(B.cs([this.a],y.X))},
$S:z+1}
A.lhZ.prototype={
$0(){var x=this.a.a.c
new A.lgl(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lgl.prototype={
$1(d){return d.e=d.e.dW(B.cs([this.a],y.X))},
$S:z+1}
A.li0.prototype={
$0(){return this.a},
$S:z+16}
A.li1.prototype={
$2(d,e){var x=this.a,w=x[e]
x=x.length-1
return new A.bjc(e===0,e===x,A.oxz(this.b,w,e<x),new G.aw("task-frame-row-"+w.a,y.O))},
$S:z+17}
A.l8q.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l8r.prototype={
$0(){var x=this.a,w=this.b
return A.bpC(x,w,new A.l82(x,w,this.c))},
$S:0}
A.l82.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.l8s.prototype={
$0(){return A.nOx(this.a,this.b)},
$S:0}
A.l7j.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+3}
A.l7k.prototype={
$1(d){return d.y},
$S:z+3}
A.l7l.prototype={
$0(){var x=this.a,w=this.b
return A.bpC(x,w,new A.l6Z(x,w,this.c))},
$S:0}
A.l6Z.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l7m.prototype={
$0(){return A.eiK(this.a,this.b)},
$S:0}
A.l7n.prototype={
$0(){return A.nOx(this.a,this.b)},
$S:0}
A.l8Q.prototype={
$2(d,e){var x=this.a
return E.Y1(E.t8(Ap.nS,null,e.e,!1,x,null),x)},
$S:z+19}
A.lfe.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oG(this.b),u=w.gfi(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.n_E(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lf2(w,v))},
$S:0}
A.lf2.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oQ(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.leF.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=B.a([],y.p)
for(x=G.a_(H.bh,0,y.P),w=J.O(x.a),x=x.b,v=new G.a0(w,x),u=this.a;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
t.a=null
r=t.a=s.b
p.push(new E.a3a(new B.N(D.aW(r.b,u.a.c.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,new A.Hm(new A.bm0(r.a,q),q),q,new A.leu(t,d),!1,s.a<2,q))}return E.bzk(p,q,q)},
$S:z+20}
A.leu.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x.a)
return null},
$S:0}
A.leG.prototype={
$0(){return this.a.a.c.ov(this.b,this.c)},
$S:0}
A.ldG.prototype={
$0(){return A.l9z(this.a)},
$S:10}
A.lc6.prototype={
$1(d){return new A9.fg(new A.lbI(this.a,this.b),null)},
$S:z+21}
A.lbI.prototype={
$2(d,e){return B.h(B.a([new G.a5(new A.lbe(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:121}
A.lbe.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.ab,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gR()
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
r.push(new E.BD(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.f_l(r,u,new A.laB(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.x)
for(m=y.D,p=0;p<3;++p){o=K.iZ[p]
l=new D.e(x.a.c.b.b)
n.push(new E.BD(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.f_l(n,u,new A.laC(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=E.n7X(j,j,l.gkX(),r,new A.laD(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bT[p].a)
return F.bc(M.K,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.n7X(j,j,x.a.c.gkU(),l,new A.laE(t,q),n,j,t.d,k),j)],y.p),M.av,C.y,M.K,16,24,j)},
$S:z+6}
A.laB.prototype={
$1(d){return this.b.$1(new A.l9S(this.a,d))},
$S:z+22}
A.l9S.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.laC.prototype={
$1(d){return this.b.$1(new A.l9R(this.a,d))},
$S:z+23}
A.l9R.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.laD.prototype={
$1(d){return this.b.$1(new A.l9Q(this.a,d))},
$S:17}
A.l9Q.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.laE.prototype={
$1(d){return this.b.$1(new A.l9O(this.a,d))},
$S:17}
A.l9O.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.lc5.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.Rz(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lbJ(w,d)),E.Av(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lbK(this.a,w,d))],y.p)},
$S:187}
A.lbJ.prototype={
$0(){A.nOJ(this.a)
this.b.$0()},
$S:0}
A.lbK.prototype={
$0(){var x=this.b.a.c
new A.lbf(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lbf.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+1}
A.m2O.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+24}
A.maN.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+39}
A.maM.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.maO.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.maf(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a3(u.c.$1(d),C.m,t,C.u,t,t,t,t,t,t,!1,C.x)
w=B.a([],y.p)
v=J.cv(r)
if(v.gaf(r)>1)C.d.D(w,v.qd(r,v.gaf(r)-1))
w.push(E.Rz(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.mag(d)))
if(v.gf6(r))w.push(v.gb5(r))
return E.b0j(w,x,!1,t,s)},
$S:z+2}
A.maf.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mag.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lwI.prototype={
$1(d){var x=this.a.a.c
x.w=A6.eL[d]
x.W()
return null},
$S:2}
A.lwJ.prototype={
$0(){return new G.a5(new A.lwq(this.a,this.b,this.c),null)},
$S:z+8}
A.lwq.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(F.C(B.a([F.R(i,1),new B.u(280,n,A.nPb(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nPb(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.dq(m)
x=(m==null?$.dn():m).b
m=h.c
m.toString
m=E.dq(m)
if(m==null)m=$.dn()
i=h.a.c
w=i.jb(i.Q)
i=h.a.c
v=i.b.e
u=AX.vc(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
t=(i==null?C.w:i).Z(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gn4()
q=E.nu2(n,s,n,u.b,n,new D.e(i).ps(w,v),160*C.i.G(t,1,1.6),u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),n,n,n,n,n,n,n,n,n,x.at.u(m.a.x),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aW(v),n,n,n,n,n,n,n,n,n,x.r,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).oU(w,v),n,n,n,n,n,n,n,n,n,x.y,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(F.C(B.a([q,F.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oA8(h,h.a.c.Q))
i=A.lrQ(h)
m.push(E.Av(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),X.ek,!1,n,i))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.ozo(h,l)
m=l?F.C(B.a([F.R(m,2),F.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.ovv(h)
if(m==null){m=B.a([new A1.hI(A.nN8(h),150,8,n),A.nMO(h)],k)
if(o!=null)m.push(o)
m.push(A.nMu(h,220))}else{i=B.aL(A.nN8(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A1.hI(i,150,8,n),new A1.hI(B.a([A.nMO(h),A.nMu(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lqB.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lqC.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.dq(p)
x=(p==null?$.dn():p).b.z
p=this.b
w=B.bd(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gR()
t=AZ.ks(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).oY(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:97}
A.lqD.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lpU.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:116}
A.lpS.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:91}
A.ls3.prototype={
$0(){return A.lr6(this.a)},
$S:10}
A.lrv.prototype={
$1(d){return new A.aTJ(this.a.a.c,this.b)},
$S:z+27}
A.lru.prototype={
$1(d){var x=null
return B.a([E.Av(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),X.ek,!1,x,new A.lrh(this.a,d))],y.p)},
$S:199}
A.lrh.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ot(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lsc.prototype={
$0(){return A.lvM(this.a)},
$S:10}
A.lwi.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.b0j(B.a([E.Rz(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lvX(d)),E.Av(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lvY(d))],y.p),x,!0,x,v)},
$S:z+2}
A.lvX.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lvY.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lpE.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t),r=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),q=u.$1(t),p=x.d,o=p.c
o.toString
o=E.dq(o)
return B.J(w,!0,w,E.uT(w,new A.lpn(t,p,v,x.e,u,x.f,x.r),!1,d,w,r,B.d(q,w,w,w,w,w,w,w,w,w,(o==null?$.dn():o).b.y,w,w,w,w,w)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:222}
A.lpn.prototype={
$0(){return this.blj()},
blj(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.m9W(new A.lp7(p,u,r),new A.lp8(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lp8.prototype={
$1(d){var x=this,w=x.f
return new A.aV1(x.b,x.c,x.d,x.e,new A.loY(x.a,w),null,w.l("aV1<0>"))},
$S(){return this.f.l("aV1<0>(c)")}}
A.loY.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lp7.prototype={
$1(d){var x=null
return B.a([E.Av(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.loZ(this.a,d))],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.loZ.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lvi.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.cW("maya"),t=B.d(v.a.c.cW("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.uT(new A.aSV(u,x),x,!1,d,B.d(new D.e(v.a.c.b.b).j(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+0}
A.lvk.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=this.b,p=B.b6(AY.ra,x,x,q,x,x,x,x,x,x,x,x,x,x)
q=B.d(new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,B.dj(x,x,q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x),x,x,x,x,x)
return B.J(x,!0,x,E.uT(new A.Hm(p,x),A.ozx(t),!1,d,x,q,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:222}
A.lvl.prototype={
$1(d){var x=this.a
new A.lt1(x,d).$0()
x.W()
return null},
$S:z+29}
A.lt1.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lvm.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vw(d)},
$S:4}
A.lvn.prototype={
$1(d){var x=this.a
new A.lt_(x,d).$0()
x.W()
return null},
$S:8}
A.lt_.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lvo.prototype={
$1(d){return d.c},
$S:z+30}
A.lvp.prototype={
$1(d){var x=this.a
new A.lsZ(x,d).$0()
x.W()
return null},
$S:z+31}
A.lsZ.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lvq.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:295}
A.lvr.prototype={
$1(d){var x=this.a
new A.lsY(x,d).$0()
x.W()
return null},
$S:3}
A.lsY.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lvs.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d*60))},
$S:z+32}
A.lvt.prototype={
$1(d){var x=this.a
new A.lsX(x,d).$0()
x.W()
return null},
$S:8}
A.lsX.prototype={
$0(){return this.a.e=C.i.a2(this.b*60)},
$S:0}
A.lvC.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,new E.b0n(B.a([w?"Cmd":"Ctrl",d],y.s),x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:172}
A.ltq.prototype={
$1(d){var x=null
return E.uT(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"))},
$S:z+0}
A.ltr.prototype={
$1(d){var x=null
return E.uT(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"))},
$S:z+0}
A.lts.prototype={
$1(d){var x=null
return E.uT(I.fnp,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,8,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+0}
A.ltt.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.C(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.ab,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:49}
A.jFn.prototype={
$1(d){var x=this.a
x.n(new A.jFe(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jFe.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iMi.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qK(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.nu_($.dl(),p.v(0,"start"),m,u,o,l,q.gpB(),n),E.bzk(B.a([new A.bXe(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,!1,new A.iLV(t),u)],k),u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(new E.I3(u,x,u,u,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.a)
for(m=y.W,w=0;w<3;++w){v=H.bh[w]
n.push(new E.BD(v.a,new B.N(D.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.f_l(n,o,new A.iLW(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.NB(!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,s,u,5,2,!1,new A.iLX(t),u,u,u,u,u))
return B.h(k,C.k,u,C.b,C.f,16,C.c)},
$S:87}
A.iLV.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLq(x,d).$0()
w.W()
return null},
$S:2}
A.iLq.prototype={
$0(){return this.a.gc_().c=this.b},
$S:0}
A.iLW.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLp(x,d).$0()
w.W()
return null},
$S:1}
A.iLp.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iLX.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLo(x,d).$0()
w.W()
return null},
$S:1}
A.iLo.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.lMX.prototype={
$0(){return new G.a5(new A.lLU(this.a),null)},
$S:z+8}
A.lLU.prototype={
$2(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=B.S(a5,C.z)
a4=a4==null?a3:a4.gR()
x=(a4==null?C.w:a4).Z(1)
w=a6.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===H.ao?"\u060c ":" \xb7 "
a4=this.a
t=a4.a.c.gnN()
s=new D.e(a4.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=A.ekA(a4,1)
q=y.Y
p=B.a([],q)
if(t.length===0)p.push(new A.lLb(a4))
for(o=t.length,n=0;n<t.length;t.length===o||(0,B.H)(t),++n)p.push(new A.lLc(a4,t[n]))
p.push(new A.lLd(a4,t))
m=new A.VI(s,r,p,AM.ik)
l=a4.a.c.gnZ()
s=new D.e(a4.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
r=A.ekA(a4,v?3:2)
p=B.a([],q)
if(l.length===0)p.push(new A.lLe(a4))
for(o=G.a_(l,0,y._),k=J.O(o.a),o=o.b,j=new G.a0(k,o);j.B();){i={}
h=j.c
h=h>=0?new B.v(o+h,k.gF()):B.M(B.Z())
i.a=i.b=null
i.b=h.a
i.a=h.b
p.push(new A.lLg(i,a4))}p.push(new A.lLh(a4))
g=new A.VI(s,r,p,A3.nx)
f=a4.a.c.gmJ()
s=new D.e(a4.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
r=A.ekA(a4,v?4:5)
p=B.a([],q)
if(f.length===0)p.push(new A.lLi(a4))
for(o=f.length,n=0;n<f.length;f.length===o||(0,B.H)(f),++n)p.push(new A.lLj(f[n],a4))
e=new A.VI(s,r,p,A3.nz)
s=new D.e(a4.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=A.ekA(a4,v?2:3)
q=B.a([],q)
for(n=0;n<5;++n)q.push(new A.lLk(H.bT[n],a4))
d=new A.VI(s,r,q,A3.m8)
s=a4.a.c.jw(H.iQ)
a0=O.lm(new A.lLl(a4,v,u),a4.a.c.a.e.$0(),s,y.k)
s=new A.lMj()
a1=new G.co(A.oC_(a4),a4.w)
a2=new G.co(A.oCl(a4),a4.y)
r=a4.a.c.b.b
q=$.dl()
p=new D.e(r).gcr()[B.b5(q)-1]
o=r===H.ao?"\u060c ":" \xb7 "
q=new D.e(r).hH(q)
r=a4.c
r.toString
r=E.dq(r)
if(r==null)r=$.dn()
k=a4.c
k.toString
k=E.dq(k)
if(k==null)k=$.dn()
k=B.d((p+o+q).toUpperCase(),a3,a3,a3,a3,a3,a3,a3,a3,a3,r.b.at.u(k.a.x),a3,a3,a3,a3,a3)
r=new D.e(a4.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a4.c
q.toString
q=E.dq(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a3,a3,a3,B.d(r,a3,a3,a3,a3,a3,a3,a3,a3,a3,(q==null?$.dn():q).b.c,a3,a3,a3,a3,a3),!1,a3,a3,a3,a3,a3,!1,a3,!1,a3,a3,!0,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.o,a3)],p),C.v,a3,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([Y.lT(a3,B.a([new Y.fu(a3,a3,B.a([a1,C.an,a2],p))],y.T),A2.nX,T.dC,T.fD),A.oBe(a4,m,d,t.length!==0),F.C(B.a([F.R(s.$1(B.a([g,e],p)),1),F.R(a0,1)],p),C.v,a3,C.b,C.j,24,a3,a3)],p))
else C.d.D(q,B.a([a1,a2,B.iy(m,a4.x,a3,a3),g,d,a0,e],p))
return s.$1(q)},
$S:9}
A.lLb.prototype={
$1(d){var x=null
return E.uT(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lLc.prototype={
$1(d){return A.oBs(this.a,this.b,d)},
$S:58}
A.lLd.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).nY(new B.aU(t,new A.lJW(),B.aM(t).l("aU<1>")).gaf(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.uT(I.fnx,new A.lJX(w),!1,d,v,u,x)},
$S:z+0}
A.lJW.prototype={
$1(d){return d.y},
$S:z+3}
A.lJX.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lLe.prototype={
$1(d){var x=null
return E.uT(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lLg.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aW(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.uT(new A.Hm(new A.bm0(w,t),new G.aw("today-blocks-lead-"+r,y.O)),t,!1,d,B.d(new D.e(v).nM(q)+A.ngO(s)+s.a.c.c4(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:58}
A.lLh.prototype={
$1(d){var x=null,w=this.a
return E.uT(I.fnI,new A.lJV(w),!1,d,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+0}
A.lJV.prototype={
$0(){return this.a.bv(H.f9)},
$S:0}
A.lLi.prototype={
$1(d){var x=null
return E.uT(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lLj.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aW(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.uT(new A.Hm(Ag.C8,new G.aw("today-later-lead-"+w.a,y.O)),new A.lJT(v,w),!1,d,B.d(new D.e(u).gcr()[B.b5(w.f)-1]+A.ngO(v)+v.a.c.c4(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+0}
A.lJT.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lLk.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aW(u,q)
q=B.d(D.aW(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jk(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aW(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.uT(new A.aSV(x,new G.aw("today-team-lead-"+t,y.O)),v,!1,d,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+0}
A.lLl.prototype={
$2(d,e){var x,w,v,u,t,s,r=this.a,q=new D.e(r.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p=A.ekA(r,this.b?5:4),o=B.a([],y.Y)
if(J.fh(r.a.c.z.a[0]))o.push(new A.lJR(r))
for(x=G.a_(r.a.c.z.a[0],0,y.m),w=J.O(x.a),x=x.b,v=new G.a0(w,x),u=this.c;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
t.a=t.b=null
t.b=s.a
t.a=s.b
o.push(new A.lJS(t,r,u,e))}return new A.VI(q,p,o,B8.pL)},
$S:z+33}
A.lJR.prototype={
$1(d){var x=null
return E.uT(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lJS.prototype={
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
p=B.d(new D.e(v.b.b).l3(q,v.cW(p[3])),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=w.a.c.b.b
s=s.a.a
v=D.aW(s[4],w)
s=s[0]
q=u.d.b
q.toString
q=new D.e(w).oR(s,q)
return E.uT(new A.Hm(x,new G.aw("today-feed-lead-"+r,y.O)),t,!1,d,B.d(v+u.c+B.jF(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t)},
$S:z+0}
A.lMj.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lE2.prototype={
$3$level(d,e,f){var x=f?T.fD:T.m5
return Y.lT(null,B.a([new Y.fu(null,null,B.a([d,C.an,e],y.p))],y.T),A2.nX,T.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:174}
A.lG3.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+3}
A.lGu.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.aXa(null,new A.lH5(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lH5.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=B.d(o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),m=q.b,l=B.a([E.Rz(B.d(new D.e(m.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,new A.lGE(d))],y.p),k=new D.e(m.a.c.b.b).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"),j=q.c,i=C.i.G(j,1,1.6)
j=j>1.4?3:5
x=B.a([],y.c)
for(w=q.d,v=w.length,u=y.s,t=0;t<w.length;w.length===v||(0,B.H)(w),++t){s=w[t]
r=m.a.c
x.push(new S.bV(D.aW(s.b,r.b.b),p,p,p,p,B.a([r.c4(s.d)],u),p,!0,s.a))}return E.b0j(l,B.J(p,p,p,E.ntW(!0,x,k,52*i*j,new A.lGF(d),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p),!1,p,n)},
$S:z+2}
A.lGE.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lGF.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+34}
A.lFv.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).oa(s)
u=new D.e(u.a.c.b.b).oJ(x)
t=w.e
t=w.d?t.w:t.x
return new B.hf(B.J(v,v,v,AB.cJ(C.F,B.d(x,K.jh,v,v,v,v,v,v,v,v,w.c.f.v6(t,A4.a5,44,1.1),v,C.U,v,v,v),AC.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.lG4.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.lG5.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.Av(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Aj.G1,!1,A8.hG,s.gop())
s=u.b.length===0
x=s?t:u.c
w=E.k2(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.FY,!1,A8.i_,x,t)
if(u.d)v=A7.tq(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.Av(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.FX,!1,t,s)}s=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lIO.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gR()
x=(o==null?C.w:o).Z(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dI(v.gj6().length)
t=new D.e(o.a.c.b.b).aW(this.b)
v=o.a.c.b.b
s=new A.cgJ(AN.lF,new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lIE(o),Ad.w3)
r=new A.cgJ(Ab.kC,new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lIF(o),Ad.w4)
q=new A.dra(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new Ay.e8(F.C(B.a([F.R(s,1),F.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(F.R(q,1))
else o.push(new B.u(p,148*C.i.G(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lIE.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lIF.prototype={
$0(){return this.a.bv(H.f9)},
$S:0}
A.lEp.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.jMb.prototype={
$1(d){return d.a===this.a.c},
$S:93}
A.ixc.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.iwt.prototype={
$2(d,e){var x,w=null,v=this.b,u=A0.e3(v.f,-1,C.O,1),t=this.a,s=t.c
if(s<=0)t=B6.oe
else{x=e.d
x=C.i.G(x*s,14,x)
t=t.d?w:A0.e3(v.ax,-1,C.O,1.5)
t=new B.u(14,x,new B.ad(new B.ah(this.c,w,t,w,w,w,w,C.V),C.S,w,w),w)}return new B.ad(new B.ah(v.e,w,u,w,w,w,w,C.V),C.S,new B.a7(Ao.be,w,w,t,w),w)},
$S:250}
A.lZL.prototype={
$1(d){return new E.a3e(d,null)},
$S:z+36}
A.lZs.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.b0j(B.a([E.Rz(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lZ0(d)),E.k2(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lZ1(d),x),E.Av(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lZ3(d))],y.p),u,!1,x,v)},
$S:z+2}
A.lZ0.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZ1.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZ3.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m_q.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lY3.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="maya",i="Fieldwork Studio",h=this.a,g=h.a.c
if(!g.f){g=g.b.b
x=B.d(new D.e(g).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
return A.aoc(E.n83(E.Av(!1,B.d(new D.e(g).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,new A.lXC(h)),R.ciJ,k,x),k,1040,!0,k)}g=B.a([],y.f)
for(x=G.a_(B.a([new B.v(h.w,L.aG),new B.v(h.x,L.bp),new B.v(h.y,L.bp),new B.v(h.z,L.aG)],y.U),0,y.b),w=J.O(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=u.a
s=u.b
u=h.a.c.b.b
g.push(new E.a3f(s.a,new D.e(u).gkh()[t].a,new D.e(u).gkh()[t].b,s.b))}x=h.a.c
w=x.CW
v=B.a([],y.J)
for(r=0;r<4;++r){u=H.bJ[r].a
q=Ai.rq[u]
p=new D.e(h.a.c.b.b)
v.push(new E.ao7(new B.c4(q,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)))}u=h.a.c
q=u.r
p=u.as
o=new D.e(u.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
u=u.cW(j)
n=h.a.c.cW(j)
m=B.d(h.a.c.cW(j),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=h.a.c
u=B.J(k,!0,k,E.uT(new A.aSV(n,k),new A.lXD(h),!1,!1,B.d(new D.e(l.b.b).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k),!1,k,k,k,k,k,!0,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,o+", "+u,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,k)
switch(l.r.a){case 0:o=A.oCE(h)
break
case 1:o=A.oyR(h)
break
case 2:o=A.oA0(h)
break
case 3:o=A.ozN(h)
break
default:o=k}return E.nuh(E.f_c(new G.a5(new A.lXE(h),k),o,v,I.fq7,E.o1Q(),new A.lXF(h),q.a,p==null,u),x.gpE(),w,g)},
$S:11}
A.lXC.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fd(H.bj)
return null},
$S:0}
A.lXF.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.lXE.prototype={
$2(d,e){var x,w=null,v="Add entry",u="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",t="\u8a18\u9332\u3092\u8ffd\u52a0",s="Eintrag hinzuf\xfcgen",r=this.a,q=r.a
if(e.b<120){q=q.c.b.b
x=new D.e(q).j(v,u,t,s)
q=new D.e(q).j(v,u,t,s)
x=E.Y1(E.t8(X.ek,w,A.lrQ(r),!0,q,w),x)
r=x}else{r=A.lrQ(r)
r=E.Av(!1,B.d(new D.e(q.c.b.b).j(v,u,t,s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),X.ek,!1,w,r)}return r},
$S:910}
A.lXD.prototype={
$0(){return this.a.bv(H.o4)},
$S:0}
A.kMW.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.kMX(w),t=new A.kMY(v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return E.ntR(q,new A.kMT(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kMU(u),new A.kMV(u),K.i8,s,"Stint")},
$S:z+37}
A.kMX.prototype={
$1(d){var x=this.a
return new A.clj(x.gfw(),x.e)},
$S:7}
A.kMY.prototype={
$1(d){var x=this.a,w=E.o3I(x.r,x.f,d)
if(x.c){x=w.b
return E.RD(w.b0,w.c6,w.Y,w.M,w.dO,w.cI,w.CW,w.at,w.rx,w.y1,w.c3,w.fR,w.k3,w.p1,w.x1,w.a,w.A,null,w.f,w.y2,w.aI,Bf.hY,w.b3,w.a9,w.am,w.U,w.e,w.e1,w.as,w.k2,w.w,w.z,w.ah,w.ch,w.fy,w.dx,w.r,w.db,w.xr,w.x2,w.cv,w.dn,w.fx,w.RG,w.Q,w.cz,w.id,w.go,w.da,w.cE,w.bp,w.ax,w.p4,w.k4,w.R8,w.bm,w.ba,w.bW,w.bP,w.cm,w.aD,w.p2,w.fr,w.x,w.d,w.ak,w.fb,w.p3,w.eJ,w.cy,w.bf,w.cf,w.ha,w.cA,w.bI,w.ok,w.c0,w.aB,w.k1,w.b6,w.y,w.ay,w.dy,x,w.ry,w.bd,w.cF,w.cx,w.bM,w.bk,w.to)}return w},
$S:z+38}
A.kMU.prototype={
$1(d){return B.a([A.njf(this.a)],y.g)},
$S:150}
A.kMV.prototype={
$1(d){return A.njf(this.a)},
$S:103}
A.kMT.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oE(!0,q)
r=this.a
x=B.az(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cG(C.cT,!u,!1,!1,u,C.aO),new A.kMR(r))}e.toString
return new O.ho(s,B.hy(Be.Dn(new AG.hw(x,e,t),new A.kMS(r)),q),t)},
$S:z+25}
A.kMS.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.kMR.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.mbr.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:128};(function installTearOffs(){var x=a._instance_0u
x(A.c_0.prototype,"giv","cd",5)
var w
x(w=A.br8.prototype,"gi9","hl",4)
x(w,"gip","eb",5)
x(w,"gkT","i5",4)})();(function inheritance(){var x=a.inheritMany
x(B.i,[A.cCs,A.cBC,A.bqg,A.bXe,A.bjc,A.Hm,A.bm0,A.c4p,A.cgJ,A.VI,A.dra,A.dqZ,A.edg,A.aSV])
x(B.dR,[A.f_F,A.eYe,A.ihx,A.ihh,A.igS,A.ih2,A.igR,A.le_,A.lhW,A.lhX,A.lhY,A.lhZ,A.li0,A.l8q,A.l8r,A.l82,A.l8s,A.l7l,A.l6Z,A.l7m,A.l7n,A.lfe,A.lf2,A.leu,A.leG,A.ldG,A.l9S,A.l9R,A.l9Q,A.l9O,A.lbJ,A.lbK,A.mag,A.lwJ,A.lqB,A.lqD,A.ls3,A.lrh,A.lsc,A.lvX,A.lvY,A.lpn,A.loZ,A.lt1,A.lt_,A.lsZ,A.lsY,A.lsX,A.jFe,A.iLq,A.iLp,A.iLo,A.lMX,A.lJX,A.lJV,A.lJT,A.lGu,A.lGE,A.lIE,A.lIF,A.lEp,A.lZ0,A.lZ1,A.lZ3,A.m_q,A.lXC,A.lXD,A.kMS,A.kMR])
x(B.d6,[A.f_E,A.eYd,A.iEf,A.iEg,A.iJa,A.iG4,A.iG5,A.iG6,A.iEQ,A.iER,A.iG7,A.iG8,A.iG9,A.iGb,A.iGc,A.iGd,A.ihC,A.ihl,A.iha,A.ihb,A.keR,A.lkO,A.lkM,A.lkz,A.ljp,A.ljo,A.ljm,A.ljn,A.lft,A.lgT,A.lhV,A.lgp,A.lgo,A.lgm,A.lgl,A.l7j,A.l7k,A.leF,A.lc6,A.laB,A.laC,A.laD,A.laE,A.lc5,A.lbf,A.maN,A.maM,A.maO,A.maf,A.lwI,A.lpU,A.lpS,A.lrv,A.lru,A.lwi,A.lpE,A.lp8,A.loY,A.lp7,A.lvi,A.lvk,A.lvl,A.lvm,A.lvn,A.lvo,A.lvp,A.lvq,A.lvr,A.lvt,A.lvC,A.ltq,A.ltr,A.lts,A.jFn,A.iLV,A.iLW,A.iLX,A.lLb,A.lLc,A.lLd,A.lJW,A.lLe,A.lLg,A.lLh,A.lLi,A.lLj,A.lLk,A.lJR,A.lJS,A.lMj,A.lE2,A.lG3,A.lH5,A.lGF,A.lFv,A.jMb,A.lZL,A.lZs,A.lXF,A.kMX,A.kMY,A.kMU,A.kMV,A.mbr])
x(B.k,[A.bZK,A.aV1,A.aTJ,A.bQy,A.clj])
x(B.m,[A.c_0,A.c8f,A.c_u,A.br8,A.ed9])
x(B.dV,[A.iDG,A.iDH,A.iJi,A.iIW,A.iGf,A.iGe,A.iID,A.ihp,A.lkk,A.ljQ,A.ljl,A.liF,A.lgO,A.li1,A.l8Q,A.lbI,A.lbe,A.m2O,A.lwq,A.lqC,A.lvs,A.ltt,A.iMi,A.lLU,A.lLl,A.lG4,A.lG5,A.lIO,A.ixc,A.iwt,A.lY3,A.lXE,A.kMW,A.kMT])})()
B.cy(b.typeUniverse,JSON.parse('{"bqg":{"i":[],"b":[]},"cCs":{"i":[],"b":[]},"cBC":{"i":[],"b":[]},"bZK":{"k":[],"b":[]},"bjc":{"i":[],"b":[]},"aV1":{"k":[],"b":[]},"aTJ":{"k":[],"b":[]},"c_u":{"m":["aTJ"]},"VI":{"i":[],"b":[]},"br8":{"m":["clj"]},"bQy":{"k":[],"b":[]},"clj":{"k":[],"b":[]},"c_0":{"m":["bZK"]},"bXe":{"i":[],"b":[]},"c8f":{"m":["aV1<1>"]},"Hm":{"i":[],"b":[]},"bm0":{"i":[],"b":[]},"c4p":{"i":[],"b":[]},"cgJ":{"i":[],"b":[]},"dra":{"i":[],"b":[]},"dqZ":{"i":[],"b":[]},"edg":{"i":[],"b":[]},"aSV":{"i":[],"b":[]},"ed9":{"m":["bQy"]}}'))
var y=(function rtii(){var x=B.L
return{Q:x("eS"),u:x("b0h"),q:x("Nz<en>"),W:x("BD<l>"),D:x("BD<ek>"),n:x("BD<el>"),k:x("aX"),I:x("e2"),Z:x("o<f>"),J:x("o<ao7>"),o:x("o<a3b>"),K:x("o<Nz<en>>"),a:x("o<BD<l>>"),x:x("o<BD<ek>>"),d:x("o<BD<el>>"),V:x("o<RC>"),f:x("o<a3f>"),R:x("o<fM>"),e:x("o<cF>"),E:x("o<dd>"),c:x("o<bV>"),C:x("o<ej>"),U:x("o<+(dM<m<k>>,jv)>"),g:x("o<d4<@>>"),s:x("o<l>"),T:x("o<fu>"),p:x("o<b>"),L:x("o<be?>"),Y:x("o<b(A)>"),r:x("al<fk>"),z:x("al<m<k>>"),F:x("al<c_u>"),t:x("al<br8>"),w:x("eT"),j:x("en"),G:x("ew"),b:x("+(dM<m<k>>,jv)"),P:x("+id,name(l,+(l,l,l,l))"),m:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),cl:x("h_"),aa:x("ef"),N:x("l"),B:x("ek"),A:x("el"),v:x("lE<l>"),O:x("aw<l>"),l:x("b"),h:x("b(A)"),y:x("A"),i:x("r"),S:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.b9P=new Z.pE(C.AZ,C.p)
I.ciD=new E.aod(null,56,null)
I.fnj=new A.c4p(!0,10,AJ.kQ)
I.fnp=new A.Hm(At.x8,null)
I.fnx=new A.Hm(Ae.v6,AO.oS)
I.fnI=new A.Hm(Af.rb,null)
I.fq7=new A.edg(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pdB","o97",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.np6(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["83GBD4lott7eDJ397L4kIsXYiPs="]=a.current})($__dart_deferred_initializers__);