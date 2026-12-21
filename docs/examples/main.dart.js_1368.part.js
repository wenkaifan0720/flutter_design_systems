((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Am,A_,An,Ao,Ap,Aq,H,A5,Ar,As,At,T,Au,Av,Aw,Ax,Ay,Az,A6,AA,A0,U,AB,AC,A={
ois(d,e,f,g,h,i,j){return new A.bty(g,j,i,f,d,e,h,null)},
cHc:function cHc(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
f5A:function f5A(d,e){this.a=d
this.b=e},
f5z:function f5z(d){this.a=d},
cGo:function cGo(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
f37:function f37(d,e){this.a=d
this.b=e},
f36:function f36(d){this.a=d},
bty:function bty(d,e,f,g,h,i,j,k){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.a=k},
of3(d){var x,w,v,u,t,s=null,r=Q.wG(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aP(q)
w=new D.e(d.a.c.b.b).n4(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aP(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=K.e_
break A}t=K.f3
break A}r=A.nxK(u,v?s:new D.e(d.a.c.b.b).i("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).i("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aP(o)
u=new D.e(d.a.c.b.b).n4(o)
return B.a([r,A.nxK(s,s,new D.e(d.a.c.b.b).qA(n),w,s,x,u)],y.g)},
oZk(d){var x,w,v,u=null,t=d.a.c.glz().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).i("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pS(x.gq8(),t)
x=A.nxK(u,u,new D.e(d.a.c.b.b).i("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
oeJ(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wE(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).i(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).i(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glt()
s=Q.wF(s)
return B.h(B.a([E.ZF(x,B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.b3H(new E.bCO(t.c,t.a,t.b,p,0,60,r,s,x),!1,x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
oep(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).i(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glz().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).i("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.dr(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dq():m).b.y,w,w,w,w,w))}else{o=new D.e(n.c.b.b).i("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.dr(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dq():m).b.y,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).i(v,u,t,s)
n=Q.wC(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bCW(n,m,new A.ks7(d),new D.e(x.b.b).glt(),Q.wD(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.ZF(w,B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),E.b3H(p,!1,w,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
p2o(d){var x=null
return Bb.w5(B.J(x,x,x,B.ug(C.m,x,d.f,C.e7,B.va(),new A.lG_(d),x,x,C.jn,!1,x,C.jx),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lG1(d),y.H)},
ogU(d){return new A.lyu(d)},
ohn(d){var x
d.e.fP(L.dv)
x=d.a.c
new A.lA8().$1(x.c)
x.V()},
lqf(d){var x=0,w=B.ah(y.H)
var $async$lqf=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=2
return B.a9(d.bO(),$async$lqf)
case 2:if(f&&d.c!=null)d.a.c.po()
return B.af(null,w)}})
return B.ag($async$lqf,w)},
p1h(d){return new A.lxO(d)},
p1Q(d){return new A.lyE(d)},
lAm(d,e){var x=0,w=B.ah(y.H),v,u
var $async$lAm=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:x=e===F.dD&&d.a.c.ax!=null?3:4
break
case 3:x=5
return B.a9(d.bO(),$async$lAm)
case 5:if(!g||d.c==null){x=1
break}d.a.c.cY(null)
case 4:u=d.a.c
u.y=e
u.V()
case 1:return B.af(v,w)}})
return B.ag($async$lAm,w)},
p28(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=d.a.c,i=j.c,h=j.gj6(),g=J.hq(d.a.c.as.a[6])&&i.gnB()
j=d.a.c
x=j.b.b
w=B.d(new D.e(x).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
v=new D.e(x).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe")
u=A.p1h(d)
v=E.Tn(E.qt(B.aS(Av.zA,k,k,k,k,k,k,k,k,k,k,k,k,k),k,u,!1,v,k),v)
x=new D.e(x).i("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
u=y.p
t=E.b3F(B.a([v,E.Tn(E.qt(B.aS(B4.qp,k,k,k,k,k,k,k,k,k,k,k,k,k),k,j.ge0(),!1,x,k),x),d.giP()],u),k,k,w)
s=new A.lBF()
w=d.a.c.b.b
x=new D.e(w).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(k,k,k,E.nVo(d.e,new D.e(w).i("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),k,new A.lCJ(d)),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,x,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,k)
w=A.p1_(d,f)
j=d.a.c
v=j.e
r=B.aS(v?A0.ee:Aw.tP,k,k,k,k,k,k,k,k,k,k,k,k,k)
j=j.b.b
j=B.a([x,Aa.tT(w,k,k,8,E.k_(B.d(v?new D.e(j).i("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(j).i("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),r,!1,k,new A.lCK(d),k),8)],u)
if(f){x=new D.e(d.a.c.b.b).i("View","\u0637\u0631\u064a\u0642\u0629 \u0627\u0644\u0639\u0631\u0636","\u8868\u793a","Ansicht")
w=B.a([],y.A)
for(v=y.j,q=0;q<2;++q){p=M.jk[q]
r=new D.e(d.a.c.b.b)
w.push(new E.GL(p,new B.M([r.i("List","\u0642\u0627\u0626\u0645\u0629","\u30ea\u30b9\u30c8","Liste"),r.i("Table","\u062c\u062f\u0648\u0644","\u8868","Tabelle")][p.a],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),v))}v=d.a.c.y
j.push(new B.a7(C.C,k,k,E.nxJ(A.p1Q(d),w,x,v,y.b9),k))}if(i.giJ()>0){x=B.a([],u)
w=i.a
if(w!==F.fy)x.push(s.$2(new D.e(d.a.c.b.b).tz(w),new A.lCL(d)))
for(w=i.d,w=w.gaM(w);w.B();){v=w.gG()
x.push(s.$2(d.a.c.bR(v),new A.lCM(d,v)))}for(w=i.e,w=w.gaM(w);w.B();){v=w.gG()
x.push(s.$2(d.a.c.bS(v),new A.lCN(d,v)))}for(w=i.f,w=w.gaM(w);w.B();){v=w.gG()
r=new D.e(d.a.c.b.b)
x.push(s.$2([r.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),r.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),r.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][v.a],new A.lCO(d,v)))}j.push(Ad.hJ(x,L.at,C.x,8,8))}if(d.a.c.e)j.push(A.p0q(d))
x=d.a
if(g){w=B.aS(Ay.zB,k,k,k,k,k,k,k,k,k,k,k,k,k)
v=x.c
r=v.b.b
o=B.d(new D.e(r).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
n=B.d(new D.e(r).i("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
m=A.ogU(d)
l=E.bCM(E.k_(B.d(new D.e(r).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,m,k),w,n,o)
w=v}else{w=B.aS(T.Gj,k,k,k,k,k,k,k,k,k,k,k,k,k)
v=x.c
r=v.b.b
o=B.d(new D.e(r).i("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=E.bCM(k,w,B.d(new D.e(r).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),o)
w=v}x.toString
if(w.Q!==M.eb||e){j=B.aM(j,y.l)
if(d.a.c.Q!==M.eb)j.push(d.jZ(new A.lCP(l)))
else{x=h.length
if(x===0)j.push(l)
else j.push(A.p2j(d,x))}return E.nxH(A.aqP(B.h(j,C.k,k,C.b,C.j,16,C.c),k,1040,!0,t),w.ge0())}j=B.aM(j,y.l)
x=h.length
if(x===0)j.push(l)
else j.push(E.ZF(k,B.d(new D.e(d.a.c.b.b).mm(x),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)))
return E.nxH(A.aqP(AS.tv(0,k,C.m,k,C.t,k,L.ho,k,k,k,!1,k,C.w,!1,B.a([new Br.lB(B.h(j,C.k,k,C.b,C.j,16,C.c),k),Bs.Ka(new A.lCR(h,d),h.length,k),Bt.a0Y],u)),k,1040,!1,t),w.ge0())},
p0q(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.ogl(d,U.fB(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.nxN(B.d(new D.e(m.b.b).oQ(U.fB(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),V.axq),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=G.bh(L.L,B.a([m,E.OO(B.d(new D.e(x.b.b).i("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.goP())],w),L.ax,C.x,L.L,8,8,p)
m=new D.e(d.a.c.b.b).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.aF,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mz(o)
q.D(0,r.d)
r=new U.lX(q,u).gag(0)===0?p:s.c
v.push(new E.Dw(V.a26,r,s.a,s.d,s.f,p,!1,p))}return B.h(B.a([x,E.nxz(v,!1,m)],w),C.k,p,C.b,C.j,8,C.c)},
p0H(d,e,f){var x,w,v,u,t,s=null,r=e.a,q=y.N,p=B.bZ([r],q),o=d.a.c
if(o.e)x=U.fB(o.d,q).a.k(0,r)
else{q=o.ax
x=(q==null?s:q.c.a)===r}q=d.a.c
q=q.e?new A.KE(new E.ZC(x,C.n,s,s),s):new A.aW0(q.bS(e.e),36,s)
o=d.a.c
w=B.d(D.az(e.b,o.b.b),s,s,4,s,s,s,s,s,s,s,s,s,s,s,s)
o=o.bR(e.d)
v=d.a.c.b.b
u=v===F.ab?"\u060c ":" \xb7 "
v=B.d(o+u+new D.e(v).fO(e.f),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
r=d.a.c.e?s:A.p0S(d,p,r)
t=E.vj(r,new B.a5(!0,q,s),new A.lp0(d,e),x,f,v,w,s)
r=d.a.c
if(r.e)t=new B.cT(B.J(s,s,x,t,!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s),s)
r=r.b.b
q=e.y?new D.e(r).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(r).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
return E.nVr(t,B.a([new Aj.eo(q,s,new A.lp1(d,p,e),!1,s),new Aj.eo(new D.e(r).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),s,new A.lp2(d,p),!0,s)],y.C))},
ogl(d,e){var x,w,v,u,t=null,s=e.gfd(e)&&J.mI(d.a.c.as.a[6],new A.lnt(e)).cM(0,new A.lnu()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
u=B.aS(s?Au.Lw:A0.de,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new E.a5b(x,new A.lnv(d,e,s),u,!1),new E.a5b(B.d(new D.e(w).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.lnw(d,e),B.aS(Bl.vm,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.a5b(B.d(new D.e(w).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.lnx(d,e),B.aS(B3.nB,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.o)},
p0S(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).i(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===F.ab?"\u060c ":" \xb7 "
u=new D.e(u).i(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.nVk(new A.lpC(t+s+f),A.ogl(d,e),u)},
bsU(d,e,f){var x=0,w=B.ah(y.H),v,u,t
var $async$bsU=B.ai(function(g,h){if(g===1)return B.ae(h,w)
for(;;)switch(x){case 0:u=d.a.c.ax
t=e.k(0,u==null?null:u.c.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.a9(d.bO(),$async$bsU)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.af(v,w)}})
return B.ag($async$bsU,w)},
ohb(d,e){return A.bsU(d,e,new A.lzS(d,e))},
en4(d,e){var x=0,w=B.ah(y.H),v,u,t
var $async$en4=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.mzt(null,new A.lzi(d),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$en4)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.a9(A.bsU(d,e,new A.lzj(d,e,u)),$async$en4)
case 5:case 4:return B.af(null,w)}})
return B.ag($async$en4,w)},
p2j(d,e){return new B.bf(new A.lDu(d,e),null,d.a.c.gfD(),null)},
p1_(d,e){var x=d.a.c,w=new A.lwX(x.c,d)
if(!e)return w.$1(A.p1B(d))
return E.nxG(new A.lws(w),new A.lwt(d),I.evL,new D.e(x.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"))},
ogx(d,e,f,g){return new H.a4(new A.ltW(d,e,f,g),null)},
lun(d){var x=0,w=B.ah(y.H),v,u,t
var $async$lun=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=d.a.c.c.mS()
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.mzt(new A.lvB(d,u),new A.lvC(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lun)
case 2:return B.af(null,w)}})
return B.ag($async$lun,w)},
p1B(d){return new A.ly8(d)},
p8m(d){return new H.a4(new A.ms3(d),null)},
mzt(d,e,f,g,h,i){var x,w,v,u=null
if(B.X(g,C.a2,y.w).w.a.a<600){x=B.ay(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mAj(x,i))
if(v==null)v=C.ay
return E.npd(new A.mAk(e),g,v,u,w,i)}return E.acz(u,new A.mAl(d,h,e,f,i),g,i)},
lLq(d,e,f){var x,w,v,u,t=null,s=E.ZF(t,B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=H.a0(f,0,y.h),w=J.Q(x.a),x=x.b,v=new H.a1(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gG()):B.N(B.a_())
q.push(u.b.$1(u.a<f.length-1))}return B.h(B.a([s,E.bCK(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
p3y(d){var x,w,v,u,t,s,r=null,q="Zeiterfassung",p=d.a.c,o=p.w
p=new D.e(p.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q)
x=y.p
w=B.a([],x)
for(v=0;v<2;++v){u=A9.eY[v]
t=new D.e(d.a.c.b.b)
w.push(new B.M([t.i("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),t.i("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][u.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}s=E.nxM(new A.lRW(d),o.a,p,w)
p=B.d(new D.e(d.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=E.b3F(B.a([d.giP()],x),r,r,p)
return A.aqP(d.jZ(new A.lRX(s,d,o)),r,1136,!0,p)},
ohP(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qR(u.at)
u=d.a.c.b.b
x=new D.e(u).i("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Tn(E.qt(B.aS(Bc.rs,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lLP(d),!1,x,v),x)
w=G.R(B.J(v,v,v,new B.a5(!0,new H.a4(new A.lLQ(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).i("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return G.C(B.a([x,w,E.Tn(E.qt(B.aS(Bd.rr,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lLR(d),!1,u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
p2W(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
a5.toString
a5=E.dr(a5)
if(a5==null)a5=$.dq()
x=a6.c
x.toString
x=E.dr(x)
w=(x==null?$.dq():x).a
x=a6.a.c
v=x.at
u=x.mM(v)
if(u.length===0)return E.bCM(a4,AE.vq,a4,B.d(new D.e(a6.a.c.b.b).i("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))
x=a6.a.c.q2(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nH(v),q=r.length,a5=a5.b.ch,p=w.w,o=y.R,n=w.x,m=0;m<r.length;r.length===q||(0,B.F)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).nG(l)
j=a6.a.c
i=j.b.b
h=i===F.ab?"\u060c ":" \xb7 "
j=new D.e(i).aP(j.hx(v)[B.b9(l)-1])
j=B.a([new B.bS(h+j,a4,a4,C.a3,a4,a4,a4,a4,a4,a4,new B.aH(!0,n,a4,a4,a4,a4,a4,C.aF,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaM(u),g=new B.mm(h,new A.lL5(l));g.B();){f=h.gG().a
e=f[4]
d=a6.a.c.b.b
a0=D.az(f[3],d)
d=new D.e(d).fQ(f[5])
a1=new D.e(a6.a.c.b.b).fQ(f[1])
a2=a6.a.c
a3=a2.b.b===F.ab?"\u060c ":" \xb7 "
i.push(new E.a5a(new B.M(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.M(d+"\u2013"+a1+a3+a2.bR(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.KE(new A.bpf(e,a4),a4),new B.M(new D.e(a6.a.c.b.b).aP(f[1]-f[5]),a4,a5.u(p),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,!1,a4,a4))}s.push(new E.a57(new B.M(a4,new B.bS(k,j,a4,C.a3,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),B.h(i,C.k,a4,C.b,C.j,0,C.c),!1,l,a4))}return E.nV2(s,x,Bu.dI,!0,new A.lL7(a6,v),y.k)},
p3G(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.l6(7,f)
for(x=0;x<7;++x)e[x]=B.V(B.ar(a0),B.au(a0),B.aG(a0)+x,0,0,0,0)
w=d.a.c.hx(a0)
v=y.s
u=B.a([],v)
for(f=H.a0(e,0,f),t=J.Q(f.a),f=f.b,s=new H.a1(t,f);s.B();){r=s.c
r=r>=0?new B.v(f+r,t.gG()):B.N(B.a_())
q=d.a.c.b.b
u.push(new D.e(q).gcv()[B.b9(r.b)-1]+" "+new D.e(q).aP(w[r.a]))}f=d.c
f.toString
f=B.S(f,C.z)
f=f==null?k:f.gS()
f=(f==null?C.y:f).Z(12)
t=d.a.c.b.b
s=new D.e(t).i(j,i,h,g)
t=C.d.aD(u,new D.e(t).i(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===F.ab?F.ch[B.b9(o)-1]:new D.e(u).gcv()[B.b9(o)-1])}u=new D.e(d.a.c.b.b).i(j,i,h,g)
r=B.a([],y.e)
for(q=H.a0(w,0,y.S),n=J.Q(q.a),q=q.b,m=new H.a1(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gG()):B.N(B.a_())
r.push(new N.cH(l.a,l.b/60))}u=B.a([new N.dh(u,r)],y.aa)
r=new D.e(d.a.c.b.b).i(j,i,h,g)
return B.J(k,k,k,new B.a5(!0,E.nV5(v,180*C.i.F(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
lMk(d){var x=0,w=B.ah(y.H),v,u,t
var $async$lMk=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=new B.aq(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.mzt(new A.lMI(u,d),new A.lMJ(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lMk)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.eBM(t,B.d(new D.e(d.a.c.b.b).i("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.af(null,w)}})
return B.ag($async$lMk,w)},
lN3(d){return new A.lNh(d)},
p34(d){return new A.lNq(d)},
lR_(d){var x=0,w=B.ah(y.H),v
var $async$lR_=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.a9(E.acz(null,new A.lRw(d),v,y.y),$async$lR_)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fh(F.bl)}return B.af(null,w)}})
return B.ag($async$lR_,w)},
lK5(d,e,f,g,h,i,j){return new A.lKS(e,f,i,d,h,g,j)},
p3k(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.dr(i)
if(i==null)i=$.dq()
x=y.Y
w=A.lLq(d,new D.e(d.a.c.b.b).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.lQw(d),new A.lQy(d,i.a.fy)],x))
i=d.a.c.b.b
v=new D.e(i).i("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.lK5(d,new D.e(i).i("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gDE(),new A.lQz(j),M.iT,j.a,y.Q)
t=new D.e(i).i("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.lLq(d,v,B.a([u,A.lK5(d,t,new A.lQA(d),new A.lQB(j),Bv.xM,s,y.i),A.lK5(d,new D.e(i).i("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lQC(),new A.lQD(j),F.ic,j.b,y.aV),A.lK5(d,new D.e(i).i("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.lQE(d),new A.lQF(j),Bw.Hd,j.c,y.y)],x))
i=d.a.c.b.b
s=E.ZF(n,B.d(new D.e(i).i(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=y.p
q=B.h(B.a([s,B.O(E.nVg(new A.lQG(d),n,60,5,new A.lQH(j),new D.e(i).i(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),1,t/60),n,n)],u),C.k,n,C.b,C.j,0,C.c)
t=new A.lQQ(P.eC())
p=A.lLq(d,new D.e(d.a.c.b.b).i("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.lOE(d,t),new A.lOF(d,t)],x))
o=A.lLq(d,new D.e(d.a.c.b.b).i("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.lOG(d)],x))
x=B.d(new D.e(d.a.c.b.b).i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.aqP(new H.a4(new A.lOH(w,q,o,r,p,d),n),n,1136,!0,E.b3F(B.a([d.giP()],u),n,n,x))},
nHl(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.y:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===F.ab?"\u060c ":" \xb7 "
return x},
ep2(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).cR(0)+new D.e(d.a.c.b.b).cR(e):new D.e(x.c.b.b).cR(e)},
p6c(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b3F(B.a([E.Tn(E.qt(B.aS(B_.oI,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.giy(),!1,w,x),w),new H.cm(d.giP(),d.z)],y.p),x,x,v)
return A.aqP(d.jZ(new A.m8e(d)),x,1136,!0,v)},
p4N(d,e,f,g){var x,w,v=null,u=new A.lZk(),t=B.d(e.c,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
t=E.ZF(B.d(e.d,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),t)
x=B.d(f.c,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=y.p
x=B.a([u.$2(t,E.ZF(B.d(f.d,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),x))],w)
t=d.x
if(g)x.push(new X.fY(B.a([B.fJ(e.rE(),t,v,v),f.rE()],w),0,24,v))
else x.push(u.$3$level(B.fJ(e.rE(),t,v,v),f.rE(),!1))
return B.h(x,C.k,v,C.b,C.j,0,C.c)},
p5y(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.as.a[7],j=l.jx("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gjg()
v=B.aN(w).l("aX<1>")
u=B.aM(new B.aX(w,new A.m0G(k),v),v.l("ba.E"))
w=d.c
w.toString
w=E.dr(w)
t=(w==null?$.dq():w).a
w=d.c
w.toString
w=E.dr(w)
s=(w==null?$.dq():w).b
r=B.hX(d.a.c.as.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?m:w.gS()
q=(w==null?C.y:w).Z(1)
w=new A.m_Y(d,k,s,x,t)
v=C.i.F(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).i("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.w:t.x
n=y.p
o=G.C(B.a([new A.c90(x,10*v,AV.nO),new G.at(1,C.R,B.d(p.toUpperCase(),AW.mv,m,m,m,m,m,m,m,m,s.at.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=d.a
if(x){v=v.c.b.b
v=D.az(j.b,v)}else v=new D.e(v.c.b.b).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
p=x?t.w:t.x
p=B.a([o,B.d(v,M.jy,m,m,m,m,m,m,m,m,s.r.u(p),m,m,m,m,m)],n)
if(x)p.push(B.d(d.a.c.bR(j.d)+A.nHl(d)+new D.e(d.a.c.b.b).oR(k.a),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))
else{if(r!=null){v=r.a
v=v[1]===F.lw&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
p.push(B.d(new D.e(v.b.b).ln(r,v.bS(r.a[3])),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).i("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}if(x){v=d.a.c.hZ(F.ec)
p.push(O.i_(new A.m0H(d,s),d.a.c.a.f.$0(),v,y.k))}v=B.h(p,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.f.$0())
else{l=p.c.hZ(C.eW)
l=O.i_(new A.m0I(w),d.a.c.a.f.$0(),l,y.k)}return new H.a4(new A.m0J(d,u,new A.m18(x,d,q,u),x,E.b3H(B.h(B.a([v,l],n),C.k,m,C.cF,C.j,8,C.c),!0,AU.lv,m,m,m)),M.ja)},
p5U(d){var x=$.ds(),w=B.V(B.ar(x),B.au(x),B.aG(x)+(1-B.b9(x)),0,0,0,0)
return new H.a4(new A.m3I(d,d.a.c.jl(w),d.a.c.hx(w)),null)},
p5_(d,e,f){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.as.a[7]
p=p==null?r:p.b
x=e.a
w=q.bR(e.d)
v=D.az(e.b,d.a.c.b.b)
q=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.dr(t)
t=B.di(r,r,(t==null?$.dq():t).a.x,r,C.ky,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r)}else t=r
t=B.d(v,r,r,r,r,r,r,r,r,r,t,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=p===x?B.J(r,r,r,I.fth,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(d.a.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cT(B.J(r,r,u,E.vj(r,new B.a5(!0,new A.KE(new E.ZC(u,C.n,r,r),new H.aB("today-plan-lead-"+x,q)),r),new A.lZI(d,e),!1,!1,s,t,p),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new H.aB("plan-"+x,q))},
pcj(d){var x,w=C.A.lJ(C.A.cc(d),B.f4("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.mA(new B.o9(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.mA(new B.o9(C.d.gb4(w)).gai(0))},
nmv(d){var x=0,w=B.ah(y.l),v
var $async$nmv=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9(E.osA(),$async$nmv)
case 3:v=new A.bUB(d,null)
x=1
break
case 1:return B.af(v,w)}})
return B.ag($async$nmv,w)},
nJS(d){return AJ.Ab(new A.mB0(d),C.ae,null,C.ae,y.H)},
c3e:function c3e(d,e,f){this.c=d
this.d=e
this.a=f},
c3x:function c3x(){var _=this
_.e=_.d=$
_.c=_.a=null},
iMM:function iMM(d){this.a=d},
iMN:function iMN(d){this.a=d},
iOP:function iOP(d){this.a=d},
iOQ:function iOQ(d){this.a=d},
iNw:function iNw(d,e){this.a=d
this.b=e},
iNx:function iNx(d,e,f){this.a=d
this.b=e
this.c=f},
iM6:function iM6(d,e){this.a=d
this.b=e},
iM7:function iM7(d,e,f){this.a=d
this.b=e
this.c=f},
iLx:function iLx(d,e){this.a=d
this.b=e},
iN8:function iN8(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iN9:function iN9(d){this.a=d},
iOh:function iOh(d,e,f){this.a=d
this.b=e
this.c=f},
iNV:function iNV(d,e){this.a=d
this.b=e},
iUd:function iUd(d,e){this.a=d
this.b=e},
iTR:function iTR(d,e,f){this.a=d
this.b=e
this.c=f},
iU5:function iU5(){},
iR5:function iR5(d){this.a=d},
iQU:function iQU(d,e){this.a=d
this.b=e},
iQV:function iQV(d){this.a=d},
iQW:function iQW(d,e){this.a=d
this.b=e},
iQX:function iQX(d,e){this.a=d
this.b=e},
iR4:function iR4(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iTy:function iTy(){},
iPt:function iPt(d,e){this.a=d
this.b=e},
iPu:function iPu(d,e){this.a=d
this.b=e},
iQY:function iQY(d,e){this.a=d
this.b=e},
iQZ:function iQZ(d,e){this.a=d
this.b=e},
iR0:function iR0(d,e){this.a=d
this.b=e},
iR1:function iR1(d,e){this.a=d
this.b=e},
iR2:function iR2(d,e){this.a=d
this.b=e},
iR3:function iR3(d){this.a=d},
c0H:function c0H(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
ip8:function ip8(d,e){this.a=d
this.b=e},
ipq:function ipq(d,e){this.a=d
this.b=e},
ipz:function ipz(d,e){this.a=d
this.b=e},
ipw:function ipw(d,e){this.a=d
this.b=e},
ipt:function ipt(d,e){this.a=d
this.b=e},
ipm:function ipm(d,e){this.a=d
this.b=e},
iph:function iph(d,e){this.a=d
this.b=e},
ipn:function ipn(d,e,f){this.a=d
this.b=e
this.c=f},
ipf:function ipf(d){this.a=d},
ipg:function ipg(d,e){this.a=d
this.b=e},
aZK:function aZK(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
esd:function esd(){this.d=$
this.c=this.a=null},
mfn:function mfn(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
mfJ:function mfJ(d,e,f){this.a=d
this.b=e
this.c=f},
mg3:function mg3(d){this.a=d},
meM:function meM(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mec:function mec(d,e){this.a=d
this.b=e},
med:function med(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
ks7:function ks7(d){this.a=d},
lG1:function lG1(d){this.a=d},
lG_:function lG_(d){this.a=d},
lFN:function lFN(d){this.a=d},
lFy:function lFy(d){this.a=d},
lFj:function lFj(d){this.a=d},
lEH:function lEH(d){this.a=d},
lEG:function lEG(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lEE:function lEE(){},
lEC:function lEC(d,e){this.a=d
this.b=e},
lDR:function lDR(d,e){this.a=d
this.b=e},
lEF:function lEF(d){this.a=d},
lyu:function lyu(d){this.a=d},
lA8:function lA8(){},
lxO:function lxO(d){this.a=d},
lyE:function lyE(d){this.a=d},
lBF:function lBF(){},
lBJ:function lBJ(d){this.a=d},
lCJ:function lCJ(d){this.a=d},
lBj:function lBj(d){this.a=d},
lCK:function lCK(d){this.a=d},
lCL:function lCL(d){this.a=d},
lBh:function lBh(){},
lCM:function lCM(d,e){this.a=d
this.b=e},
lBg:function lBg(d){this.a=d},
lCN:function lCN(d,e){this.a=d
this.b=e},
lBf:function lBf(d){this.a=d},
lCO:function lCO(d,e){this.a=d
this.b=e},
lBe:function lBe(d){this.a=d},
lCP:function lCP(d){this.a=d},
lCR:function lCR(d,e){this.a=d
this.b=e},
lp0:function lp0(d,e){this.a=d
this.b=e},
lp1:function lp1(d,e,f){this.a=d
this.b=e
this.c=f},
loD:function loD(d,e,f){this.a=d
this.b=e
this.c=f},
lp2:function lp2(d,e){this.a=d
this.b=e},
lnt:function lnt(d){this.a=d},
lnu:function lnu(){},
lnv:function lnv(d,e,f){this.a=d
this.b=e
this.c=f},
ln8:function ln8(d,e,f){this.a=d
this.b=e
this.c=f},
lnw:function lnw(d,e){this.a=d
this.b=e},
lnx:function lnx(d,e){this.a=d
this.b=e},
lpC:function lpC(d){this.a=d},
lzS:function lzS(d,e){this.a=d
this.b=e},
lzG:function lzG(d,e){this.a=d
this.b=e},
lzi:function lzi(d){this.a=d},
lz7:function lz7(d,e){this.a=d
this.b=e},
lzj:function lzj(d,e,f){this.a=d
this.b=e
this.c=f},
lDu:function lDu(d,e){this.a=d
this.b=e},
lDl:function lDl(d){this.a=d},
lDm:function lDm(d){this.a=d},
lwX:function lwX(d,e){this.a=d
this.b=e},
lws:function lws(d){this.a=d},
lwt:function lwt(d){this.a=d},
lw_:function lw_(d){this.a=d},
ltW:function ltW(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lsY:function lsY(d){this.a=d},
lra:function lra(d){this.a=d},
lsZ:function lsZ(d){this.a=d},
lr9:function lr9(d){this.a=d},
lt_:function lt_(d){this.a=d},
lr8:function lr8(d){this.a=d},
lt0:function lt0(d){this.a=d},
lr7:function lr7(d){this.a=d},
lt1:function lt1(d){this.a=d},
lr6:function lr6(d){this.a=d},
lt2:function lt2(d){this.a=d},
lr5:function lr5(d){this.a=d},
lt4:function lt4(d){this.a=d},
lr4:function lr4(d){this.a=d},
ly8:function ly8(d){this.a=d},
lvC:function lvC(d,e){this.a=d
this.b=e},
lvd:function lvd(d,e){this.a=d
this.b=e},
luJ:function luJ(d,e){this.a=d
this.b=e},
luy:function luy(d,e){this.a=d
this.b=e},
lvB:function lvB(d,e){this.a=d
this.b=e},
lve:function lve(d,e){this.a=d
this.b=e},
lvf:function lvf(d,e,f){this.a=d
this.b=e
this.c=f},
luK:function luK(d){this.a=d},
ms3:function ms3(d){this.a=d},
bmn:function bmn(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
mAk:function mAk(d){this.a=d},
mAj:function mAj(d,e){this.a=d
this.b=e},
mAl:function mAl(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mzN:function mzN(d,e){this.a=d
this.b=e},
mzO:function mzO(d){this.a=d},
lRW:function lRW(d){this.a=d},
lRX:function lRX(d,e,f){this.a=d
this.b=e
this.c=f},
lRE:function lRE(d,e,f){this.a=d
this.b=e
this.c=f},
lLP:function lLP(d){this.a=d},
lLQ:function lLQ(d,e){this.a=d
this.b=e},
lLR:function lLR(d){this.a=d},
lL7:function lL7(d,e){this.a=d
this.b=e},
lL5:function lL5(d){this.a=d},
lNh:function lNh(d){this.a=d},
lMJ:function lMJ(d,e){this.a=d
this.b=e},
lMI:function lMI(d,e){this.a=d
this.b=e},
lMv:function lMv(d,e){this.a=d
this.b=e},
lNq:function lNq(d){this.a=d},
lRw:function lRw(d){this.a=d},
lRa:function lRa(d){this.a=d},
lRb:function lRb(d){this.a=d},
lKS:function lKS(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lKB:function lKB(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lKm:function lKm(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lKb:function lKb(d,e){this.a=d
this.b=e},
lKl:function lKl(d,e,f){this.a=d
this.b=e
this.c=f},
lKc:function lKc(d,e){this.a=d
this.b=e},
lQw:function lQw(d){this.a=d},
lQy:function lQy(d,e){this.a=d
this.b=e},
lQz:function lQz(d){this.a=d},
lOf:function lOf(d,e){this.a=d
this.b=e},
lQA:function lQA(d){this.a=d},
lQB:function lQB(d){this.a=d},
lOd:function lOd(d,e){this.a=d
this.b=e},
lQC:function lQC(){},
lQD:function lQD(d){this.a=d},
lOc:function lOc(d,e){this.a=d
this.b=e},
lQE:function lQE(d){this.a=d},
lQF:function lQF(d){this.a=d},
lOb:function lOb(d,e){this.a=d
this.b=e},
lQG:function lQG(d){this.a=d},
lQH:function lQH(d){this.a=d},
lOa:function lOa(d,e){this.a=d
this.b=e},
lQQ:function lQQ(d){this.a=d},
lOE:function lOE(d,e){this.a=d
this.b=e},
lOF:function lOF(d,e){this.a=d
this.b=e},
lOG:function lOG(d){this.a=d},
lOH:function lOH(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aY5:function aY5(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
ccT:function ccT(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jRt:function jRt(d){this.a=d},
jRk:function jRk(d,e){this.a=d
this.b=e},
aWO:function aWO(d,e){this.c=d
this.a=e},
c40:function c40(){this.d=$
this.c=this.a=null},
iXp:function iXp(d){this.a=d},
iX1:function iX1(d){this.a=d},
iWx:function iWx(d,e){this.a=d
this.b=e},
iX2:function iX2(d){this.a=d},
iWw:function iWw(d,e){this.a=d
this.b=e},
iX3:function iX3(d){this.a=d},
iWv:function iWv(d,e){this.a=d
this.b=e},
m8e:function m8e(d){this.a=d},
m7a:function m7a(d){this.a=d},
m6w:function m6w(d,e){this.a=d
this.b=e},
m52:function m52(d){this.a=d},
m51:function m51(d){this.a=d},
m6x:function m6x(d,e){this.a=d
this.b=e},
m5_:function m5_(){},
m50:function m50(d){this.a=d},
m6y:function m6y(d){this.a=d},
m6z:function m6z(d,e){this.a=d
this.b=e},
m6A:function m6A(d){this.a=d},
m4Y:function m4Y(d){this.a=d},
m6B:function m6B(d){this.a=d},
m6C:function m6C(d,e){this.a=d
this.b=e},
m4X:function m4X(d,e){this.a=d
this.b=e},
m6D:function m6D(d,e){this.a=d
this.b=e},
m6F:function m6F(d,e){this.a=d
this.b=e},
m4V:function m4V(d){this.a=d},
m4W:function m4W(d,e){this.a=d
this.b=e},
m7B:function m7B(){},
lZk:function lZk(){},
m0G:function m0G(d){this.a=d},
m18:function m18(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m1K:function m1K(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m1i:function m1i(d){this.a=d},
m1j:function m1j(d){this.a=d},
m_Y:function m_Y(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m0H:function m0H(d,e){this.a=d
this.b=e},
m0I:function m0I(d){this.a=d},
m0J:function m0J(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m3I:function m3I(d,e,f){this.a=d
this.b=e
this.c=f},
m3y:function m3y(d){this.a=d},
m3z:function m3z(d){this.a=d},
lZI:function lZI(d,e){this.a=d
this.b=e},
KE:function KE(d,e){this.c=d
this.a=e},
bpf:function bpf(d,e){this.c=d
this.a=e},
jYj:function jYj(d){this.a=d},
c90:function c90(d,e,f){this.c=d
this.d=e
this.a=f},
clv:function clv(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
Xt:function Xt(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
duL:function duL(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
iFf:function iFf(){},
duz:function duz(d,e,f){this.c=d
this.d=e
this.a=f},
iEv:function iEv(d,e,f){this.a=d
this.b=e
this.c=f},
bup:function bup(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
mo0:function mo0(){},
mnI:function mnI(d){this.a=d},
mng:function mng(d){this.a=d},
mnh:function mnh(d){this.a=d},
mnj:function mnj(d){this.a=d},
moG:function moG(d,e){this.a=d
this.b=e},
mmj:function mmj(d){this.a=d},
mlQ:function mlQ(d){this.a=d},
mlU:function mlU(d){this.a=d},
mlT:function mlT(d){this.a=d},
mlV:function mlV(d){this.a=d},
mlS:function mlS(d){this.a=d},
ehk:function ehk(d){this.a=d},
aW0:function aW0(d,e,f){this.d=d
this.e=e
this.a=f},
bUB:function bUB(d,e){this.c=d
this.a=e},
ehc:function ehc(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
l_j:function l_j(d){this.a=d},
l_k:function l_k(d){this.a=d},
l_l:function l_l(d){this.a=d},
l_h:function l_h(d){this.a=d},
l_i:function l_i(d){this.a=d},
l_g:function l_g(d,e){this.a=d
this.b=e},
l_f:function l_f(d){this.a=d},
l_e:function l_e(d){this.a=d},
mB0:function mB0(d){this.a=d},
cq5:function cq5(d,e){this.c=d
this.a=e},
aqP(d,e,f,g,h){return new E.OQ(d,h,e,g,f,null)},
nxK(d,e,f,g,h,i,j){return new E.Tl(g,i,j,d,h,!0,e,null,null,f,null)}},I,E,V,AD,AE,AF,AG,AH,W,AI,A7,AJ,D,AK,O,M,AL,AM,A1,P,AN,AO,R,F,AP,AQ,AR,A8,AS,Q,A9,A2,AT,Aa,X,AU,AV,AW,Ab,AX,N,AY,AZ,Y,S,Ac,B_,B0,B1,B2,Ad,Ae,B3,K,B4,B5,B6,B7,Af,Ag,Ah,B8,B9,Ai,Ba,Bb,Bc,Bd,Be,Bf,Bg,Bh,G,Z,L,Bi,Bj,Bk,Bl,Aj,Bm,Bn,Bo,Bp,Bq,A3,Ak,A4,Br,Bs,Al,Bt,Bu,Bv,Bw,Bx
J=c[1]
B=c[0]
C=c[2]
Am=c[1025]
A_=c[135]
An=c[972]
Ao=c[973]
Ap=c[974]
Aq=c[915]
H=c[354]
A5=c[301]
Ar=c[371]
As=c[982]
At=c[991]
T=c[988]
Au=c[994]
Av=c[1026]
Aw=c[987]
Ax=c[389]
Ay=c[993]
Az=c[979]
A6=c[364]
AA=c[902]
A0=c[565]
U=c[353]
AB=c[1002]
AC=c[725]
A=a.updateHolder(c[38],A)
I=c[1023]
E=c[64]
V=c[641]
AD=c[985]
AE=c[996]
AF=c[117]
AG=c[1019]
AH=c[941]
W=c[400]
AI=c[681]
A7=c[556]
AJ=c[341]
D=c[237]
AK=c[186]
O=c[233]
M=c[899]
AL=c[345]
AM=c[370]
A1=c[275]
P=c[192]
AN=c[433]
AO=c[218]
R=c[315]
F=c[896]
AP=c[490]
AQ=c[555]
AR=c[337]
A8=c[437]
AS=c[346]
Q=c[217]
A9=c[906]
A2=c[284]
AT=c[904]
Aa=c[180]
X=c[209]
AU=c[937]
AV=c[934]
AW=c[935]
Ab=c[936]
AX=c[621]
N=c[330]
AY=c[911]
AZ=c[174]
Y=c[314]
S=c[365]
Ac=c[250]
B_=c[933]
B0=c[909]
B1=c[967]
B2=c[961]
Ad=c[305]
Ae=c[254]
B3=c[814]
K=c[357]
B4=c[925]
B5=c[342]
B6=c[224]
B7=c[318]
Af=c[900]
Ag=c[901]
Ah=c[313]
B8=c[643]
B9=c[219]
Ai=c[223]
Ba=c[269]
Bb=c[230]
Bc=c[929]
Bd=c[930]
Be=c[1005]
Bf=c[202]
Bg=c[920]
Bh=c[921]
G=c[351]
Z=c[971]
L=c[369]
Bi=c[946]
Bj=c[938]
Bk=c[948]
Bl=c[954]
Aj=c[266]
Bm=c[155]
Bn=c[944]
Bo=c[1024]
Bp=c[877]
Bq=c[957]
A3=c[958]
Ak=c[960]
A4=c[959]
Br=c[215]
Bs=c[165]
Al=c[125]
Bt=c[962]
Bu=c[586]
Bv=c[963]
Bw=c[964]
Bx=c[176]
A.cHc.prototype={
h(d){var x,w=this,v=null,u=E.dr(d)
u=E.yy(B.a([null,(u==null?$.dq():u).x2],y.L))
x=w.w
return N.bF(v,!1,new A.f5z(w),x,v,!0,v,!1,v,v,!1,v,!0,C.r,!1,u,v,v,new A.f5A(w,w.x),v,K.hZ,x,v,v,v,v,v,v)}}
A.cGo.prototype={
h(d){var x=this,w=null,v=E.dr(d)
v=E.yy(B.a([null,(v==null?$.dq():v).x2],y.L))
return N.bF(w,!1,new A.f36(x),x.w,w,!0,w,!1,w,w,!1,w,!0,C.r,!1,v,w,w,new A.f37(x,x.x),w,K.ad,!1,w,w,w,w,w,w)}}
A.bty.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.dr(d)
if(h==null)h=$.dq()
x=h.a
w=j.c
v=new A5.w(B.a([j.x,h.x2],y.L),w)
u=w.k(0,C.I)
t=w.k(0,C.T)
s=v.gO()
if(s==null)s=x.w.C(0)
r=N.jh(E.nc(d,v.gis()).a,!1,K.ac)
q=N.mC(E.nc(d,v.gis()).a,!1,K.ac)
p=E.Is(v,1/0,1/0,56)
w=E.v7(v,w,s,t?B.dK(x.w.C(0.05),s):s)
o=v.W(d.q(y.I).w)
if(o==null){o=d.q(y.x)==null?0:16
o=new B.K(o,8,o,8)}n=y.p
m=B.a([],n)
if(u)l=x.y
else{l=v.gP()
if(l==null)l=x.w}l=h.b.x.u(l)
k=v.gH()
l=k==null?l:l.I(k)
n=B.a([G.bo(j.d,i,i,i,i,l,i,i,i)],n)
m.push(G.R(B.h(n,C.v,i,C.b,C.f,0,C.c),1))
m.push(AM.aY)
m.push(j.w)
return Ac.l0(i,G.C(m,C.h,i,C.b,C.j,0,i,i),w,p,q,i,r,i,i,i,i,o,i,i,i)}}
A.c3e.prototype={
p(){return new A.c3x()}}
A.c3x.prototype={
geo(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.az(x.ax.c.b,w)
v=this.d=new G.cA(new B.dH(w,C.cM,C.bH),$.a6())}return v},
gj1(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.az(x.ax.c.c,w)
v=this.e=new G.cA(new B.dH(w,C.cM,C.bH),$.a6())}return v},
m(){var x=this.geo(),w=$.a6()
x.k1$=w
x.id$=0
x=this.gj1()
x.k1$=w
x.id$=0
this.R()},
cmU(){var x,w=this,v=null,u=w.a
if(u.c.a.c.oM(u.d).length===0)return E.bCM(v,Az.xx,v,B.d(new D.e(w.a.c.a.c.b.b).i("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.dr(u)
if(x==null)x=$.dq()
u=w.a
return new O.rd(u.c.a.c,u.d,new A.iMM(x),new A.iMN(w),M.lO,v)},
cn_(){return new B6.rk(new A.iOP(this),new A.iOQ(this),null)},
ci(){var x=0,w=B.ah(y.H),v=this
var $async$ci=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.a.c.bO(),$async$ci)
case 2:if(e&&v.c!=null)v.a.c.a.c.cY(null)
return B.af(null,w)}})
return B.ag($async$ci,w)},
di(d){return this.cRM(d)},
kC(){return this.di(null)},
cRM(d){var x=0,w=B.ah(y.H),v,u=this,t
var $async$di=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9(u.a.c.bO(),$async$di)
case 3:if(!f||u.c==null){x=1
break}t=u.a
if(d==null)t.c.a.c.cY(null)
else{t=t.c.a.c
t.c.d=B.bZ([d],y.N)
t.cY(null)}case 1:return B.af(v,w)}})
return B.ag($async$di,w)},
cmW(d,e,f){var x,w,v,u,t=this,s=null,r=B.a([],y.p),q=d.r
if(q==null){q=t.c
q.toString
q=E.dr(q)
if(q==null)q=$.dq()
x=t.c
x.toString
x=E.dr(x)
x=E.hF(x==null?$.dq():x,A7.as,s,s,s,s,s)
w=t.c
w.toString
w=E.dr(w)
if(w==null)w=$.dq()
v=t.c
v.toString
v=E.dr(v)
v=(v==null?$.dq():v).d.b
if(v==null)v=1
v=E.It(x.a,s,w.a.r,v)
x=d.c
w=D.m3(x.a[0])===F.dX?Af.eO:Ag.f8
u=t.c
u.toString
u=E.dr(u)
r.push(new B7.kK(1.3333333333333333,new B.aj(new G.bn(q.a.e,s,s,s,v),C.S,B.O(B.aS(w,s,s,(u==null?$.dq():u).a.x,s,s,s,s,s,s,s,20,s,s),s,s),s),s))
q=x}else{x=d.c
r.push(E.nVj(1.3333333333333333,q,D.az(x,t.a.c.a.c.b.b)))
q=x}x=d.w
w=x<1
if(w)r.push(I.cko)
v=t.a.c.a.c.b.b
q=B.d(D.az(q,v),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
if(w)x=new D.e(v).pC(x)
else{x=new D.e(v).jS(d.d)
v=t.a.c.a.c
u=v.b.b===F.ab?"\u060c ":" \xb7 "
v=x+u+v.bS(d.e)
x=v}x=B.d(x,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
v=w?E.qt(AA.nb,s,new A.iNw(t,d),!1,new D.e(t.a.c.a.c.b.b).i("Cancel upload","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0641\u0639","\u30a2\u30c3\u30d7\u30ed\u30fc\u30c9\u3092\u4e2d\u6b62","Hochladen abbrechen"),s):s
w=w?s:new A.iNx(t,e,d)
return E.vj(s,new B.a5(!0,new B.u(64,s,new B.ac(C.H,s,C.a_,C.m,r,s),s),s),w,!1,!f,x,q,v)},
cmT(d,e){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a.c.a.c.p_(d.a),l=B.a([],y.J)
for(x=m.length,w=0;w<m.length;m.length===x||(0,B.F)(m),++w){v=m[w]
if(!(v.w<1))l.push(v)}x=B.d(new D.e(o.a.c.a.c.b.b).i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
u=y.p
t=B.a([],u)
for(s=H.a0(m,0,y.u),r=J.Q(s.a),s=s.b,q=new H.a1(r,s);q.B();){p=q.c
p=p>=0?new B.v(s+p,r.gG()):B.N(B.a_())
t.push(o.cmW(p.b,l,p.a===m.length-1))}return E.nxB(B.h(B.a([B.h(t,C.k,n,C.b,C.j,0,C.c),new O.qw(new A.iM6(o,d),new A.iM7(o,e,d),n)],u),C.k,n,C.b,C.j,8,C.c),!0,n,n,x,n,!1)},
cmV(d){var x=this.a.c.a.c.a.f.$0()
return new H.a4(new A.iN8(this,d,x,this.a.c.a.c.pA(d.a,x)),null)},
cmZ(d,e){var x=this.c
x.toString
return E.acz(null,new A.iOh(this,d,e),x,y.H)},
cmY(d){var x,w,v=this,u=null,t=v.a.c.a.c.jW(d.a)
if(t==null||v.c==null)return
x=v.a.c.gej()
w=v.c
w.toString
x=$.aF.CW$.x.v(0,x.c)
if(x==null)x=w
w=v.a.c.a.c.b.b
E.eBM(x,B.d(new D.e(w).pl(D.az(d.c,w)),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(new D.e(v.a.c.a.c.b.b).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.iNV(v,t))},
h(d){return new B.bf(new A.iUd(this,d),null,this.a.c.a.c,null)}}
A.c0H.prototype={
h(d){var x,w,v,u=this,t=null,s=E.dr(d)
if(s==null)s=$.dq()
x=u.c.fQ(u.e)
w=new A.ip8(u,d)
v=u.d
return new Al.QT(v,x,w,E.vj(t,t,w,!1,!1,t,B.d(v,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B.d(x,t,t,t,t,t,t,t,t,t,s.b.ch.u(s.a.w),t,t,t,t,t)),t)}}
A.aZK.prototype={
p(){return new A.esd()},
k0(d){return this.f.$1(d)}}
A.esd.prototype={
gdZ(){var x=this.d
return x===$?this.d=Ah.mP(this.a.e):x},
m(){var x=this.gdZ(),w=x.c
w.k1$=$.a6()
w.id$=0
x.cL()
this.R()},
h(d){var x,w,v,u,t,s=this,r=s.a,q=r.c,p=q.b.b,o=r.d
r=y.w
x=B.X(d,C.a2,r).w.a.a<600
w=B.X(d,C.a2,r).w.a.a
v=x?w:Math.min(w-80,720)
r=Ai.n8(d,330,80,720)
u=E.dr(d)
if(u==null)u=$.dq()
t=s.gdZ()
return new Q.tU(t,s.a.d.length,new B.bf(new A.mfn(s,o,x,v,new D.e(p),r*3/4,u,q),null,t,null),null)}}
A.bmn.prototype={
h(d){var x,w,v,u,t,s,r,q,p=null,o=E.dr(d)
if(o==null)o=$.dq()
x=o.a
w=o.d
v=w.a.h9(A7.as)
u=this.c
t=u?0:-48
s=this.d
r=s?0:-48
q=x.r.C(0.7)
w=w.b
if(w==null)w=1
t=B.dN(r,new B.aj(new G.bn(x.c,p,p,p,new A_.pV(B.fq(new B.ao(v,v)),new B.aw(q,w,C.N,-1))),C.S,p,p),p,p,0,0,t,p)
w=u?4:0
return B.eg(new B.ac(C.M,p,C.a_,C.D,B.a([t,new B.n(new B.K(0,w,0,s?4:0),this.e,p)],y.p),p),C.m,p)}}
A.aY5.prototype={
p(){return new A.ccT(this.$ti.l("ccT<1>"))}}
A.ccT.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nVm(t,w.e,new A.jRt(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aWO.prototype={
p(){return new A.c40()}}
A.c40.prototype={
gc9(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.at
w=$.ds()
v=O.uH(x.j(0,B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0))?w:u.a.c.at)
u.d!==$&&B.aL()
u.d=v
t=v}return t},
m(){var x=this.gc9()
x.k1$=$.a6()
x.id$=0
this.R()},
h(d){return new B.bf(new A.iXp(this),null,this.gc9(),null)}}
A.KE.prototype={
h(d){return B.b8(B.O(B.bu(this.c,Bq.LB),null,null),24,null)}}
A.bpf.prototype={
h(d){var x=null,w=E.dr(d),v=(w==null?$.dq():w).a,u=C.q.a5(C.d.ec(F.bi,new A.jYj(this)),3)
A:{if(0===u){w=v.as
break A}if(1===u){w=v.ay
break A}w=v.CW
break A}return B.b8(new B.aj(new G.bn(w,x,x,x,new A_.pV(C.nU,new B.aw(v.r,1,C.N,-1))),C.S,x,x),14,x)}}
A.c90.prototype={
h(d){var x,w,v,u=null,t=E.dr(d),s=(t==null?$.dq():t).a
if(N.bW(d)!==K.ac)t=C.ae
else{t=E.dr(d)
t=N.jh((t==null?$.dq():t).Q.b,!1,K.ac)}x=this.d
w=this.c
v=w?s.as:s.e
return Ac.l0(u,u,u,u,C.aK,new B.am(v,u,A2.e_(w?s.ax:s.r,-1,C.N,1),u,u,u,u,C.V),t,u,x,u,u,u,u,u,x)}}
A.clv.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.dr(d)
if(q==null)q=$.dq()
x=q.b
w=s.d
v=s.e
u=q.a.x
t=y.p
return E.b3H(B.h(B.a([G.C(B.a([B.aS(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new G.at(1,C.R,B.d(w.toUpperCase(),r,r,r,r,r,r,r,r,r,x.at.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.d.de(A6.a7),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),!1,r,s.f,w+", "+v,r)}}
A.Xt.prototype={
y_(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=H.a0(x,0,y.h),v=J.Q(w.a),w=w.b,u=new H.a1(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gG()):B.N(B.a_())
r.push(t.b.$1(t.a<x.length-1))}return E.bCK(r,null,s)},
rE(){return this.y_(!0)},
h(d){var x=null,w=B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return B.h(B.a([E.ZF(B.d(this.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),w),this.y_(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.duL.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.dr(a9)
if(a8==null)a8=$.dq()
x=a8.a
w=$.ds()
v=B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0)
u=this.d
t=C.d.aO(u,0,new A.iFf())
s=t<=0?60:C.i.a3(N.Vg(1,!0,t/60,0,0,2).d*60)
r=this.c
q=a8.b
p=x.x
o=B.d(r.aP(s),a7,a7,a7,a7,a7,a7,a7,a7,a7,q.ch.u(p),a7,a7,a7,a7,a7)
n=y.p
m=B.a([],n)
for(u=H.a0(u,0,y.S),l=J.Q(u.a),u=u.b,k=new H.a1(l,u),j=y.O,q=q.at,i=this.e,h=x.w,g=r.a===F.ab,f=w.a,e=w.b,w=w.c;k.B();){d=k.c
d=d>=0?new B.v(u+d,l.gG()):B.N(B.a_())
a0=d.a
a1=d.b
d=B.V(B.ar(v),B.au(v),B.aG(v)+a0,0,0,0,0)
d=r.gcv()[B.b9(d)-1]
a2=r.aP(a1)
a3=""+a0
a4=B.V(B.ar(v),B.au(v),B.aG(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.V(B.ar(v),B.au(v),B.aG(v)+a0,0,0,0,0)
a5=(g?F.ch[B.b9(a5)-1]:r.gcv()[B.b9(a5)-1])[0]}else{a5=B.V(B.ar(v),B.au(v),B.aG(v)+a0,0,0,0,0)
a5=g?F.ch[B.b9(a5)-1]:r.gcv()[B.b9(a5)-1]}a6=B.V(B.ar(v),B.au(v),B.aG(v)+a0,0,0,0,0)
a3=B.h(B.a([new G.bt(1,C.aa,new A.duz(a1/s,a4,new H.aB("today-day-slot-"+a3,j)),a7),new B.M(a5,a7,q.ze(a6.a===f&&a6.b===e&&a6.c===w?h:p,0),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new H.aB("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new G.bt(1,C.aa,new B.dl(new B.fP(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.b3H(B.h(B.a([o,G.R(G.C(m,C.k,A3.B3,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),!1,M.jb,a7,a7,a7)}}
A.duz.prototype={
h(d){var x=null,w=E.dr(d),v=(w==null?$.dq():w).a
return B.O(new B.u(14,x,new H.a4(new A.iEv(this,v,this.d?AZ.t5(v.cx,B.a([v.e],y.Z),3.1):v.as),x),x),x,x)}}
A.bup.prototype={
gej(){var x=this.d
return x===$?this.d=AK.Ae(new A.mo0()):x},
m(){var x=this.e
x.k1$=$.a6()
x.id$=0
this.R()},
bO(){var x=0,w=B.ah(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$bO=B.ai(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.ax
if((p==null?null:p.ghW())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.a9(E.acz(null,new A.mnI(r),p,y.y),$async$bO)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jE()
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
case 5:case 1:return B.af(v,w)
case 2:return B.ae(t.at(-1),w)}})
return B.ag($async$bO,w)},
bq(d){return this.bpn(d)},
bpn(d){var x=0,w=B.ah(y.H),v,u=this,t
var $async$bq=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9(u.bO(),$async$bq)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.ax!=null?4:5
break
case 4:t.cY(null)
x=6
return B.a9($.aF.gpW(),$async$bq)
case 6:case 5:if(u.c!=null)u.a.c.fh(d)
case 1:return B.af(v,w)}})
return B.ag($async$bq,w)},
d3(d){return this.cNG(d)},
cNG(d){var x=0,w=B.ah(y.H),v=this,u,t
var $async$d3=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=v.a.c.ax
u=u==null?null:u.c.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.a9(v.bO(),$async$d3)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.cY(d)
return B.af(null,w)}})
return B.ag($async$d3,w)},
ht(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===F.d_){v=v.ax
v=(v==null?w:v.ghW())===!0&&x.a.c.jE()}else v=u
else v=u
else v=u
if(v){AO.wV()
v=x.gej()
u=x.c
u.toString
v=$.aF.CW$.x.v(0,v.c)
if(v==null)v=u
E.eBM(v,B.d(new D.e(x.a.c.b.b).i("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
ek(){var x=0,w=B.ah(y.H),v=this,u
var $async$ek=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.bq(F.bl),$async$ek)
case 2:if(v.c!=null&&v.a.c.r===F.bl){u=v.a.c
u.fh(F.bl)
u.cy=0
u.V()}return B.af(null,w)}})
return B.ag($async$ek,w)},
ii(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.cy!=null)return
x=q.c
x.toString
o=new D.e(o.b.b).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.c)
for(v=0;v<4;++v){u=F.bJ[v]
t=new D.e(q.a.c.b.b)
w.push(new R.c0([t.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],p,p,new A.moG(q,u),p,C.ap,p,!0,p))}w.push(new R.c0(new D.e(q.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,A.lN3(q),p,C.ap,p,!0,p))
w.push(new R.c0(new D.e(q.a.c.b.b).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,q.giy(),p,C.ap,p,!0,p))
t=q.a.c
if(t.ax!=null){t=new D.e(t.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.eC()
w.push(new R.c0(t,p,p,q.gir(),p,C.ap,A1.iI(s,new B.cI(C.cV,!P.eC(),!1,!1,r,C.aP),!0),!0,p))}E.ox4(w,x,o)},
giP(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.X(r,C.a2,y.w).w
x=u.glf()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).i(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Tn(E.qt(B.aS(A0.hl,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,r,t),r)}else{r=new D.e(w.c.b.b).i(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.eC()
v=r+"  "+A1.iI(w,new B.cI(C.fl,!P.eC(),!1,!1,v,C.aP),!0)
v=E.Tn(E.qt(B.aS(AT.rp,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,v,t),v)
r=v}return r},
jZ(d){var x,w,v,u,t=null,s=this.a.c
switch(s.Q.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).i("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).i("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.nxL(E.k_(B.d(N.T(v).gi2(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Bj.vs,!1,t,s.ge0(),t),V.axn,x,w)
s=w
break
case 0:s=new D.e(s.b.b).i("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.ckn)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bf(new A.mmj(this),null,this.a.c,null)}}
A.ehk.prototype={
h(d){var x,w=null,v=E.dr(d)
if(v==null)v=$.dq()
x=v.a
return B.J(w,w,w,new B.n(AG.a7E,G.C(B.a([B.b8(new B.aj(new G.bn(x.as,w,w,w,I.bbk),C.S,B.O(B.aS(Bh.rq,w,w,x.at,w,w,w,w,w,w,w,14,w,w),w,w),w),24,w),AN.aD,new G.at(1,C.R,B.d("STINT",w,w,w,w,w,w,w,w,w,v.b.d,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,0,w,w),w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aW0.prototype={
h(d){return new B.a5(!0,E.nxy(A.pcj(this.d),null,this.e,null),null)}}
A.bUB.prototype={
p(){return new A.ehc(new B.aq(null,y.t))}}
A.ehc.prototype={
gfC(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pf()
w=O.v_(x,v.a.c,$.oCP())
w.dt()
v.d!==$&&B.aL()
v.d=w
u=w}return u},
m(){this.gfC().m()
this.R()},
h(d){return new B.bf(new A.l_j(this),null,this.gfC().b,null)}}
A.cq5.prototype={
p(){var x=null,w=y.z
return new A.bup(new G.cA(L.bx,$.a6()),new B.aq(x,y.r),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w))}}
var z=a.updateTypes(["~(f5)","a5a(y)","LD(c)","y(by)","~()","b4<~>()","eH(c,B)","bty(c,W<Z>,b?)","a4()","c3(c,b,hs)","ko<a8?>(c,b?)","b4<~>([l?])","~(er)","b3U(c,~(~()))","~(eB?)","Dw(c)","~(fN)","LD(c,b?)","JU(c,B)","aqN(c,+comment,opensDay,position(+at,id,person,status,task,text(aZ,l,l,e7?,l,+(l,l,l,l)),y,jg))","a4(c,b?)","kq<l>(c,B)","ZE<~>(b(c))","OQ(c)","bb(c,cA,~()?)","b4<~>(ep)","b3K()","bmn(c,x)","b3L(c,y)","b3V(c,ck)","b3I(c)","M(c,by,cG<by>)","b(c,ck)","u(c,cx)","ew(c,b?)","~(e0)","~(e2)","~(W<dA>)","~(U<dA>)","hE(c,b?)","~(~(f5))","ew(c,B)","ew(c)","aqI(c,B)","aWO(c)","Tj(l,l)","~(eY)","l(ef)","~(ef)","l(t,fp)","l(by)","b(c,by,W<Z>)","Xt(c,ib<aZ>)","~(c0)","b4<~>(by)","aZK(c)","a5e(b)","aqD(c,b?)","ZH(dF)","fj(c)"])
A.f5A.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.f5z.prototype={
$3(d,e,f){var x=null
return A.ois(x,new E.bD5(e,x,x),x,e,x,x,this.a.d)},
$S:z+7}
A.f37.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.f36.prototype={
$3(d,e,f){var x=null,w=this.a
return A.ois(x,new E.ZC(w.w,e,x,x),x,e,x,x,w.d)},
$S:z+7}
A.iMM.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,w.b.at.u(w.a.x),C.a1,x,x,x,x)},
$S:62}
A.iMN.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.az(t[5],u)
x=t[2]
w=x==="maya"?K.ck:K.fc
x=v.bS(x)
v=t[0]
return E.oIP(null,e.c,x,w,t[3],u,v)},
$S:z+19}
A.iOP.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mh(x.d,d)},
$S:1}
A.iOQ.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return G.C(B.a([G.R(E.OR(!1,e,!0,x,x,x,x,x,x,new D.e(t).i(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,new D.e(t).i(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.qt(AH.qq,x,f,!1,new D.e(t).i("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cw,x,C.b,C.j,8,x,x)},
$S:z+24}
A.iNw.prototype={
$0(){return this.a.a.c.a.c.jW(this.b.a)},
$S:0}
A.iNx.prototype={
$0(){var x=this.b
return this.a.cmZ(x,C.d.dU(x,this.c))},
$S:0}
A.iM6.prototype={
$1(d){return this.a.a.c.a.c.mf(this.b.a,d)},
$S:97}
A.iM7.prototype={
$2(d,e){var x,w,v=null,u="Proofs and photos from the site.",t="\u0646\u0645\u0627\u0630\u062c \u0648\u0635\u0648\u0631 \u0645\u0646 \u0627\u0644\u0645\u0648\u0642\u0639.",s="\u6821\u6b63\u5237\u308a\u3084\u73fe\u5730\u306e\u5199\u771f\u306a\u3069\u3002",r="Korrekturen und Fotos vom Ort.",q=!this.b,p=this.a,o=p.a
if(q){x=new D.e(o.c.a.c.b.b).i("Drop files here, or add them from your device.","\u0623\u0641\u0644\u062a \u0627\u0644\u0645\u0644\u0641\u0627\u062a \u0647\u0646\u0627 \u0623\u0648 \u0623\u0636\u0641\u0647\u0627 \u0645\u0646 \u062c\u0647\u0627\u0632\u0643.","\u3053\u3053\u306b\u30d5\u30a1\u30a4\u30eb\u3092\u30c9\u30ed\u30c3\u30d7\u3059\u308b\u304b\u3001\u30c7\u30d0\u30a4\u30b9\u304b\u3089\u8ffd\u52a0\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Dateien hier ablegen oder vom Ger\xe4t hinzuf\xfcgen.")
w=x
x=o
o=w}else{x=new D.e(o.c.a.c.b.b).i(u,t,s,r)
w=x
x=o
o=w}o=B.d(o,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
q=q?B.d(new D.e(x.c.a.c.b.b).i(u,t,s,r),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v):v
return E.nVh(B.d(new D.e(x.c.a.c.b.b).i("Add files","\u0625\u0636\u0627\u0641\u0629 \u0645\u0644\u0641\u0627\u062a","\u30d5\u30a1\u30a4\u30eb\u3092\u8ffd\u52a0","Dateien hinzuf\xfcgen"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),e,C.ay,new A.iLx(p,this.c),q,o)},
$S:z+28}
A.iLx.prototype={
$0(){return this.a.a.c.a.c.nC(this.b.a)},
$S:0}
A.iN8.prototype={
$2(d,e){var x,w,v,u=this,t=new A.iN9(e),s=u.a,r=s.a.c.a.c,q=u.b
r=t.$2(new D.e(r.b.b).i("Created by","\u0623\u0646\u0634\u0623\u0647\u0627","\u4f5c\u6210\u8005","Erstellt von"),r.bS(q.as))
x=s.a.c.a.c.b.b
w=u.c
x=t.$2(new D.e(x).i("Created","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0625\u0646\u0634\u0627\u0621","\u4f5c\u6210\u65e5\u6642","Erstellt"),new D.e(x).hU(q.at,w))
v=s.a.c.a.c.b.b
w=t.$2(new D.e(v).i("Last edited","\u0622\u062e\u0631 \u062a\u0639\u062f\u064a\u0644","\u6700\u7d42\u66f4\u65b0","Zuletzt bearbeitet"),new D.e(v).hU(q.ax,w))
s=s.a.c.a.c.b.b
q=new D.e(s).i("Time tracked","\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Zeit")
v=u.d
return new E.aqI(B.a([r,x,w,t.$2(q,v===0?new D.e(s).i("None yet","\u0644\u0627 \u0634\u064a\u0621 \u0628\u0639\u062f","\u307e\u3060\u3042\u308a\u307e\u305b\u3093","Noch keine"):new D.e(s).aP(v))],y.V),null)},
$S:z+43}
A.iN9.prototype={
$2(d,e){var x=null
return new E.Tj(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new B.r(new B.B(0,this.a.b*0.55,0,1/0),B.d(e,x,x,x,x,x,x,x,x,x,x,C.bV,x,x,x,x),x))},
$S:z+45}
A.iOh.prototype={
$1(d){var x=this.a
return new A.aZK(x.a.c.a.c,this.b,this.c,x.gcmX(),null)},
$S:z+55}
A.iNV.prototype={
$0(){var x=this.a.a.c.a.c,w=x.a
w.ps(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.iUd.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.ax
if(v==null||v.c.a!==w.d)return C.ai
return new B.bf(new A.iTR(x,v,this.b),null,v,null)},
$S:11}
A.iTR.prototype={
$2(b7,b8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Task details",g="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",f="Comments",e="\u0627\u0644\u062a\u0639\u0644\u064a\u0642\u0627\u062a",d="Kommentare",a0="Estimate (minutes)",a1="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a2="Sch\xe4tzung (Minuten)",a3="Priority",a4="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a5="Priorit\xe4t",a6=this.a,a7=this.b,a8=a6.a.c.a.c.pB(a7.c.a),a9=B.X(b7,C.a2,y.w).w.a.a<600,b0=a7.b,b1=!b0,b2=b1&&a6.a.c.a.c.x===F.h0,b3=a7.c,b4=a7.d?a7.ju(new D.e(a6.a.c.a.c.b.b)):C.dH,b5=new A.iU5(),b6=a6.a
b6=B.d(b0?new D.e(b6.c.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe"):new D.e(b6.c.a.c.b.b).i(h,g,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
b6=E.b3F(C.ay,N.T(b7).gdC(),a6.giC(),b6)
if(b2)b0=a6.cn_()
else{b0=a9?1/0:i
x=a6.a.c.c
x.toString
w=P.eC()
w=A1.iI(x,new B.cI(C.cV,!P.eC(),!1,!1,w,C.aP),!0)
x=a7.ghW()?a6.a.c.gir():i
w=new B.u(b0,i,E.Tn(E.yR(!1,B.d(new D.e(a6.a.c.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),AD.pu,!1,i,x),w),i)
b0=w}x=y.p
w=B.a([],x)
if(b1&&!a9){v=a6.a.c.a.c
u=a7.a
w.push(E.nV6(B.a([new E.Ti(B.d(new D.e(v.b.b).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),a6.gkB()),new E.Ti(B.d(v.bR(u.d),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new A.iQU(a6,a7)),new E.Ti(B.d(D.az(u.b,a6.a.c.a.c.b.b),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i)],y.v)))}if(b1){v=a6.a.c.a.c
u=v.b.b
t=new D.e(u).i(h,g,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
v=v.x
s=B.d(new D.e(u).i("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
if(a8===0)u=B.d(new D.e(u).i(f,e,"\u30b3\u30e1\u30f3\u30c8",d),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
else{r=B.b6(i,i,i,i,i,i,i,i,i,i,new D.e(u).i(f,e,"\u30b3\u30e1\u30f3\u30c8",d))
u=new D.e(u)
q=u.i(", ","\u060c ","\u3001",", ")
u=u.q7(a8)
u=B.h3(B.b6(B.a([r,Bm.Sj(new B.n(Bo.qh,E.nV4(a8),i),q+u)],y.R),i,i,i,i,i,i,i,i,i,i),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)}w.push(E.nxM(new A.iQV(a6),v.a,t,B.a([s,u],x)))}if(b2)w.push(a6.cmU())
else{v=this.c
u=E.dr(v)
if(u==null)u=$.dq()
v=E.dr(v)
if(v==null)v=$.dq()
v=B.d("#"+b3.a,i,i,i,i,i,i,i,i,i,u.b.ax.u(v.a.x),i,i,i,i,i)
u=new D.e(a6.a.c.a.c.b.b).i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.OR(!1,a6.geo(),!0,i,b4.v(0,"title"),i,i,i,i,i,i,u,i,1,i,!1,new A.iQW(a6,a7),i,i,i,i,i)
t=new D.e(a6.a.c.a.c.b.b).i("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.OR(!1,a6.gj1(),!0,i,i,i,i,i,i,i,i,t,i,7,3,!1,new A.iQX(a6,a7),i,i,i,i,i)
s=new D.e(a6.a.c.a.c.b.b).i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.V(2020,1,1,0,0,0,0)
q=B.V(2040,12,31,0,0,0,0)
q=E.nVe(b4.v(0,"due"),r,s,q,a7.grm(),b3.f)
s=new D.e(a6.a.c.a.c.b.b).i(a0,a1,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a2)
r=b4.v(0,"estimate")
p=C.q.F(b3.r,5,480)
r=b5.$3$error(s,new B.a7(C.C,i,i,new B.u(220,i,E.nVl(480,5,new A.iQY(a7,b3),new D.e(a6.a.c.a.c.b.b).i(a0,a1,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a2),5,p),i),i),r)
p=a6.a.c.a.c.b.b
s=new D.e(p).i(a3,a4,"\u512a\u5148\u5ea6",a5)
p=new D.e(p).i(a3,a4,"\u512a\u5148\u5ea6",a5)
o=B.a([],y.K)
for(n=y.q,m=0;m<3;++m){l=F.iV[m]
k=new D.e(a6.a.c.a.c.b.b)
o.push(new E.GL(l,new B.M([k.i("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),k.i("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),k.i("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][l.a],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),n))}s=b5.$2(s,E.nxJ(new A.iQZ(a7,b3),o,p,b3.w,y.aw))
p=new D.e(a6.a.c.a.c.b.b).i("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
o=B.a([],x)
for(n=b3.x,m=0;m<3;++m){j=F.bO[m]
k=new D.e(a6.a.c.a.c.b.b)
o.push(new E.bCI(new B.M([k.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][j.a],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),n.k(0,j),new A.iR0(a7,j),i))}p=b5.$2(p,new B.a7(C.C,i,i,Ad.hJ(o,L.at,C.x,8,8),i))
o=a6.a.c.a.c.b.b
n=b3.z
o=B.a([new A.cGo(B.d(new D.e(o).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),b3.y,new A.iR1(a7,b3),i),new A.cHc(B.d(new D.e(o).i("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),n,new A.iR2(a7,b3),i)],x)
if(n){n=a6.a.c.a.c.b.b
o.push(new A.c0H(new D.e(n),new D.e(n).i("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b3.Q,!1,new A.iR3(a7),i))}v=B.a([v,u,t,new H.a4(new A.iR4(a6,b4,b3,a7),i),q,r,s,p,E.bCK(o,i,i)],x)
if(b1){a7=a7.a
C.d.D(v,B.a([a6.cmT(a7,a9),a6.cmV(a7)],x))}C.d.D(w,v)}return G.q1(!1,A.aqP(B.h(w,C.k,i,C.b,C.j,24,C.c),b0,720,!0,b6),new A.iR5(a6),y.X)},
$S:z+10}
A.iU5.prototype={
$3$error(d,e,f){var x=null,w=f!=null,v=B.a([new B.a5(!0,new E.Dx(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!0,w,x),x),e],y.p)
if(w)v.push(new E.IX(x,f,x,x,x))
return B.h(v,C.k,x,C.b,C.j,0,C.c)},
$2(d,e){return this.$3$error(d,e,null)},
$S:358}
A.iR5.prototype={
$2(d,e){if(!d)this.a.ci()},
$S:90}
A.iQU.prototype={
$0(){return this.a.di(this.b.a.d)},
$S:0}
A.iQV.prototype={
$1(d){return this.a.a.c.a.c.qX(Bn.lI[d])},
$S:2}
A.iQW.prototype={
$1(d){return this.b.pu(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iQX.prototype={
$1(d){return this.b.pp(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iR4.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=this,k=null,j=e.b
if(j>=560){x=B.S(d,C.z)
x=x==null?k:x.gS()
w=(x==null?C.y:x).Z(1)<1.5}else w=!1
if(w)j=(j-16)/2
v=new A.iTy()
x=l.b
u=x.v(0,"project")
t=l.a
s=new D.e(t.a.c.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
r=l.c
q=y.s
p=B.a([],q)
for(o=0;o<3;++o)p.push(F.bi[o].a)
n=l.d
m=y.N
p=v.$2(u,E.nxA(t.a.c.a.c.gkT(),k,s,new A.iPt(n,r),p,r.d,m))
x=x.v(0,"assignee")
s=t.a.c.a.c.b.b
u=new D.e(s).i("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
s=new D.e(s).i("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
q=B.a([],q)
for(o=0;o<5;++o)q.push(F.bb[o].a)
return G.bh(L.L,B.a([new B.u(j,k,p,k),new B.u(j,k,v.$2(x,E.nxA(t.a.c.a.c.gj2(),s,u,new A.iPu(n,r),q,r.e,m)),k)],y.p),L.at,C.x,L.L,24,16,k)},
$S:z+6}
A.iTy.prototype={
$2(d,e){var x=null
return d==null?e:B.h(B.a([e,new E.IX(x,d,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
$S:957}
A.iPt.prototype={
$1(d){var x=this.a
x.c=this.b.pc(d)
x.V()
return null},
$S:1}
A.iPu.prototype={
$1(d){var x=this.a
x.c=this.b.p8(d)
x.V()
return null},
$S:1}
A.iQY.prototype={
$1(d){var x
if(d!=null){x=this.a
x.c=this.b.p9(C.i.a3(d))
x.V()}},
$S:96}
A.iQZ.prototype={
$1(d){var x=this.a
x.c=this.b.pb(d)
x.V()
return null},
$S:z+12}
A.iR0.prototype={
$1(d){return this.a.nw(this.b)},
$S:3}
A.iR1.prototype={
$1(d){var x=this.a
x.c=this.b.nq(d)
x.V()
return null},
$S:25}
A.iR2.prototype={
$1(d){var x=this.a
x.c=this.b.nE(d)
x.V()
return null},
$S:3}
A.iR3.prototype={
$1(d){var x=this.a
x.c=x.c.pd(d)
x.V()
return null},
$S:2}
A.ip8.prototype={
boq(){var x=0,w=B.ah(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new N.eB(C.q.cu(o,60),C.q.a5(o,60),0)
o=new A.ipq(q,p)
u=v.b
t=y.aP
x=B.X(u,C.a2,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.a9(E.npd(o,u,B.a([new B.aK(new A.ipm(q,p),null)],y.p),null,s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.a9(E.acz(null,new A.ipn(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.r.$1(r.a*60+r.b)
return B.af(null,w)}})
return B.ag($async$$0,w)},
$0(){return this.boq()},
$S:8}
A.ipq.prototype={
$1(d){return new Ae.fj(new A.ipz(this.a,this.b),null)},
$S:7}
A.ipz.prototype={
$2(d,e){var x=this.a
return E.nVu(this.b.d,new A.ipw(x,e),x.a)},
$S:z+13}
A.ipw.prototype={
$1(d){if(d!=null)this.b.$1(new A.ipt(this.a,d))},
$S:z+14}
A.ipt.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ipm.prototype={
$1(d){var x=null
return E.yR(!1,B.d(this.b.c.i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.iph(this.a,d))},
$S:z+15}
A.iph.prototype={
$0(){var x=this.a.a
B.ay(this.b,!1).aI(x)
return null},
$S:0}
A.ipn.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.aqK(B.a([E.OO(B.d(w.i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.ipf(d)),E.yR(!1,B.d(w.i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ipg(this.a,d))],y.p),!0,u,!1,x,x,v)},
$S:z+2}
A.ipf.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.ipg.prototype={
$0(){var x=this.a.a
B.ay(this.b,!1).aI(x)
return null},
$S:0}
A.mfn.prototype={
$2(a1,a2){var x,w,v,u,t,s,r,q,p,o=this,n=null,m="Remove file",l="\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0644\u0641",k="Datei entfernen",j="Schlie\xdfen",i=o.b,h=o.a,g=i[C.q.F(h.gdZ().b,0,i.length-1)],f=new A.mfJ(h,a1,g),e=new A.mg3(a1),d=o.c,a0=o.d
a0=A5.dV(n,n,n,n,n,n,n,n,n,n,n,new B.aE(new B.D(d?a0:a0+48,1/0),y.as),n,n,n,n,n,n,n,n,n,Ar.aJ,n,n)
x=o.e
w=x.a
v=B.d(D.az(g.c,w),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
u=o.r
t=x.jS(g.d)
w=w===F.ab
s=w?"\u060c ":" \xb7 "
r=o.w
q=r.bS(g.e)
r=r.a.f.$0()
w=w?"\u060c ":" \xb7 "
p=y.p
u=B.a([new H.a4(new A.meM(h,i,x,o.f,u),n),B.d(t+s+(q+w+x.hU(g.f,r)),n,n,n,n,n,n,n,n,n,u.b.at.u(u.a.x),n,n,n,n,n)],p)
if(d)u.push(new B.n(AQ.dR,G.C(B.a([G.R(E.k_(B.d(x.i(m,l,"\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,!0,n,f,n),1),G.R(E.yR(!1,B.d(x.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b",j),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,!1,n,e),1)],p),C.h,n,C.b,C.j,8,n,n),n))
i=G.a3(B.h(u,C.k,n,C.b,C.f,8,C.c),C.m,n,C.t,n,n,n,n,n,n,!1,C.w)
return E.aqK(d?C.ay:B.a([E.k_(B.d(x.i(m,l,"\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),AB.Cy,!0,n,f,n),E.yR(!1,B.d(x.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b",j),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,!1,n,e)],p),!1,i,!1,n,a0,v)},
$S:z+17}
A.mfJ.prototype={
$0(){B.ay(this.b,!1).aI(null)
this.a.a.k0(this.c)},
$S:0}
A.mg3.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.meM.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c
return Ah.nj(!1,w,C.m,v.gdZ(),w,0,new A.mec(v,u),u.length,w,new A.med(e,x.d,t,x.e),!1,B8.h9,w,t.i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),w,C.G,1)},
$S:z+18}
A.mec.prototype={
$2(d,e){var x,w,v,u,t,s=null,r=this.a,q=this.b[e],p=r.c
p.toString
x=E.dr(p)
if(x==null)x=$.dq()
r=r.a.c.b.b
p=q.c
w=D.az(p,r)
p=D.m3(p.a[0])===F.dX?Af.eO:Ag.f8
v=x.a.x
p=B.aS(p,s,s,v,s,s,s,s,s,s,s,40,s,s)
u=O.v8(q)
t=r===F.ab?"\u060c ":" \xb7 "
return B.J(s,s,s,new B9.rO(q,B.O(B.h(B.a([p,B.d(u+t+new D.e(r).i("No preview","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0639\u0627\u064a\u0646\u0629","\u30d7\u30ec\u30d3\u30e5\u30fc\u306a\u3057","Keine Vorschau"),s,s,s,s,s,s,s,s,s,x.b.ch.u(v),s,s,s,s,s)],y.p),C.h,s,C.b,C.f,8,C.c),s,s),A8.i4,s),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,q.r!=null,s,s,s,s,s,w,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)},
$S:53}
A.med.prototype={
$3(d,e,f){var x=this,w=null,v=x.a.b,u=Math.min(v*3/4,x.b),t=y.I,s=x.c,r=E.qt(B.aS(d.q(t).w===C.E?Z.eQ:Z.eP,w,w,w,w,w,w,w,w,w,w,w,w,w),w,f.d,!1,s.i("Previous file","\u0627\u0644\u0645\u0644\u0641 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u30d5\u30a1\u30a4\u30eb","Vorherige Datei"),w),q=f.b,p=f.a
q=G.R(B.O(v-96>=q*40?E.nxD(q,f.f,p):B.d(s.qt(p+1,q),w,w,w,w,w,w,w,w,w,x.d.b.ch,w,w,w,w,w),w,w),1)
v=y.p
return B.h(B.a([new B.u(w,u,e,w),G.C(B.a([r,q,E.qt(B.aS(d.q(t).w===C.E?Z.eP:Z.eQ,w,w,w,w,w,w,w,w,w,w,w,w,w),w,f.e,!1,s.i("Next file","\u0627\u0644\u0645\u0644\u0641 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u30d5\u30a1\u30a4\u30eb","N\xe4chste Datei"),w)],v),C.h,w,C.b,C.j,0,w,w)],v),C.h,w,C.b,C.f,8,C.c)},
$S:z+9}
A.ks7.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aP(C.i.a3(d))},
$S:4}
A.lG1.prototype={
$1(d){var x=this.a.f.gbe()
return x==null?null:x.j0()},
$S:100}
A.lG_.prototype={
$1(d){return A.nJS(new A.lFN(this.a))},
$S:108}
A.lFN.prototype={
$1(d){var x=this.a
return new B.bf(new A.lFy(x),null,x.a.c,null)},
$S:130}
A.lFy.prototype={
$2(d,e){return new H.a4(new A.lFj(this.a),null)},
$S:z+20}
A.lFj.prototype={
$2(d,e){var x=e.b>=840,w=x&&this.a.a.c.y===F.dD,v=x&&!w,u=this.a,t=u.a.c.ax
t=t==null?null:t.c.a
return Q.wn(new A.lEC(u,v),new A.lEE(),new A.lEF(u),new A.lEG(u,v,x,w),462,new A.lEH(u),t,v,y.N)},
$S:z+21}
A.lEH.prototype={
$1(d){if(d==null)this.a.a.c.cY(null)},
$S:65}
A.lEG.prototype={
$1(d){var x=this,w=x.a
return w.gej().tl(A.p28(w,x.d,x.c),x.b)},
$S:7}
A.lEE.prototype={
$1(d){return E.nxE(d,null,y.H)},
$S:z+22}
A.lEC.prototype={
$2(d,e){var x=this.a
return x.gej().t9(new H.a4(new A.lDR(e,x),null),this.b)},
$S:91}
A.lDR.prototype={
$2(d,e){var x
if(e.b<96)x=C.ai
else{x=this.a
x=new A.c3e(this.b,x,new H.aB(x,y.O))}return x},
$S:9}
A.lEF.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.b3F(C.ay,v,v,B.d(new D.e(t.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.Q===M.eb&&t.gj6().length!==0
x=B.aS(Bg.vl,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.aqP(A.p8m(Ba.pf(E.bCM(v,x,B.d(new D.e(u).i("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,1040,!1,s)},
$S:z+23}
A.lyu.prototype={
$0(){return A.ohn(this.a)},
$S:0}
A.lA8.prototype={
$1(d){return d.lv()},
$S:z+0}
A.lxO.prototype={
$0(){return A.lqf(this.a)},
$S:8}
A.lyE.prototype={
$1(d){return A.lAm(this.a,d)},
$S:z+25}
A.lBF.prototype={
$2(d,e){var x=null
return E.nV9(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lBJ(e),!0)},
$S:279}
A.lBJ.prototype={
$1(d){return this.a.$0()},
$S:3}
A.lCJ.prototype={
$1(d){var x=this.a.a.c
new A.lBj(d).$1(x.c)
x.V()
return null},
$S:1}
A.lBj.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lCK.prototype={
$0(){return this.a.a.c.px()},
$S:0}
A.lCL.prototype={
$0(){var x=this.a.a.c
new A.lBh().$1(x.c)
x.V()
return null},
$S:0}
A.lBh.prototype={
$1(d){return d.a=F.fy},
$S:z+0}
A.lCM.prototype={
$0(){var x=this.a.a.c
new A.lBg(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.lBg.prototype={
$1(d){return d.d=d.d.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lCN.prototype={
$0(){var x=this.a.a.c
new A.lBf(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.lBf.prototype={
$1(d){return d.e=d.e.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lCO.prototype={
$0(){var x=this.a.a.c
new A.lBe(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.lBe.prototype={
$1(d){return d.f=d.f.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lCP.prototype={
$0(){return this.a},
$S:z+26}
A.lCR.prototype={
$2(d,e){var x=this.a,w=x[e]
x=x.length-1
return new A.bmn(e===0,e===x,A.p0H(this.b,w,e<x),new H.aB("task-frame-row-"+w.a,y.O))},
$S:z+27}
A.lp0.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.ml(v.a):x.d3(v)},
$S:0}
A.lp1.prototype={
$0(){var x=this.a,w=this.b
return A.bsU(x,w,new A.loD(x,w,this.c))},
$S:0}
A.loD.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c.y)},
$S:0}
A.lp2.prototype={
$0(){return A.ohb(this.a,this.b)},
$S:0}
A.lnt.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+3}
A.lnu.prototype={
$1(d){return d.y},
$S:z+3}
A.lnv.prototype={
$0(){var x=this.a,w=this.b
return A.bsU(x,w,new A.ln8(x,w,this.c))},
$S:0}
A.ln8.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c)},
$S:0}
A.lnw.prototype={
$0(){return A.en4(this.a,this.b)},
$S:0}
A.lnx.prototype={
$0(){return A.ohb(this.a,this.b)},
$S:0}
A.lpC.prototype={
$2(d,e){var x=this.a
return E.Tn(E.qt(AC.o9,null,e.e,!1,x,null),x)},
$S:z+29}
A.lzS.prototype={
$0(){var x=null,w=this.a,v=w.a.c.pg(this.b),u=w.gej(),t=w.c
t.toString
u=$.aF.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.eBM(u,B.d(new D.e(t).i("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lzG(w,v))},
$S:0}
A.lzG.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pt(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.lzi.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=B.a([],y.p)
for(x=H.a0(F.bi,0,y.P),w=J.Q(x.a),x=x.b,v=new H.a1(w,x),u=this.a;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gG()):B.N(B.a_())
t.a=null
r=t.a=s.b
p.push(new E.a5a(new B.M(D.az(r.b,u.a.c.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,new A.KE(new A.bpf(r.a,q),q),q,new A.lz7(t,d),!1,s.a<2,q,q))}return E.bCK(p,q,q)},
$S:z+30}
A.lz7.prototype={
$0(){var x=this.a.a
B.ay(this.b,!1).aI(x.a)
return null},
$S:0}
A.lzj.prototype={
$0(){return this.a.a.c.p5(this.b,this.c)},
$S:0}
A.lDu.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=B.a([E.ZF(v,B.d(new D.e(u.a.c.b.b).mm(this.b),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)),E.nVd(new A.lDl(u),u.a.c.gfD(),u.gkb(),u.a.c.e,y.G)],y.p)
if(u.a.c.gfD().git()>1){x=u.a.c
w=new D.e(x.b.b).i("Pages","\u0627\u0644\u0635\u0641\u062d\u0627\u062a","\u30da\u30fc\u30b8","Seiten")
t.push(B.O(B.J(v,v,v,E.nxF(new A.lDm(u),x.gfD().r+1,u.a.c.gfD().git()),!0,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,w,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v,v))}return B.h(t,C.k,v,C.b,C.j,16,C.c)},
$S:58}
A.lDl.prototype={
$3(d,e,f){var x=null
return B.d(this.a.a.c.gfD().w4(e,f.a),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)},
$S:z+31}
A.lDm.prototype={
$1(d){return this.a.a.c.gfD().or(d-1)},
$S:2}
A.lwX.prototype={
$1(d){var x=null,w=this.a,v=w.giJ(),u=this.b.a
if(v===0)w=new D.e(u.c.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{v=u.c.b.b
w=new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(v).cR(w.giJ())+")"}return E.k_(B.d(w,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),T.Gq,!1,x,d,x)},
$S:45}
A.lws.prototype={
$2(d,e){return this.a.$1(e.e)},
$S:z+32}
A.lwt.prototype={
$2(d,e){var x=null,w=this.a
return new B.u(520,x,new B.r(new B.B(0,1/0,0,C.i.F(B.X(d,C.a2,y.w).w.a.b-240,240,1/0)),new B.bf(new A.lw_(w),x,w.a.c,x),x),x)},
$S:z+33}
A.lw_.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c,u=A.ogx(w,v.c,v.ghP(),!0)
w=A.ogU(w)
return G.a3(B.h(B.a([u,new B.a7(C.C,x,x,E.OO(B.d(new D.e(v.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,w),x)],y.p),C.k,x,C.b,C.f,16,C.c),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+34}
A.ltW.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d=null,a0="Assignee",a1="Zust\xe4ndig",a2="Labels"
if(B.X(a3,C.a2,y.w).w.a.a>=600){x=B.S(a3,C.z)
x=x==null?d:x.gS()
w=a4.b/(x==null?C.y:x).Z(1)>=350}else w=!1
v=a4.b
if(w)v=(v-24)/2
x=e.a
u=new D.e(x.a.c.b.b).i("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=e.b
s=t.a
r=B.a([],y.f)
for(q=y.E,p=0;p<3;++p){o=F.h5[p]
n=new D.e(x.a.c.b.b)
r.push(new E.Cf(o,new B.M([n.i("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.i("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),q))}q=e.c
s=E.f5g(r,u,new A.lsY(q),s,y.b3)
u=new D.e(x.a.c.b.b).i("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.F)
for(m=y.D,p=0;p<3;++p){o=M.hm[p]
l=new D.e(x.a.c.b.b)
n.push(new E.Cf(o,new B.M([l.i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.i("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),m))}u=E.f5g(n,u,new A.lsZ(q),r,y.cL)
r=new D.e(x.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(F.bi[p].a)
l=x.a.c
k=y.N
m=E.f34(d,d,l.gkT(),r,new A.lt_(q),m,d,t.d,k)
r=e.d
l=l.b.b
if(r){l=new D.e(l).i(a0,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",a1)
n=B.a([],n)
for(p=0;p<5;++p)n.push(F.bb[p].a)
n=E.f34(d,d,x.a.c.gj2(),l,new A.lt0(q),n,d,t.e,k)}else{j=new D.e(l).i(a0,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",a1)
l=new D.e(l).i("Anyone","\u0623\u064a \u0634\u062e\u0635","\u5168\u54e1","Alle")
i=B.a([],n)
for(p=0;p<5;++p)i.push(F.bb[p].a)
h=x.a.c
n=B.a([],n)
for(p=0;p<5;++p){g=F.bb[p].a
if(t.e.k(0,g))n.push(g)}n=E.nxO(h.gj2(),l,j,new A.lt1(q),i,n,k)}x=x.a
if(r){x=x.c.b.b
t=E.f34(d,d,new D.e(x).gkY(),new D.e(x).i(a2,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",a2),new A.lt2(q),F.bO,d,t.f,y.n)
x=t}else{x=x.c.b.b
r=new D.e(x).i(a2,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",a2)
l=new D.e(x).i("Any label","\u0623\u064a \u0648\u0633\u0645","\u3059\u3079\u3066\u306e\u30e9\u30d9\u30eb","Alle Labels")
k=B.a([],y.B)
for(p=0;p<3;++p){f=F.bO[p]
if(t.f.k(0,f))k.push(f)}x=E.nxO(new D.e(x).gkY(),l,r,new A.lt4(q),F.bO,k,y.n)}t=y.p
return G.bh(L.L,B.a([new B.u(v,d,s,d),new B.u(v,d,u,d),new B.u(v,d,m,d),new B.u(v,d,B.h(B.a([n,x],t),C.k,d,C.b,C.j,16,C.c),d)],t),L.at,C.x,L.L,16,24,d)},
$S:z+6}
A.lsY.prototype={
$1(d){return this.a.$1(new A.lra(d))},
$S:z+35}
A.lra.prototype={
$1(d){return d.a=this.a},
$S:z+0}
A.lsZ.prototype={
$1(d){return this.a.$1(new A.lr9(d))},
$S:z+36}
A.lr9.prototype={
$1(d){return d.b=this.a},
$S:z+0}
A.lt_.prototype={
$1(d){return this.a.$1(new A.lr8(d))},
$S:17}
A.lr8.prototype={
$1(d){return d.d=this.a},
$S:z+0}
A.lt0.prototype={
$1(d){return this.a.$1(new A.lr7(d))},
$S:17}
A.lr7.prototype={
$1(d){return d.e=this.a},
$S:z+0}
A.lt1.prototype={
$1(d){return this.a.$1(new A.lr6(d))},
$S:59}
A.lr6.prototype={
$1(d){return d.e=J.n9(this.a)},
$S:z+0}
A.lt2.prototype={
$1(d){return this.a.$1(new A.lr5(d))},
$S:z+37}
A.lr5.prototype={
$1(d){return d.f=this.a},
$S:z+0}
A.lt4.prototype={
$1(d){return this.a.$1(new A.lr4(d))},
$S:z+38}
A.lr4.prototype={
$1(d){return d.f=J.n9(this.a)},
$S:z+0}
A.ly8.prototype={
$0(){return A.lun(this.a)},
$S:8}
A.lvC.prototype={
$1(d){return new Ae.fj(new A.lvd(this.a,this.b),null)},
$S:z+59}
A.lvd.prototype={
$2(d,e){var x=this.b
return A.ogx(this.a,x,new A.luJ(e,x),!1)},
$S:162}
A.luJ.prototype={
$1(d){return this.a.$1(new A.luy(d,this.b))},
$S:z+40}
A.luy.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.lvB.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b
return B.a([E.OO(B.d(new D.e(v).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lve(w,d)),E.yR(!1,B.d(new D.e(v).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lvf(w,this.b,d))],y.p)},
$S:192}
A.lve.prototype={
$0(){A.ohn(this.a)
this.b.$0()},
$S:0}
A.lvf.prototype={
$0(){var x=this.a.a.c
new A.luK(this.b).$1(x.c)
x.V()
this.c.$0()},
$S:0}
A.luK.prototype={
$1(d){return d.kc(0,this.a)},
$S:z+0}
A.ms3.prototype={
$2(d,e){var x=null
return G.a3(new B.r(new B.B(0,1/0,e.d,1/0),B.O(this.a,x,x),x),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+41}
A.mAk.prototype={
$1(d){var x=null
return G.a3(this.a.$1(d),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+42}
A.mAj.prototype={
$1(d){return this.a.aI(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mAl.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mzN(d,u.e))
if(r==null)r=C.ay
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=G.a3(u.c.$1(d),C.m,t,C.t,t,t,t,t,t,t,!1,C.w)
w=B.a([],y.p)
v=J.cz(r)
if(v.gag(r)>1)C.d.D(w,v.kc(r,v.gag(r)-1))
w.push(E.OO(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.mzO(d)))
if(v.gfd(r))w.push(v.gb4(r))
return E.aqK(w,!0,x,!1,t,t,s)},
$S:z+2}
A.mzN.prototype={
$1(d){B.ay(this.a,!1).aI(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mzO.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.lRW.prototype={
$1(d){var x=this.a.a.c
x.w=A9.eY[d]
x.V()
return null},
$S:2}
A.lRX.prototype={
$0(){return new H.a4(new A.lRE(this.a,this.b,this.c),null)},
$S:z+8}
A.lRE.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(G.C(B.a([G.R(i,1),new B.u(280,n,A.ohP(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.ohP(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.dr(m)
x=(m==null?$.dq():m).b
m=h.c
m.toString
m=E.dr(m)
if(m==null)m=$.dq()
i=h.a.c
w=i.jl(i.at)
i=h.a.c
v=i.b.e
u=Ai.vz(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
t=(i==null?C.y:i).Z(1)
i=h.a.c.b.b
s=new D.e(i).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gnu()
q=E.nVi(n,s,n,u.b,n,new D.e(i).q1(w,v),160*C.i.F(t,1,1.6),u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).i("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),n,n,n,n,n,n,n,n,n,x.at.u(m.a.x),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aP(v),n,n,n,n,n,n,n,n,n,x.r,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).pw(w,v),n,n,n,n,n,n,n,n,n,x.y,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.O(q,n,n),p],k))
else m.push(G.C(B.a([q,G.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.p3G(h,h.a.c.at))
i=A.lN3(h)
m.push(E.yR(!1,B.d(new D.e(h.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),W.e4,!1,n,i))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.p2W(h,l)
m=l?G.C(B.a([G.R(m,2),G.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.oZk(h)
if(m==null){m=B.a([new X.fY(A.of3(h),150,8,n),A.oeJ(h)],k)
if(o!=null)m.push(o)
m.push(A.oep(h,220))}else{i=B.aM(A.of3(h),y.l)
if(o!=null)i.push(o)
m=B.a([new X.fY(i,150,8,n),new X.fY(B.a([A.oeJ(h),A.oep(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lLP.prototype={
$0(){return this.a.a.c.k7(-1)},
$S:0}
A.lLQ.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.dr(p)
x=(p==null?$.dq():p).b.z
p=this.b
w=B.b6(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gS()
t=Bf.kG(r,w,v,u==null?C.y:u)
q=q.a.c
s=new D.e(q.b.b).pD(q.at,!0)
return B.d(t<=e.b?p:C.A.kj(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:102}
A.lLR.prototype={
$0(){return this.a.a.c.k7(1)},
$S:0}
A.lL7.prototype={
$1(d){var x=this.a.a.c
x.dy.a1(0,this.b,d)
x.V()
return null},
$S:121}
A.lL5.prototype={
$1(d){return d.a[0].j(0,this.a)},
$S:95}
A.lNh.prototype={
$0(){return A.lMk(this.a)},
$S:8}
A.lMJ.prototype={
$1(d){return new A.aWO(this.a.a.c,this.b)},
$S:z+44}
A.lMI.prototype={
$1(d){var x=null
return B.a([E.yR(!1,B.d(new D.e(this.b.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),W.e4,!1,x,new A.lMv(this.a,d))],y.p)},
$S:197}
A.lMv.prototype={
$0(){var x=this.a.gbe()
x=x==null?null:x.a.c.oZ(x.gc9())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lNq.prototype={
$0(){return A.lR_(this.a)},
$S:8}
A.lRw.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).i("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.aqK(B.a([E.OO(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lRa(d)),E.yR(!1,B.d(new D.e(w).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lRb(d))],y.p),!0,x,!0,x,x,v)},
$S:z+2}
A.lRa.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.lRb.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.lKS.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t),r=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),q=u.$1(t),p=x.d,o=p.c
o.toString
o=E.dr(o)
return B.J(w,!0,w,E.vj(w,w,new A.lKB(t,p,v,x.e,u,x.f,x.r),!1,d,w,r,B.d(q,w,w,w,w,w,w,w,w,w,(o==null?$.dq():o).b.y,w,w,w,w,w)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:237}
A.lKB.prototype={
$0(){return this.box()},
box(){var x=0,w=B.ah(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:p={}
o=v.a
p.a=o
u=v.b
t=u.c
t.toString
s=v.c
r=v.r
x=2
return B.a9(A.mzt(new A.lKl(p,u,r),new A.lKm(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.lKm.prototype={
$1(d){var x=this,w=x.f
return new A.aY5(x.b,x.c,x.d,x.e,new A.lKb(x.a,w),null,w.l("aY5<0>"))},
$S(){return this.f.l("aY5<0>(c)")}}
A.lKb.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lKl.prototype={
$1(d){var x=null
return B.a([E.yR(!1,B.d(new D.e(this.b.a.c.b.b).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lKc(this.a,d))],y.p)},
$S(){return this.c.l("U<b>(~([0?]))")}}
A.lKc.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lQw.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.bS("maya"),t=B.d(v.a.c.bS("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.vj(x,new A.aW0(u,36,x),x,!1,d,B.d(new D.e(v.a.c.b.b).i(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+1}
A.lQy.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).i(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=this.b,p=B.aS(Be.rt,x,x,q,x,x,x,x,x,x,x,x,x,x)
q=B.d(new D.e(s).i(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,B.di(x,x,q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x),x,x,x,x,x)
return B.J(x,!0,x,E.vj(x,new A.KE(p,x),A.p34(t),!1,d,x,q,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:237}
A.lQz.prototype={
$1(d){var x=this.a
new A.lOf(x,d).$0()
x.V()
return null},
$S:z+46}
A.lOf.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lQA.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).i("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).tp(d)},
$S:4}
A.lQB.prototype={
$1(d){var x=this.a
new A.lOd(x,d).$0()
x.V()
return null},
$S:10}
A.lOd.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lQC.prototype={
$1(d){return d.c},
$S:z+47}
A.lQD.prototype={
$1(d){var x=this.a
new A.lOc(x,d).$0()
x.V()
return null},
$S:z+48}
A.lOc.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lQE.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).i("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).i(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:314}
A.lQF.prototype={
$1(d){var x=this.a
new A.lOb(x,d).$0()
x.V()
return null},
$S:3}
A.lOb.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lQG.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aP(C.i.a3(d*60))},
$S:z+49}
A.lQH.prototype={
$1(d){var x=this.a
new A.lOa(x,d).$0()
x.V()
return null},
$S:10}
A.lOa.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.lQQ.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,new E.b3O(B.a([w?"Cmd":"Ctrl",d],y.s),x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:177}
A.lOE.prototype={
$1(d){var x=null
return E.vj(x,x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"))},
$S:z+1}
A.lOF.prototype={
$1(d){var x=null
return E.vj(x,x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"))},
$S:z+1}
A.lOG.prototype={
$1(d){var x=null
return E.vj(x,I.ftn,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).i("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,8,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+1}
A.lOH.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=G.C(B.a([G.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),G.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.X(u,C.a2,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:48}
A.jRt.prototype={
$1(d){var x=this.a
x.n(new A.jRk(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jRk.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iXp.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc9(),p=q.f?q.ju(r):C.dH,o=r.i("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qe(q.a,q.b),m=B.V(2020,1,1,0,0,0,0),l=B.V(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.nVf($.ds(),p.v(0,"start"),m,u,o,l,q.gqb(),n),E.bCK(B.a([new A.c0H(r,r.i("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,!1,new A.iX1(t),u)],k),u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(new E.IX(u,x,u,u,u))
o=r.i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.d)
for(m=y.W,w=0;w<3;++w){v=F.bi[w]
n.push(new E.Cf(v.a,new B.M(D.az(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.f5g(n,o,new A.iX2(t),q,y.N))
s=r.i("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.i("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.OR(!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,s,u,5,2,!1,new A.iX3(t),u,u,u,u,u))
return B.h(k,C.k,u,C.b,C.f,16,C.c)},
$S:58}
A.iX1.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWx(x,d).$0()
w.V()
return null},
$S:2}
A.iWx.prototype={
$0(){return this.a.gc9().c=this.b},
$S:0}
A.iX2.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWw(x,d).$0()
w.V()
return null},
$S:1}
A.iWw.prototype={
$0(){return this.a.gc9().d=this.b},
$S:0}
A.iX3.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWv(x,d).$0()
w.V()
return null},
$S:1}
A.iWv.prototype={
$0(){return this.a.gc9().e=this.b},
$S:0}
A.m8e.prototype={
$0(){return new H.a4(new A.m7a(this.a),null)},
$S:z+8}
A.m7a.prototype={
$2(a2,a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1=B.S(a2,C.z)
a1=a1==null?a0:a1.gS()
x=a3.b>=590*(a1==null?C.y:a1).Z(1)
a1=this.a
w=a1.a.c.gnQ()
v=y.Y
u=new A.Xt(new D.e(a1.a.c.b.b).i("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute"),A.ep2(a1,1),B.a([new A.m6w(w,a1),new A.m6x(a1,w)],v),B0.kG)
t=a1.a.c.gop()
s=new D.e(a1.a.c.b.b).i("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
r=A.ep2(a1,x?3:2)
q=B.a([],v)
if(t.length===0)q.push(new A.m6y(a1))
for(p=H.a0(t,0,y._),o=J.Q(p.a),p=p.b,n=new H.a1(o,p);n.B();){m={}
l=n.c
l=l>=0?new B.v(p+l,o.gG()):B.N(B.a_())
m.a=m.b=null
m.b=l.a
m.a=l.b
q.push(new A.m6z(m,a1))}q.push(new A.m6A(a1))
k=new A.Xt(s,r,q,A4.nN)
j=a1.a.c.gn8()
s=new D.e(a1.a.c.b.b).i("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
r=A.ep2(a1,x?4:5)
q=B.a([],v)
if(j.length===0)q.push(new A.m6B(a1))
for(p=j.length,i=0;i<j.length;j.length===p||(0,B.F)(j),++i)q.push(new A.m6C(j[i],a1))
h=new A.Xt(s,r,q,A4.nP)
s=new D.e(a1.a.c.b.b).i("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=A.ep2(a1,x?2:3)
v=B.a([],v)
for(i=0;i<5;++i)v.push(new A.m6D(F.bb[i],a1))
g=new A.Xt(s,r,v,A4.l8)
v=a1.a.c.hZ(F.ec)
f=O.i_(new A.m6F(a1,x),a1.a.c.a.f.$0(),v,y.k)
v=new A.m7B()
e=new H.cm(A.p5y(a1),a1.w)
d=new H.cm(A.p5U(a1),a1.y)
s=a1.a.c.b.b
r=$.ds()
q=new D.e(s).gcv()[B.b9(r)-1]
p=s===F.ab?"\u060c ":" \xb7 "
r=new D.e(s).fO(r)
s=a1.c
s.toString
s=E.dr(s)
if(s==null)s=$.dq()
o=a1.c
o.toString
o=E.dr(o)
if(o==null)o=$.dq()
o=B.d((q+p+r).toUpperCase(),a0,a0,a0,a0,a0,a0,a0,a0,a0,s.b.at.u(o.a.x),a0,a0,a0,a0,a0)
s=new D.e(a1.a.c.b.b).i("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
r=a1.c
r.toString
r=E.dr(r)
q=y.p
r=B.a([B.h(B.a([o,B.J(a0,a0,a0,B.d(s,a0,a0,a0,a0,a0,a0,a0,a0,a0,(r==null?$.dq():r).b.c,a0,a0,a0,a0,a0),!1,a0,a0,a0,a0,a0,!1,a0,!1,a0,a0,!0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,C.o,a0)],q),C.v,a0,C.b,C.j,4,C.c)],q)
if(x)C.d.D(r,B.a([Y.ms(a0,B.a([new Y.fM(a0,a0,B.a([e,C.ai,d],q))],y.T),A3.oN,S.dO,S.he),A.p4N(a1,u,g,w.length!==0),G.C(B.a([G.R(v.$1(B.a([k,h],q)),1),G.R(f,1)],q),C.v,a0,C.b,C.j,24,a0,a0)],q))
else C.d.D(r,B.a([e,d,B.fJ(u,a1.x,a0,a0),k,g,f,h],q))
return v.$1(r)},
$S:9}
A.m6w.prototype={
$1(d){var x=null,w=this.a,v=w.length,u=this.b,t=u.a
return B.fJ(v===0?E.vj(x,x,x,!1,d,x,B.d(new D.e(t.c.b.b).i("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x):E.nVn(new A.m51(u),w,new A.m52(u),t.c.gqy(),y.G),M.hD,x,x)},
$S:596}
A.m52.prototype={
$1(d){return D.az(d.b,this.a.a.c.b.b)},
$S:z+50}
A.m51.prototype={
$3(d,e,f){return A.p5_(this.a,e,!1)},
$S:z+51}
A.m6x.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).i("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).oK(new B.aX(t,new A.m5_(),B.aN(t).l("aX<1>")).gag(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.vj(x,I.ftv,new A.m50(w),!1,d,v,u,x)},
$S:z+1}
A.m5_.prototype={
$1(d){return d.y},
$S:z+3}
A.m50.prototype={
$0(){return this.a.bq(F.d_)},
$S:0}
A.m6y.prototype={
$1(d){var x=null
return E.vj(x,x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).i("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:85}
A.m6z.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.az(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.vj(t,new A.KE(new A.bpf(w,t),new H.aB("today-blocks-lead-"+r,y.O)),t,!1,d,B.d(new D.e(v).oc(q)+A.nHl(s)+s.a.c.bR(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:85}
A.m6A.prototype={
$1(d){var x=null,w=this.a
return E.vj(x,I.ftG,new A.m4Y(w),!1,d,x,B.d(new D.e(w.a.c.b.b).i("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+1}
A.m4Y.prototype={
$0(){return this.a.bq(F.fq)},
$S:0}
A.m6B.prototype={
$1(d){var x=null
return E.vj(x,x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:85}
A.m6C.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.az(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.vj(x,new A.KE(Ap.CB,new H.aB("today-later-lead-"+w.a,y.O)),new A.m4X(v,w),!1,d,B.d(new D.e(u).gcv()[B.b9(w.f)-1]+A.nHl(v)+v.a.c.bR(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+1}
A.m4X.prototype={
$0(){return this.a.d3(this.b)},
$S:0}
A.m6D.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.az(u,q)
q=B.d(D.az(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jx(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.az(w.b,u)
break A}u=new D.e(s.a.c.b.b).i("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.vj(v,new A.aW0(x,36,new H.aB("today-team-lead-"+t,y.O)),v,!1,d,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+1}
A.m6F.prototype={
$2(d,e){var x=this.a,w=new D.e(x.a.c.b.b).i("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),v=A.ep2(x,this.b?5:4),u=B.a([],y.Y)
if(J.fi(x.a.c.as.a[0]))u.push(new A.m4V(x))
else u.push(new A.m4W(x,e))
return new A.Xt(w,v,u,null)},
$S:z+52}
A.m4V.prototype={
$1(d){var x=null
return E.vj(x,x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).i("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:85}
A.m4W.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=B.a([],y.m)
for(x=this.a,w=J.Q(x.a.c.as.a[0]),v=this.b.b;w.B();){u=w.gG()
t=x.a.c
s=t.b.b
r=u.a
t=new D.e(s).ln(u,t.bS(r[3]))
s=x.a.c.b.b
q=r[0]
v.toString
q=new D.e(s).mQ(q,v)
s=x.a.c.b.b
o.push(new E.a5d(new B.M(t,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new B.M(q,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new B.M(D.az(r[4],s),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!1))}return new B.n(AP.aX,new E.bD8(o,Bk.l6),p)},
$S:475}
A.m7B.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:63}
A.lZk.prototype={
$3$level(d,e,f){var x=f?S.he:S.nq
return Y.ms(null,B.a([new Y.fM(null,null,B.a([d,C.ai,e],y.p))],y.T),A3.oN,S.dO,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:187}
A.m0G.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+3}
A.m18.prototype={
$0(){var x=0,w=B.ah(y.H),v=this,u,t,s,r
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.a9(E.acz(null,new A.m1K(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oq(u)
t.as=s.gfv()
t.V()}return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.m1K.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=B.d(o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),m=q.b,l=B.a([E.OO(B.d(new D.e(m.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,new A.m1i(d))],y.p),k=new D.e(m.a.c.b.b).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"),j=q.c,i=C.i.F(j,1,1.6)
j=j>1.4?3:5
x=B.a([],y.c)
for(w=q.d,v=w.length,u=y.s,t=0;t<w.length;w.length===v||(0,B.F)(w),++t){s=w[t]
r=m.a.c
x.push(new R.c0(D.az(s.b,r.b.b),p,p,p,p,B.a([r.bR(s.d)],u),p,!0,s.a))}return E.aqK(l,!0,B.J(p,p,p,E.nVa(!0,x,k,52*i*j,new A.m1j(d),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p),!1,p,p,n)},
$S:z+2}
A.m1i.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.m1j.prototype={
$1(d){var x=B.fQ(d.x)
B.ay(this.a,!1).aI(x)
return null},
$S:z+53}
A.m_Y.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ae:d.dJ(s.a)
x=new D.e(t).oC(s)
u=new D.e(u.a.c.b.b).pj(x)
t=w.e
t=w.d?t.w:t.x
return new B.ht(B.J(v,v,v,AR.cL(C.C,B.d(x,M.jz,v,v,v,v,v,v,v,v,w.c.f.vK(t,A6.a7,44,1.1),v,C.U,v,v,v),A8.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:98}
A.m0H.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.a.c,s=e.b
s.toString
x=t.qq(s)
A:{if(x!=null){t=x.b
s=x.a
w=C.i.F(t/s,0,1)
u=u.a.c.b.b
s=new B.n(AX.dE,B.h(B.a([new E.b3R(w,new D.e(u).i("Time against estimate","\u0627\u0644\u0648\u0642\u062a \u0645\u0642\u0627\u0628\u0644 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u306b\u5bfe\u3059\u308b\u6642\u9593","Zeit gegen\xfcber Sch\xe4tzung"),v,v,v),B.d(new D.e(u).pG(t,s),v,v,v,v,v,v,v,v,v,this.b.y,v,v,v,v,v)],y.p),C.k,v,C.b,C.j,6,C.c),v)
u=s
break A}u=C.ai
break A}return u},
$S:118}
A.m0I.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:89}
A.m0J.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.yR(!1,B.d(new D.e(r).i("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),At.Gr,!1,Ab.i1,s.goV())
s=u.b.length===0
x=s?t:u.c
w=E.k_(B.d(new D.e(r).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),T.Go,!1,Ab.im,x,t)
if(u.d)v=Aa.tT(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.yR(!1,B.d(new D.e(r).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),T.Gn,!1,t,s)}s=e.d<1/0?C.aa:C.R
return B.h(B.a([new G.at(1,s,u.e,t),v],y.p),C.k,t,C.cF,C.f,12,C.c)},
$S:16}
A.m3I.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gS()
x=(o==null?C.y:o).Z(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).cR(v.gjg().length)
t=new D.e(o.a.c.b.b).aP(this.b)
v=o.a.c.b.b
s=new A.clv(B1.m5,new D.e(v).i("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.m3y(o),Ak.ws)
r=new A.clv(Bi.ps,new D.e(v).i("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.m3z(o),Ak.wt)
q=new A.duL(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new AL.eh(G.C(B.a([G.R(s,1),G.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(G.R(q,1))
else o.push(new B.u(p,148*C.i.F(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.m3y.prototype={
$0(){return this.a.bq(F.d_)},
$S:0}
A.m3z.prototype={
$0(){return this.a.bq(F.fq)},
$S:0}
A.lZI.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.jYj.prototype={
$1(d){return d.a===this.a.c},
$S:114}
A.iFf.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.iEv.prototype={
$2(d,e){var x,w=null,v=this.b,u=A2.e_(v.f,-1,C.N,1),t=this.a,s=t.c
if(s<=0)t=Bp.or
else{x=e.d
x=C.i.F(x*s,14,x)
t=t.d?w:A2.e_(v.ax,-1,C.N,1.5)
t=new B.u(14,x,new B.aj(new B.am(this.c,w,t,w,w,w,w,C.V),C.S,w,w),w)}return new B.aj(new B.am(v.e,w,u,w,w,w,w,C.V),C.S,new B.a7(Ax.bf,w,w,t,w),w)},
$S:246}
A.mo0.prototype={
$1(d){return new E.a5e(d,null)},
$S:z+56}
A.mnI.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).i("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).i("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.aqK(B.a([E.OO(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.mng(d)),E.k_(B.d(new D.e(w).i("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.mnh(d),x),E.yR(!1,B.d(new D.e(w).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.mnj(d))],y.p),!0,u,!1,x,x,v)},
$S:z+2}
A.mng.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.mnh.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.mnj.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.moG.prototype={
$0(){return this.a.bq(this.b)},
$S:0}
A.mmj.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="maya",i="Fieldwork Studio",h=this.a,g=h.a.c
if(!g.f){g=g.b.b
x=B.d(new D.e(g).i("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
return A.aqP(E.nxL(E.yR(!1,B.d(new D.e(g).i("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,new A.mlQ(h)),V.cku,k,x),k,1040,!0,k)}g=B.a([],y.d9)
for(x=H.a0(B.a([new B.v(h.w,K.aG),new B.v(h.x,K.bt),new B.v(h.y,K.bt),new B.v(h.z,K.aG)],y.U),0,y.b),w=J.Q(x.a),x=x.b,v=new H.a1(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gG()):B.N(B.a_())
t=u.a
s=u.b
u=h.a.c.b.b
g.push(new E.a5f(s.a,new D.e(u).gkx()[t].a,new D.e(u).gkx()[t].b,s.b))}x=h.a.c
w=x.cy
v=B.a([],y.a)
for(r=0;r<4;++r){u=F.bJ[r].a
q=As.rJ[u]
p=new D.e(h.a.c.b.b)
v.push(new E.aqJ(new B.c4(q,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.M([p.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)))}u=h.a.c
q=u.r
p=u.ax
o=new D.e(u.b.b).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
u=u.bS(j)
n=h.a.c.bS(j)
m=B.d(h.a.c.bS(j),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=h.a.c
m=E.vj(k,new AF.aPa(4,20,new A.aW0(n,24,k),k),new A.mlS(h),!1,!1,B.d(new D.e(l.b.b).i(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k)
switch(l.r.a){case 0:n=A.p6c(h)
break
case 1:n=A.p2o(h)
break
case 2:n=A.p3y(h)
break
case 3:n=A.p3k(h)
break
default:n=k}return E.nVv(E.f57(new H.a4(new A.mlT(h),k),new O.jG(n,k),v,I.fw6,E.ovw(),new A.mlU(h),q.a,p==null,new Al.QT(o+", "+u,k,new A.mlV(h),m,k)),x.gqe(),w,g)},
$S:11}
A.mlQ.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fh(F.bl)
return null},
$S:0}
A.mlU.prototype={
$1(d){return this.a.bq(F.bJ[d])},
$S:2}
A.mlT.prototype={
$2(d,e){var x,w=null,v="Add entry",u="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",t="\u8a18\u9332\u3092\u8ffd\u52a0",s="Eintrag hinzuf\xfcgen",r=this.a,q=r.a
if(e.b<120){q=q.c.b.b
x=new D.e(q).i(v,u,t,s)
q=new D.e(q).i(v,u,t,s)
x=E.Tn(E.qt(W.e4,w,A.lN3(r),!0,q,w),x)
r=x}else{r=A.lN3(r)
r=E.yR(!1,B.d(new D.e(q.c.b.b).i(v,u,t,s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),W.e4,!1,w,r)}return r},
$S:963}
A.mlV.prototype={
$0(){return this.a.bq(F.mJ)},
$S:0}
A.mlS.prototype={
$0(){return this.a.bq(F.mJ)},
$S:0}
A.l_j.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfC().b,u=new A.l_k(w),t=new A.l_l(v),s=t.$1(C.ag),r=t.$1(C.J),q=x
switch(v.a.a){case 0:break
case 1:q=C.ag
break
case 2:q=C.J
break}return E.nV3(q,new A.l_g(w,v),r,!1,x,new B.m8(v.b.b,x,x),x,new A.l_h(u),new A.l_i(u),M.hU,s,"Stint")},
$S:z+57}
A.l_k.prototype={
$1(d){var x=this.a
return new A.cq5(x.gfC(),x.e)},
$S:7}
A.l_l.prototype={
$1(d){var x=this.a,w=E.oxs(x.r,x.f,d)
if(x.c){x=w.b
return E.Tm(w.b2,w.c7,w.Y,w.L,w.dR,w.cN,w.CW,w.at,w.rx,w.y1,w.c6,w.fl,w.k3,w.p1,w.x1,w.a,w.A,null,w.f,w.y2,w.aJ,Aq.ik,w.b3,w.a8,w.am,w.U,w.e,w.e8,w.as,w.k2,w.w,w.z,w.ah,w.ch,w.fy,w.dx,w.r,w.db,w.xr,w.x2,w.cA,w.dw,w.fx,w.RG,w.Q,w.cD,w.id,w.go,w.dl,w.cK,w.bt,w.ax,w.p4,w.k4,w.R8,w.bm,w.bc,w.c0,w.bN,w.cn,w.aF,w.p2,w.fr,w.x,w.d,w.al,w.f2,w.p3,w.ef,w.cy,w.bh,w.ck,w.fX,w.cB,w.bE,w.ok,w.c3,w.aC,w.k1,w.b8,w.y,w.ay,w.dy,x,w.ry,w.bf,w.cF,w.cx,w.bQ,w.bn,w.to)}return w},
$S:z+58}
A.l_h.prototype={
$1(d){return B.a([A.nJS(this.a)],y.ci)},
$S:159}
A.l_i.prototype={
$1(d){return A.nJS(this.a)},
$S:108}
A.l_g.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.X(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.y}else q=new B.c6(q)
q=r.pe(!0,q)
r=this.a
x=B.aA(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a1(0,new B.cI(C.cV,!u,!1,!1,u,C.aP),new A.l_e(r))}e.toString
return new O.hE(s,B.hI(Bx.E9(new B5.hv(x,e,t),new A.l_f(r)),q),t)},
$S:z+39}
A.l_f.prototype={
$0(){var x=this.a.e.gbe()
return x==null?null:x.ii()},
$S:0}
A.l_e.prototype={
$0(){var x=this.a.e.gbe()
return x==null?null:x.ht()},
$S:0}
A.mB0.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:134};(function installTearOffs(){var x=a._instance_0u,w=a.installInstanceTearOff,v=a._instance_1u
var u
x(u=A.c3x.prototype,"giC","ci",5)
w(u,"gkB",0,0,null,["$1","$0"],["di","kC"],11,0,0)
v(u,"gcmX","cmY",16)
v(u=A.bup.prototype,"gkb","d3",54)
x(u,"gir","ht",4)
x(u,"giy","ek",5)
x(u,"glf","ii",4)})();(function inheritance(){var x=a.inheritMany
x(B.i,[A.cHc,A.cGo,A.bty,A.c0H,A.bmn,A.KE,A.bpf,A.c90,A.clv,A.Xt,A.duL,A.duz,A.ehk,A.aW0])
x(B.dW,[A.f5A,A.f37,A.iNw,A.iNx,A.iLx,A.iNV,A.iQU,A.ip8,A.ipt,A.iph,A.ipf,A.ipg,A.mfJ,A.mg3,A.lyu,A.lxO,A.lCK,A.lCL,A.lCM,A.lCN,A.lCO,A.lCP,A.lp0,A.lp1,A.loD,A.lp2,A.lnv,A.ln8,A.lnw,A.lnx,A.lzS,A.lzG,A.lz7,A.lzj,A.ly8,A.luy,A.lve,A.lvf,A.mzO,A.lRX,A.lLP,A.lLR,A.lNh,A.lMv,A.lNq,A.lRa,A.lRb,A.lKB,A.lKc,A.lOf,A.lOd,A.lOc,A.lOb,A.lOa,A.jRk,A.iWx,A.iWw,A.iWv,A.m8e,A.m50,A.m4Y,A.m4X,A.m18,A.m1i,A.m3y,A.m3z,A.lZI,A.mng,A.mnh,A.mnj,A.moG,A.mlQ,A.mlV,A.mlS,A.l_f,A.l_e])
x(B.dc,[A.f5z,A.f36,A.iOP,A.iOQ,A.iM6,A.iOh,A.iU5,A.iQV,A.iQW,A.iQX,A.iPt,A.iPu,A.iQY,A.iQZ,A.iR0,A.iR1,A.iR2,A.iR3,A.ipq,A.ipw,A.ipm,A.ipn,A.med,A.ks7,A.lG1,A.lG_,A.lFN,A.lEH,A.lEG,A.lEE,A.lEF,A.lA8,A.lyE,A.lBJ,A.lCJ,A.lBj,A.lBh,A.lBg,A.lBf,A.lBe,A.lnt,A.lnu,A.lzi,A.lDl,A.lDm,A.lwX,A.lsY,A.lra,A.lsZ,A.lr9,A.lt_,A.lr8,A.lt0,A.lr7,A.lt1,A.lr6,A.lt2,A.lr5,A.lt4,A.lr4,A.lvC,A.luJ,A.lvB,A.luK,A.mAk,A.mAj,A.mAl,A.mzN,A.lRW,A.lL7,A.lL5,A.lMJ,A.lMI,A.lRw,A.lKS,A.lKm,A.lKb,A.lKl,A.lQw,A.lQy,A.lQz,A.lQA,A.lQB,A.lQC,A.lQD,A.lQE,A.lQF,A.lQH,A.lQQ,A.lOE,A.lOF,A.lOG,A.jRt,A.iX1,A.iX2,A.iX3,A.m6w,A.m52,A.m51,A.m6x,A.m5_,A.m6y,A.m6z,A.m6A,A.m6B,A.m6C,A.m6D,A.m4V,A.m4W,A.m7B,A.lZk,A.m0G,A.m1K,A.m1j,A.m_Y,A.jYj,A.mo0,A.mnI,A.mlU,A.l_k,A.l_l,A.l_h,A.l_i,A.mB0])
x(B.k,[A.c3e,A.aZK,A.aY5,A.aWO,A.bUB,A.cq5])
x(B.m,[A.c3x,A.esd,A.ccT,A.c40,A.bup,A.ehc])
x(B.dX,[A.iMM,A.iMN,A.iM7,A.iN8,A.iN9,A.iUd,A.iTR,A.iR5,A.iR4,A.iTy,A.ipz,A.mfn,A.meM,A.mec,A.lFy,A.lFj,A.lEC,A.lDR,A.lBF,A.lCR,A.lpC,A.lDu,A.lws,A.lwt,A.lw_,A.ltW,A.lvd,A.ms3,A.lRE,A.lLQ,A.lQG,A.lOH,A.iXp,A.m7a,A.m6F,A.m0H,A.m0I,A.m0J,A.m3I,A.iFf,A.iEv,A.mmj,A.mlT,A.l_j,A.l_g])})()
B.cF(b.typeUniverse,JSON.parse('{"bty":{"i":[],"b":[]},"cHc":{"i":[],"b":[]},"cGo":{"i":[],"b":[]},"c3e":{"k":[],"b":[]},"aZK":{"k":[],"b":[]},"bmn":{"i":[],"b":[]},"aY5":{"k":[],"b":[]},"aWO":{"k":[],"b":[]},"c40":{"m":["aWO"]},"Xt":{"i":[],"b":[]},"bup":{"m":["cq5"]},"bUB":{"k":[],"b":[]},"cq5":{"k":[],"b":[]},"c3x":{"m":["c3e"]},"c0H":{"i":[],"b":[]},"esd":{"m":["aZK"]},"ccT":{"m":["aY5<1>"]},"KE":{"i":[],"b":[]},"bpf":{"i":[],"b":[]},"c90":{"i":[],"b":[]},"clv":{"i":[],"b":[]},"duL":{"i":[],"b":[]},"duz":{"i":[],"b":[]},"ehk":{"i":[],"b":[]},"aW0":{"i":[],"b":[]},"ehc":{"m":["bUB"]}}'))
var y=(function rtii(){var x=B.L
return{Q:x("eY"),u:x("fN"),x:x("b3J"),q:x("GL<er>"),j:x("GL<ep>"),W:x("Cf<l>"),D:x("Cf<e2>"),E:x("Cf<e0>"),k:x("aZ"),I:x("e8"),J:x("o<fN>"),Z:x("o<f>"),v:x("o<Ti>"),V:x("o<Tj>"),a:x("o<aqJ>"),o:x("o<a5b>"),K:x("o<GL<er>>"),A:x("o<GL<ep>>"),d:x("o<Cf<l>>"),F:x("o<Cf<e2>>"),f:x("o<Cf<e0>>"),g:x("o<Tl>"),m:x("o<a5d>"),d9:x("o<a5f>"),R:x("o<fy>"),B:x("o<dA>"),e:x("o<cH>"),aa:x("o<dh>"),c:x("o<c0>"),C:x("o<eo>"),U:x("o<+(dR<m<k>>,jF)>"),ci:x("o<da<@>>"),s:x("o<l>"),T:x("o<fM>"),p:x("o<b>"),L:x("o<bj?>"),Y:x("o<b(y)>"),n:x("dA"),r:x("aq<fr>"),z:x("aq<m<k>>"),c1:x("aq<c40>"),t:x("aq<bup>"),w:x("eZ"),aw:x("er"),aP:x("eB"),b:x("+(dR<m<k>>,jF)"),P:x("+id,name(l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aZ,x,l,+(l,l,l,l),l,x)"),cl:x("hd"),aV:x("ef"),N:x("l"),G:x("by"),b9:x("ep"),cL:x("e2"),b3:x("e0"),aF:x("lX<l>"),O:x("aB<l>"),l:x("b"),as:x("aE<D?>"),h:x("b(y)"),y:x("y"),i:x("t"),S:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.bbk=new A_.pV(Am.a3a,C.p)
I.ckn=new E.aqQ(null,56,null)
I.cko=new E.aqR(20,null,null,null)
I.evL=new N.f_(K.aG,K.c2,4,8,200,K.c3,!1,520)
I.fth=new A.c90(!0,10,AY.l7)
I.ftn=new A.KE(AI.xw,null)
I.ftv=new A.KE(An.vr,B2.p5)
I.ftG=new A.KE(Ao.vp,null)
I.fw6=new A.ehk(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pIA","oCP",()=>{var w,v,u,t,s=B.a([],B.L("o<p0>"))
for(w=$.nPH(),v=w.length,u=0;u<w.length;w.length===v||(0,B.F)(w),++u){t=w[u]
s.push(O.wB(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["MzgJ64FeYAoDjcx3o+F3Q0lipMA="]=a.current})($__dart_deferred_initializers__);