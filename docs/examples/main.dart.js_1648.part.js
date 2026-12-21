((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ap,A4,Aq,Ar,H,V,W,As,A5,Z,At,Au,Av,Aw,Ax,A6,A7,Ay,S,X,Az,AA,AB,AC,AD,AE,AF,A={d0d:function d0d(d,e,f,g,h){var _=this
_.c0=d
_.bN=e
_.ck=f
_.cN=null
_.A$=g
_.b=_.dy=null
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
_.dx=$},hhs:function hhs(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},d0r:function d0r(){},ch4:function ch4(){},cHw:function cHw(d,e,f){this.e=d
this.c=e
this.a=f},
of0(d){var x,w,v,u,t,s=null,r=Q.wG(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new E.e(r).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(r).aP(q)
w=new E.e(d.a.c.b.b).n4(q)
v=p===0
u=v?s:new E.e(d.a.c.b.b).aP(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=L.e_
break A}t=L.f3
break A}r=A.nAd(u,v?s:new E.e(d.a.c.b.b).i("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new E.e(x).i("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new E.e(x).aP(o)
u=new E.e(d.a.c.b.b).n4(o)
return B.a([r,A.nAd(s,s,new E.e(d.a.c.b.b).qA(n),w,s,x,u)],y.cl)},
oZh(d){var x,w,v,u=null,t=d.a.c.glz().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new E.e(w).i("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new E.e(w).pS(x.gq8(),t)
x=A.nAd(u,u,new E.e(d.a.c.b.b).i("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
oeG(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wE(d.a.c),s=d.a.c,r=s.b.b,q=new E.e(r).i(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new E.e(r).i(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new E.e(r).glt()
s=Q.wF(s)
return B.h(B.a([D.awo(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),D.cNG(new D.bHB(t.c,t.a,t.b,p,0,60,r,s,x),x,I.b1,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
oem(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new E.e(d.a.c.b.b).i(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glz().length,n=d.a,m=d.c
if(o===0){o=new E.e(n.c.b.b).i("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=D.bI(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.bH():m).b.f,w,w,w,w,w))}else{o=new E.e(n.c.b.b).i("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=D.bI(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.bH():m).b.f,w,w,w,w,w)
n=d.a.c
m=new E.e(n.b.b).i(v,u,t,s)
n=Q.wC(n)
x=d.a.c
C.d.D(p,B.a([o,new D.bHW(n,m,new A.ks4(d),new E.e(x.b.b).glt(),Q.wD(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([D.awo(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),D.cNG(p,w,I.b1,w)],q),C.k,w,C.b,C.j,0,C.c)},
p2z(d){var x=null
return Bc.w5(B.J(x,x,x,B.ug(C.m,x,d.r,C.e7,B.va(),new A.lFW(d),x,x,C.jn,!1,x,C.jx),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lFX(d),y.H)},
ogT(d){return new A.lyt(d)},
ohm(d){var x
d.e.fP(I.dv)
x=d.a.c
new A.lA7().$1(x.c)
x.V()},
lqq(d){var x=0,w=B.ah(y.H)
var $async$lqq=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=2
return B.a9(d.bO(),$async$lqq)
case 2:if(f&&d.c!=null)d.a.c.po()
return B.af(null,w)}})
return B.ag($async$lqq,w)},
p1s(d){return new A.lxZ(d)},
p1O(d){return new A.lyC(d)},
lAx(d,e){var x=0,w=B.ah(y.H),v,u
var $async$lAx=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:x=e===F.dD&&d.a.c.ax!=null?3:4
break
case 3:x=5
return B.a9(d.bO(),$async$lAx)
case 5:if(!g||d.c==null){x=1
break}d.a.c.cY(null)
case 4:u=d.a.c
u.y=e
u.V()
case 1:return B.af(v,w)}})
return B.ag($async$lAx,w)},
p27(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=d.a.c,i=j.c,h=j.gj6(),g=J.hq(d.a.c.as.a[6])&&i.gnB()
j=d.a.c
x=j.b.b
w=B.d(new E.e(x).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
v=new E.e(x).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe")
u=y.p
t=D.b7B(B.a([D.cNQ(Z.aDx,k,A.p1s(d),k,v),D.cNQ(Bj.vs,k,j.ge0(),k,new E.e(x).i("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.giP()],u),k,w)
w=d.a.c.b.b
w=B.a([D.nZJ(d.e,new E.e(w).i("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.lCA(d),new E.e(w).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aK(new A.lCB(d,f),k)],u)
if(f){j=new E.e(d.a.c.b.b).i("View","\u0637\u0631\u064a\u0642\u0629 \u0627\u0644\u0639\u0631\u0636","\u8868\u793a","Ansicht")
x=B.a([],y.z)
for(v=y.B,s=0;s<2;++s){r=N.jk[s]
q=new E.e(d.a.c.b.b)
x.push(new D.Bf(r,new B.M([q.i("List","\u0642\u0627\u0626\u0645\u0629","\u30ea\u30b9\u30c8","Liste"),q.i("Table","\u062c\u062f\u0648\u0644","\u8868","Tabelle")][r.a],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),v))}v=d.a.c.y
w.push(new B.a7(C.C,k,k,D.fwB(!1,A.p1O(d),x,v,j,y.b9),k))}if(i.giJ()>0){j=B.a([],u)
x=i.a
if(x!==F.fy)j.push(D.nZu(B.d(new E.e(d.a.c.b.b).tz(x),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new A.lCC(d),!0))
for(x=i.d,x=x.gaM(x);x.B();){v=x.gG()
j.push(new D.a_o(new B.M(d.a.c.bR(v),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),!0,new A.lCD(d,v),k))}for(x=i.e,x=x.gaM(x);x.B();){v=x.gG()
j.push(new D.a_o(new B.M(d.a.c.bS(v),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),!0,new A.lCE(d,v),k))}for(x=i.f,x=x.gaM(x);x.B();){v=x.gG()
q=new E.e(d.a.c.b.b)
j.push(new D.a_o(new B.M([q.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),q.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),q.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][v.a],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),!0,new A.lCG(d,v),k))}w.push(Ag.hJ(j,I.at,C.x,8,8))}if(d.a.c.e)w.push(A.p0o(d))
j=d.a
if(g){x=j.c
v=new E.e(x.b.b).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
p=v
v=x
x=p}else{x=j.c
v=new E.e(x.b.b).i("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
p=v
v=x
x=p}x=B.d(x,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
v=v.b
if(g){j.toString
j=new E.e(v.b).i("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck.")}else{j.toString
j=new E.e(v.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an.")}j=B.d(j,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
u=B.a([],u)
if(g){v=A.ogT(d)
u.push(D.ky(B.d(new E.e(d.a.c.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,v))}o=D.awt(u,k,j,O.Gc,x)
j=d.a.c
if(j.Q!==N.eb){x=B.aM(w,y.l)
x.push(d.jZ(new A.lCH(o)))
return D.nAc(A.awn(B.h(x,C.k,k,C.b,C.j,12,C.c),k,!1,!0,t),j.ge0())}j=d.c
j.toString
n=B.X(j,k,y.w).w
j=n.a.a
if(j>=1024)m=32
else m=j>=600?24:16
j=d.c
j.toString
j=D.bI(j)
if(j==null)j=$.bH()
x=d.c
x.toString
x=D.bI(x)
if(x==null)x=$.bH()
l=D.iR(j.a,x.d.a.d)
x=d.c
x.toString
x=D.bI(x)
j=(x==null?$.bH():x).d.a.d
x=d.a.c
return D.nAc(A.awn(new H.a4(new A.lCI(m,d,n,w,h,o,e,l,new B.ao(j,j)),k),k,!0,!1,t),x.ge0())},
p0o(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.ogj(d,X.fB(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,D.fxh(B.d(new E.e(m.b.b).oQ(X.fB(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,O.Ln),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=G.bh(I.L,B.a([m,D.F7(Aq.vr,p,x.goP(),p,new E.e(x.b.b).i("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"))],w),I.ax,C.x,I.L,8,8,p)
m=new E.e(d.a.c.b.b).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],y.P)
for(u=y.aF,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mz(o)
q.D(0,r.d)
r=new X.lX(q,u).gag(0)===0?p:s.d
v.push(new D.LZ(s.a,r,s.e,p))}return G.bh(I.f5,B.a([x,D.nA6(!0,v,m)],w),I.ax,C.x,I.L,8,8,p)},
p0G(d,e){var x,w,v,u,t,s,r=null,q=e.a,p=y.N,o=B.bZ([q],p),n=d.a.c
if(n.e)x=X.fB(n.d,p).a.k(0,q)
else{p=n.ax
x=(p==null?r:p.c.a)===q}p=d.a.c
if(p.e)p=B.aS(x?Au.tP:Ae.pt,r,r,r,r,r,r,r,r,r,r,r,r,r)
else p=new B.a5(!0,new D.F6(p.bS(e.e),r,32,r,r),r)
n=d.a.c
w=B.d(E.az(e.b,n.b.b),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
n=n.bR(e.d)
v=d.a.c.b.b
u=v===F.ab?"\u060c ":" \xb7 "
v=B.d(n+u+new E.e(v).fO(e.f),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
q=d.a.c.e?r:A.p0Q(d,o,q)
t=D.yX(!1,p,24,new A.loY(d,e),x,!1,r,v,w,q,r)
q=d.a
if(e.y){p=q.c
n=new E.e(p.b.b).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
s=n
n=p
p=s}else{p=q.c
n=new E.e(p.b.b).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=n
n=p
p=s}p=B.d(p,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=B.aS(S.de,r,r,r,r,r,r,r,r,r,r,r,r,r)
q.toString
return D.nZM(t,B.a([new D.Pp(p,new A.loZ(d,o,e),w,!1),new D.Pp(B.d(new E.e(n.b.b).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),new A.lp_(d,o),B.aS(Ai.nB,r,r,r,r,r,r,r,r,r,r,r,r,r),!0)],y.ad))},
ogj(d,e){var x,w,v,u=null,t=e.gfd(e)&&J.mI(d.a.c.as.a[6],new A.lnn(e)).cM(0,new A.lnp()),s=d.a
if(t){x=s.c
w=new E.e(x.b.b).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=s.c
w=new E.e(x.b.b).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=D.cNT(B.aS(S.de,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,x,new A.lnq(d,e,t))
s.toString
w=w.b.b
s=B.d(new E.e(w).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
s=D.cNT(B.aS(B4.Gm,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,s,new A.lnr(d,e))
w=B.d(new E.e(w).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
return B.a([x,s,D.cNT(B.aS(Ai.nB,u,u,u,u,u,u,u,u,u,u,u,u,u),!0,w,new A.lns(d,e))],y.Z)},
p0Q(d,e,f){var x=new E.e(d.a.c.b.b).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.nZD(!0,new A.lpO(d,f),A.ogj(d,e),x)},
bsT(d,e,f){var x=0,w=B.ah(y.H),v,u,t
var $async$bsT=B.ai(function(g,h){if(g===1)return B.ae(h,w)
for(;;)switch(x){case 0:u=d.a.c.ax
t=e.k(0,u==null?null:u.c.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.a9(d.bO(),$async$bsT)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.af(v,w)}})
return B.ag($async$bsT,w)},
oha(d,e){return A.bsT(d,e,new A.lzR(d,e))},
en3(d,e){var x=0,w=B.ah(y.H),v,u,t
var $async$en3=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.nJC(null,new A.lzg(d),new E.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$en3)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.a9(A.bsT(d,e,new A.lzh(d,e,u)),$async$en3)
case 5:case 4:return B.af(null,w)}})
return B.ag($async$en3,w)},
p1a(d,e){var x=d.a.c,w=new A.lwV(x.c,d)
if(!e)return w.$1(A.p1A(d))
return D.nZF(new A.lwn(w),new A.lwo(d),new E.e(x.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),520)},
ogI(d,e,f,g){return new H.a4(new A.ltL(d,e,f,g),null)},
lum(d){var x=0,w=B.ah(y.H),v,u,t
var $async$lum=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=d.a.c.c.mS()
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.nJC(new A.lvz(d,u),new A.lvA(d,u),new E.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lum)
case 2:return B.af(null,w)}})
return B.ag($async$lum,w)},
p1A(d){return new A.ly7(d)},
p8j(d){return new H.a4(new A.ms0(d),null)},
nJC(d,e,f,g,h,i){var x,w,v=null
if(B.X(g,C.a2,y.w).w.a.a<600){x=B.d(h,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=d==null?v:new A.mAf(d,i)
return D.eBS(new A.mAh(e),g,w,x,i)}return D.eBR(new A.mAi(d,h,e,f,i),g,i)},
p04(d){var x,w,v,u,t=null,s=d.gj6(),r=d.c.a===F.qN?50:t,q=B.a([],y.Y)
for(x=0;x<5;++x){w=N.xF[x]
v=M.acC(d,w)
u=w==="title"?3:2
q.push(new A.emE(d,u,w,"",t,v,w==="estimate"))}s=B.aM(s,y.G)
s=new A.emP(d,"",t,q,t,!0,new A.ll7(),s,r,B7.ep,B.al(y.ax),$.a6())
s.JZ()
return s},
p3w(d){var x,w,v,u,t=null,s=d.a.c.w,r=y.p,q=B.a([],r)
for(x=0;x<2;++x){w=Ab.eY[x]
v=new E.e(d.a.c.b.b)
q.push(new B.M([v.i("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.i("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))}u=D.nAf(new A.lS9(d),s.a,q)
q=B.d(new E.e(d.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
q=D.b7B(B.a([d.giP()],r),t,q)
r=d.c
r.toString
r=B.X(r,C.a2,y.w).w
return A.awn(A.nHh(d,d.jZ(new A.lRT(u,d,s))),t,r.a.a>=1024,!0,q)},
ohN(d){var x=null,w=d.a.c,v=new E.e(w.b.b).qR(w.at)
w=d.a.c.b.b
return G.C(B.a([D.F7(A7.Cx,x,new A.lLI(d),x,new E.e(w).i("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),G.R(B.J(x,x,x,new B.a5(!0,new H.a4(new A.lLJ(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),1),D.F7(A7.LE,x,new A.lLK(d),x,new E.e(w).i("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,8,x,x)},
p2U(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=a5.c
a4.toString
a4=D.bI(a4)
if(a4==null)a4=$.bH()
x=a5.a.c
w=x.at
v=x.mM(w)
x=a5.c
x.toString
x=B.S(x,C.z)
x=x==null?a3:x.gS()
u=(x==null?C.y:x).Z(1)>=1.6
if(v.length===0)return D.awt(C.ay,AC.vq,a3,O.Gc,B.d(new E.e(a5.a.c.b.b).i("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))
x=a5.a.c.q2(w,a6)
t=B.a([],y.Q)
for(s=a5.a.c.nH(w),r=s.length,q=y.p,p=y.R,a4=a4.a.dx,o=0;o<s.length;s.length===r||(0,B.F)(s),++o){n=s[o]
m=new E.e(a5.a.c.b.b).nG(n)
if(u)l="\n"
else l=a5.a.c.b.b===F.ab?"\u060c ":" \xb7 "
k=a5.a.c
k=new E.e(k.b.b).aP(k.hx(w)[B.b9(n)-1])
l=B.a([new B.bS(l+k,a3,a3,C.a3,a3,a3,a3,a3,a3,a3,new B.aH(!0,a4,a3,a3,a3,a3,a3,C.aF,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))],p)
k=B.a([],q)
for(j=C.d.gaM(v),i=new B.mm(j,new A.lL1(n));i.B();){h=j.gG()
g=a5.a.c.b.b
f=h.a
e=E.az(f[3],g)
g=new E.e(g).fQ(f[5])
d=new E.e(a5.a.c.b.b).fQ(f[1])
a0=a5.a.c
a1=a0.b.b===F.ab?"\u060c ":" \xb7 "
a0=a0.bR(f[4])
a2=u?"\n"+new E.e(a5.a.c.b.b).aP(f[1]-f[5]):""
f=u?a3:new B.M(new E.e(a5.a.c.b.b).aP(f[1]-f[5]),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
k.push(new D.F8(new B.M(e,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new B.M(g+"\u2013"+d+a1+a0+a2,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),a3,a3,f,a3,!1,a3,!1,a3,24,a3))}t.push(new D.Pj(new B.M(a3,new B.bS(m,l,a3,C.a3,a3,a3,a3,a3,a3,a3,a3),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),B.h(k,C.k,a3,C.b,C.j,0,C.c),!1,a3,n,a3))}return D.nZo(t,x,Bs.dI,!0,new A.lL2(a5,w),y.k)},
lMi(d){var x=0,w=B.ah(y.H),v,u,t
var $async$lMi=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=new B.aq(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.nJC(new A.lMF(d,u),new A.lMG(d,u),new E.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lMi)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
D.eBT(t,B.d(new E.e(d.a.c.b.b).i("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.af(null,w)}})
return B.ag($async$lMi,w)},
ohW(d){return new A.lNf(d)},
p33(d){return new A.lNp(d)},
lQZ(d){var x=0,w=B.ah(y.H),v
var $async$lQZ=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.a9(D.eBR(new A.lRv(d),v,y.y),$async$lQZ)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fh(F.bl)}return B.af(null,w)}})
return B.ag($async$lQZ,w)},
p3i(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="System",d="Anzeigedichte",a0="Standard",a1="Weekly target",a2="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a3="Wochenziel",a4=a8.a.c,a5=a4.b,a6=new A.lQL(),a7=new E.e(a5.b).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
a4=a4.bS("maya")
x=B.d(a8.a.c.bS("maya"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
w=a8.a.c.b.b
x=D.yX(!1,new D.F6(a4,g,32,g,g),24,g,!1,g,g,B.d(new E.e(w).i(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),x,g,g)
w=B.d(new E.e(w).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=y.p
v=D.DL(B.a([x,D.yX(!0,Be.Gs,24,A.p33(a8),!1,!1,g,g,w,g,g)],a4),g,a7,g)
a7=a8.a.c.b.b
w=new E.e(a7).i("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a7=new E.e(a7).i("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a5.a
u=B.a([],y.ak)
for(t=y.V,s=0;s<3;++s){r=N.iT[s]
q=new E.e(a8.a.c.b.b)
u.push(new D.rX(r,new B.M([q.i(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),q.i("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),q.i("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][r.a],g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}a7=a6.$1(D.b7w(u,a7,new A.lQg(a5),x,y.h))
x=a8.a.c.b.b
u=new E.e(x).i("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=a5.d
if(t==null)t=0
q=y.u
x=B.a([new D.rX(0,B.d(new E.e(x).i(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q)],y.cT)
for(p=[1,1.5,2],s=0;s<3;++s){o=p[s]
n=new E.e(a8.a.c.b.b)
m=n.cR(C.i.a3(o*100))
l=m+"%"
x.push(new D.rX(o,new B.M(n.i(l,m+"\u066a",l,m+"\xa0%"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q))}x=a6.$1(D.b7w(x,u,new A.lQh(a5),t,y.bk))
u=new E.e(a8.a.c.b.b).i("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
t=a5.b
q=B.a([],y.bG)
for(p=y.q,s=0;s<4;++s){k=F.ic[s]
q.push(new D.rX(k,new B.M(k.c,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),p))}u=a6.$1(D.b7w(q,u,new A.lQi(a5),t,y.aa))
t=a8.a.c.b.b
q=D.a67(new E.e(t).i("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d),!0)
p=a5.c
n=new E.e(t).i("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d)
l=y.J
j=D.DL(B.a([a7,x,u,a6.$1(B.h(B.a([q,D.fwB(!0,new A.lQj(a5),B.a([new D.Bf(!1,B.d(new E.e(t).i(a0,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a0),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l),new D.Bf(!0,B.d(new E.e(t).i("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l)],y.j),p,n,y.y)],a4),C.k,g,C.b,C.j,5,C.c))],a4),0,w,g)
w=a8.a.c.b.b
n=new E.e(w).i(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3)
p=a5.e
i=D.DL(B.a([a6.$1(D.nZI(new A.lQk(a8),5,60,5,new A.lQl(a5),new E.e(w).i(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),p/60))],a4),g,n,g)
n=a8.a.c.b.b
p=new E.e(n).i("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
h=D.DL(B.a([D.yX(!1,AE.xw,24,g,!1,g,g,g,B.d(new E.e(n).i("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g)],a4),g,p,g)
p=B.d(new E.e(a8.a.c.b.b).i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=D.b7B(B.a([a8.giP()],a4),g,p)
a4=a8.c
a4.toString
a4=B.X(a4,C.a2,y.w).w
return A.awn(A.nHh(a8,new H.a4(new A.lQn(v,i,h,j),g)),g,a4.a.a>=1024,!0,p)},
oiq(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.y:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===F.ab?"\u060c ":" \xb7 "
return x},
p69(d){var x=null,w=d.a.c.b.b,v=B.d(new E.e(w).i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
v=D.b7B(B.a([D.F7(Bk.Cw,x,d.giy(),x,new E.e(w).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new H.cm(d.giP(),d.Q)],y.p),x,v)
w=d.c
w.toString
w=B.X(w,C.a2,y.w).w
return A.awn(A.nHh(d,d.jZ(new A.m8b(d))),x,w.a.a>=1024,!0,v)},
nHh(d,e){var x,w,v,u=null,t=d.c
t.toString
x=y.w
if(!(B.X(t,C.a2,x).w.a.a>=1024))return e
t=d.c
t.toString
w=B.X(t,u,x).w
x=w.a.a
if(x>=1024)v=32
else v=x>=600?24:16
return new B.a7(C.M,u,1,new B.r(new B.B(0,1136+2*v,0,1/0),new B.n(new B.K(v,24,v,32+w.r.d),e,u),u),u)},
p4Q(d,e,f,g,h){var x,w,v=null,u=new A.lZe(d),t=new A.lZf(),s=e.e
s.toString
s=D.awo(B.d(s,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
x=f.e
x.toString
w=y.p
x=B.a([t.$2(s,D.awo(B.d(x,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)))],w)
s=d.y
if(h)x.push(new Y.fY(B.a([B.fJ(g==null?u.$1(e):B.h(B.a([g,u.$1(e)],w),C.k,v,C.cF,C.j,12,C.c),s,v,v),u.$1(f)],w),0,24,v))
else x.push(t.$3$level(B.fJ(g==null?u.$1(e):B.h(B.a([g,u.$1(e)],w),C.k,v,C.b,C.j,12,C.c),s,v,v),u.$1(f),!1))
return B.h(x,C.k,v,C.b,C.j,0,C.c)},
p5e(d,e){var x,w,v,u=null,t=d.c
t.toString
x=D.bI(t)
if(x==null)x=$.bH()
t=d.c
t.toString
w=B.ay(t,!0)
t=D.bI(t)
t=(t==null?$.bH():t).w.gon()
v=d.c
v.toString
v=D.bI(v)
return w.dQ(P.tO(u,u,x.a.k4,u,u,new A.m_h(x,e),u,u,!0,u,1,!1,new P.co(t.a,(v==null?$.bH():v).w.gon().b),u,u,u,1400,y.N))},
p5x(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.as.a[7],i=k.jx("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gjg()
v=B.aN(w).l("aX<1>")
u=B.aM(new B.aX(w,new A.m0B(j),v),v.l("ba.E"))
w=d.c
w.toString
w=D.bI(w)
t=(w==null?$.bH():w).a
w=d.c
w.toString
w=D.bI(w)
s=(w==null?$.bH():w).b
r=B.hX(d.a.c.as.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gS()
q=(w==null?C.y:w).Z(1)
w=new A.m_X(d,j,s,x,t)
v=d.c
v.toString
v=D.bI(v)
v=D.iR(t,(v==null?$.bH():v).d.a.d)
p=d.a.c.b.b===F.ab?1:2.5
o=C.i.F(q,1,1.35)
p=B.et(B.b8(new D.kI(l,x?D.y3(t,l):D.iR(t,l),l,l),10*o,AY.nO),new B.p(0,p*q),!0)
o=d.a
o=x?new E.e(o.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new E.e(o.c.b.b).i("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
n=x?t.cy:t.dx
m=y.p
n=G.C(B.a([p,new G.at(1,C.R,B.d(o,AZ.mv,l,l,l,l,l,l,l,l,s.e.u(n),l,l,l,l,l),l)],m),C.h,l,C.b,C.j,8,l,l)
p=i==null?l:i.a
o=d.c
o.toString
o=P.bW(o)!==L.ac?C.ae:AR.iM
p=B.a([n,P.fu(new A.m0C(x,d,i,s),l,C.dt,o,new H.aB(p,y.cb),l,new B.ki(t.dx,t.db),y.d1)],m)
if(x)p.push(B.d(d.a.c.bR(i.d)+A.oiq(d)+new E.e(d.a.c.b.b).oR(j.a),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))
else{if(r!=null){o=r.a
o=o[1]===F.lw&&o[3]==="maya"}else o=!1
if(o){o=d.a.c
p.push(B.d(new E.e(o.b.b).ln(r,o.bS(r.a[3])),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))}else if(u.length===0)p.push(B.d(new E.e(d.a.c.b.b).i("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))}if(x){o=d.a.c.hZ(F.ec)
p.push(M.i_(new A.m0D(d,s),d.a.c.a.f.$0(),o,y.k))}p=B.h(p,C.k,l,C.b,C.j,4,C.c)
o=d.a
if(k)k=w.$1(o.c.a.f.$0())
else{k=o.c.hZ(C.eW)
k=M.i_(new A.m0E(w),d.a.c.a.f.$0(),k,y.k)}return new H.a4(new A.m0F(q,d,u,new A.m17(x,d,q,u,t),x,new D.fO(v,new B.n(A4.nz,B.h(B.a([p,k],m),C.k,l,C.cF,C.j,8,C.c),l),AW.lv)),N.ja)},
p5T(d){var x,w=$.ds(),v=B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0),u=d.a.c.jl(v),t=d.a.c.hx(v)
w=d.c
w.toString
w=D.bI(w)
if(w==null)w=$.bH()
x=d.c
x.toString
x=D.bI(x)
if(x==null)x=$.bH()
return new H.a4(new A.m3H(d,u,t,new A.m3W(w.a,x.b)),null)},
p4Z(d,e){var x,w,v,u,t=null,s=d.a.c,r=s.as.a[7]
r=r==null?t:r.b
x=e.a
w=r===x
v=s.bR(e.d)
u=w?v+A.oiq(d)+new E.e(d.a.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):v
return P.bF(t,!1,new A.lZG(d,e,u,w),e.y,t,!0,t,!0,t,t,!1,new H.aB("plan-"+x,y.O),!0,C.r,!1,t,t,t,new A.lZH(d,e),t,L.eo,!1,t,E.az(e.b,d.a.c.b.b)+", "+u,t,t,t,t)},
nmy(d){var x=0,w=B.ah(y.l),v
var $async$nmy=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9(D.ov4(),$async$nmy)
case 3:v=new A.bUE(d,null)
x=1
break
case 1:return B.af(v,w)}})
return B.ag($async$nmy,w)},
nJR(d){return AI.Ab(new A.mB_(d),C.ae,null,C.ae,y.H)},
c3b:function c3b(d,e,f){this.c=d
this.d=e
this.a=f},
c3u:function c3u(){var _=this
_.e=_.d=$
_.c=_.a=null},
iMG:function iMG(d){this.a=d},
iMH:function iMH(d){this.a=d},
iOJ:function iOJ(d){this.a=d},
iOL:function iOL(d){this.a=d},
iNq:function iNq(d,e){this.a=d
this.b=e},
iNr:function iNr(d,e,f){this.a=d
this.b=e
this.c=f},
iM0:function iM0(d,e){this.a=d
this.b=e},
iM1:function iM1(d,e,f){this.a=d
this.b=e
this.c=f},
iLu:function iLu(d,e){this.a=d
this.b=e},
iOe:function iOe(d,e,f){this.a=d
this.b=e
this.c=f},
iNS:function iNS(d,e){this.a=d
this.b=e},
iUa:function iUa(d,e){this.a=d
this.b=e},
iTO:function iTO(d,e,f){this.a=d
this.b=e
this.c=f},
iQp:function iQp(d){this.a=d},
iQd:function iQd(d,e){this.a=d
this.b=e},
iQe:function iQe(d){this.a=d},
iQf:function iQf(d,e){this.a=d
this.b=e},
iQg:function iQg(d,e){this.a=d
this.b=e},
iQo:function iQo(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iPp:function iPp(d,e){this.a=d
this.b=e},
iPq:function iPq(d,e){this.a=d
this.b=e},
iQh:function iQh(d,e){this.a=d
this.b=e},
iQj:function iQj(d,e){this.a=d
this.b=e},
iQk:function iQk(d,e){this.a=d
this.b=e},
iQl:function iQl(d,e){this.a=d
this.b=e},
iQm:function iQm(d,e){this.a=d
this.b=e},
iQn:function iQn(d){this.a=d},
c0G:function c0G(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
ip2:function ip2(d,e){this.a=d
this.b=e},
ioT:function ioT(d,e){this.a=d
this.b=e},
ioN:function ioN(d,e){this.a=d
this.b=e},
ioI:function ioI(d,e){this.a=d
this.b=e},
ioH:function ioH(d,e){this.a=d
this.b=e},
ioJ:function ioJ(d,e){this.a=d
this.b=e},
aZH:function aZH(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
esa:function esa(){this.d=$
this.c=this.a=null},
mfk:function mfk(d,e,f,g,h,i,j,k,l){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l},
mfG:function mfG(d,e,f){this.a=d
this.b=e
this.c=f},
mg0:function mg0(d){this.a=d},
meJ:function meJ(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
me4:function me4(d,e){this.a=d
this.b=e},
me5:function me5(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
me7:function me7(d,e){this.a=d
this.b=e},
ks4:function ks4(d){this.a=d},
lFX:function lFX(d){this.a=d},
lFW:function lFW(d){this.a=d},
lFL:function lFL(d){this.a=d},
lFw:function lFw(d){this.a=d},
lFh:function lFh(d){this.a=d},
lEw:function lEw(d){this.a=d},
lEv:function lEv(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lEt:function lEt(){},
lEr:function lEr(d,e){this.a=d
this.b=e},
lDQ:function lDQ(d,e){this.a=d
this.b=e},
lEu:function lEu(d){this.a=d},
lyt:function lyt(d){this.a=d},
lA7:function lA7(){},
lxZ:function lxZ(d){this.a=d},
lyC:function lyC(d){this.a=d},
lCA:function lCA(d){this.a=d},
lBd:function lBd(d){this.a=d},
lCB:function lCB(d,e){this.a=d
this.b=e},
lBc:function lBc(d){this.a=d},
lCC:function lCC(d){this.a=d},
lBb:function lBb(){},
lCD:function lCD(d,e){this.a=d
this.b=e},
lBa:function lBa(d){this.a=d},
lCE:function lCE(d,e){this.a=d
this.b=e},
lB9:function lB9(d){this.a=d},
lCG:function lCG(d,e){this.a=d
this.b=e},
lB8:function lB8(d){this.a=d},
lCH:function lCH(d){this.a=d},
lCI:function lCI(d,e,f,g,h,i,j,k,l){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l},
lB6:function lB6(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
loY:function loY(d,e){this.a=d
this.b=e},
loZ:function loZ(d,e,f){this.a=d
this.b=e
this.c=f},
loC:function loC(d,e,f){this.a=d
this.b=e
this.c=f},
lp_:function lp_(d,e){this.a=d
this.b=e},
lnn:function lnn(d){this.a=d},
lnp:function lnp(){},
lnq:function lnq(d,e,f){this.a=d
this.b=e
this.c=f},
ln7:function ln7(d,e,f){this.a=d
this.b=e
this.c=f},
lnr:function lnr(d,e){this.a=d
this.b=e},
lns:function lns(d,e){this.a=d
this.b=e},
lpO:function lpO(d,e){this.a=d
this.b=e},
lzR:function lzR(d,e){this.a=d
this.b=e},
lzF:function lzF(d,e){this.a=d
this.b=e},
lzg:function lzg(d){this.a=d},
lz6:function lz6(d,e){this.a=d
this.b=e},
lzh:function lzh(d,e,f){this.a=d
this.b=e
this.c=f},
lwV:function lwV(d,e){this.a=d
this.b=e},
lwn:function lwn(d){this.a=d},
lwo:function lwo(d){this.a=d},
lvY:function lvY(d){this.a=d},
ltL:function ltL(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lsG:function lsG(d){this.a=d},
lr3:function lr3(d){this.a=d},
lsH:function lsH(d){this.a=d},
lr1:function lr1(d){this.a=d},
lsJ:function lsJ(d){this.a=d},
lr0:function lr0(d){this.a=d},
lsK:function lsK(d){this.a=d},
lr_:function lr_(d){this.a=d},
lsL:function lsL(d){this.a=d},
lqZ:function lqZ(d){this.a=d},
lsM:function lsM(d){this.a=d},
lqY:function lqY(d){this.a=d},
lsN:function lsN(d){this.a=d},
lqX:function lqX(d){this.a=d},
ly7:function ly7(d){this.a=d},
lvA:function lvA(d,e){this.a=d
this.b=e},
lva:function lva(d,e){this.a=d
this.b=e},
luH:function luH(d,e){this.a=d
this.b=e},
lux:function lux(d,e){this.a=d
this.b=e},
lvz:function lvz(d,e){this.a=d
this.b=e},
lvb:function lvb(d,e){this.a=d
this.b=e},
lvc:function lvc(d,e,f){this.a=d
this.b=e
this.c=f},
luI:function luI(d){this.a=d},
ms0:function ms0(d){this.a=d},
cpw:function cpw(d,e){this.a=d
this.b=e},
bu4:function bu4(d,e){this.b=d
this.a=e},
mAh:function mAh(d){this.a=d},
mAf:function mAf(d,e){this.a=d
this.b=e},
mzM:function mzM(d,e){this.a=d
this.b=e},
mAi:function mAi(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mzK:function mzK(d,e){this.a=d
this.b=e},
mzL:function mzL(d){this.a=d},
emP:function emP(d,e,f,g,h,i,j,k,l,m,n,o){var _=this
_.RG=d
_.E9$=e
_.GI$=f
_.a=g
_.b=h
_.c=i
_.d=j
_.e=k
_.f=l
_.r=0
_.w=""
_.x=null
_.y=m
_.z=n
_.as=_.Q=null
_.id$=0
_.k1$=o
_.k3$=_.k2$=0},
ll7:function ll7(){},
emE:function emE(d,e,f,g,h,i,j){var _=this
_.Q=d
_.f=e
_.a=f
_.b=g
_.c=h
_.d=i
_.e=j},
lS9:function lS9(d){this.a=d},
lRT:function lRT(d,e,f){this.a=d
this.b=e
this.c=f},
lRC:function lRC(d,e,f){this.a=d
this.b=e
this.c=f},
lLI:function lLI(d){this.a=d},
lLJ:function lLJ(d,e){this.a=d
this.b=e},
lLK:function lLK(d){this.a=d},
lL2:function lL2(d,e){this.a=d
this.b=e},
lL1:function lL1(d){this.a=d},
lNf:function lNf(d){this.a=d},
lMG:function lMG(d,e){this.a=d
this.b=e},
lMF:function lMF(d,e){this.a=d
this.b=e},
lMu:function lMu(d,e){this.a=d
this.b=e},
lNp:function lNp(d){this.a=d},
lRv:function lRv(d){this.a=d},
lR8:function lR8(d){this.a=d},
lR9:function lR9(d){this.a=d},
lQL:function lQL(){},
lQg:function lQg(d){this.a=d},
lO4:function lO4(d,e){this.a=d
this.b=e},
lQh:function lQh(d){this.a=d},
lO2:function lO2(d,e){this.a=d
this.b=e},
lQi:function lQi(d){this.a=d},
lO1:function lO1(d,e){this.a=d
this.b=e},
lQj:function lQj(d){this.a=d},
lO0:function lO0(d,e){this.a=d
this.b=e},
lQk:function lQk(d){this.a=d},
lQl:function lQl(d){this.a=d},
lO_:function lO_(d,e){this.a=d
this.b=e},
lQn:function lQn(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aWN:function aWN(d,e){this.c=d
this.a=e},
c4_:function c4_(){this.d=$
this.c=this.a=null},
iXo:function iXo(d){this.a=d},
iWZ:function iWZ(d){this.a=d},
iWu:function iWu(d,e){this.a=d
this.b=e},
iX_:function iX_(d){this.a=d},
iWt:function iWt(d,e){this.a=d
this.b=e},
iX0:function iX0(d){this.a=d},
iWs:function iWs(d,e){this.a=d
this.b=e},
m8b:function m8b(d){this.a=d},
m77:function m77(d){this.a=d},
m6e:function m6e(d){this.a=d},
m6d:function m6d(d){this.a=d},
m6f:function m6f(){},
m6g:function m6g(d){this.a=d},
m6h:function m6h(d){this.a=d},
m6j:function m6j(d,e){this.a=d
this.b=e},
m6k:function m6k(d,e){this.a=d
this.b=e},
m7A:function m7A(){},
lZe:function lZe(d){this.a=d},
lZf:function lZf(){},
m_h:function m_h(d,e){this.a=d
this.b=e},
m0B:function m0B(d){this.a=d},
m17:function m17(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m1J:function m1J(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
m1x:function m1x(d){this.a=d},
m1h:function m1h(d){this.a=d},
m1z:function m1z(d){this.a=d},
m1a:function m1a(d){this.a=d},
m1y:function m1y(d){this.a=d},
m1f:function m1f(d,e,f){this.a=d
this.b=e
this.c=f},
m1g:function m1g(d){this.a=d},
m_X:function m_X(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m0C:function m0C(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m0D:function m0D(d,e){this.a=d
this.b=e},
m0E:function m0E(d){this.a=d},
m0F:function m0F(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
m3W:function m3W(d,e){this.a=d
this.b=e},
m3H:function m3H(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lZH:function lZH(d,e){this.a=d
this.b=e},
lZG:function lZG(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
dIr:function dIr(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
jph:function jph(){},
dE9:function dE9(d,e,f){this.c=d
this.d=e
this.a=f},
jhY:function jhY(d,e){this.a=d
this.b=e},
bum:function bum(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=$
_.r=e
_.w=!1
_.x=f
_.y=g
_.z=h
_.Q=i
_.c=_.a=null},
mo_:function mo_(){},
mnF:function mnF(d){this.a=d},
mn6:function mn6(d){this.a=d},
mn8:function mn8(d){this.a=d},
mn9:function mn9(d){this.a=d},
moD:function moD(d,e){this.a=d
this.b=e},
mmg:function mmg(d){this.a=d},
mlD:function mlD(d){this.a=d},
mlH:function mlH(d){this.a=d},
mlE:function mlE(d){this.a=d},
mlF:function mlF(d){this.a=d},
mkV:function mkV(d){this.a=d},
mp_:function mp_(d){this.a=d},
bUE:function bUE(d,e){this.c=d
this.a=e},
ehe:function ehe(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
l_y:function l_y(d){this.a=d},
l_z:function l_z(d){this.a=d},
l_A:function l_A(d){this.a=d},
l_w:function l_w(d){this.a=d},
l_x:function l_x(d){this.a=d},
l_v:function l_v(d,e){this.a=d
this.b=e},
l_u:function l_u(d){this.a=d},
l_t:function l_t(d){this.a=d},
mB_:function mB_(d){this.a=d},
cq3:function cq3(d,e){this.c=d
this.a=e},
cuk:function cuk(){},
awn(d,e,f,g,h){return new D.Po(d,h,e,g,f,null)},
nAd(d,e,f,g,h,i,j){return new D.U5(g,i,j,d,h,!0,e,null,null,f,null)}},K,D,O,A8,AG,AH,AI,E,AJ,AK,AL,M,N,AM,A_,T,AN,AO,AP,A9,F,AQ,AR,Aa,A0,AS,AT,AU,Q,Ab,AV,Ac,Y,AW,AX,AY,AZ,Ad,Ae,Af,B_,P,U,R,B0,B1,B2,B3,Ag,Ah,B4,Ai,L,Aj,B5,B6,B7,Ak,Al,Am,B8,B9,A1,Ba,Bb,Bc,Bd,Be,An,Bf,Bg,G,I,Bh,Bi,Bj,Bk,Bl,Bm,Bn,Bo,Bp,Bq,A2,A3,Ao,Br,Bs,Bt
J=c[1]
B=c[0]
C=c[2]
Ap=c[969]
A4=c[722]
Aq=c[972]
Ar=c[915]
H=c[354]
V=c[301]
W=c[371]
As=c[989]
A5=c[982]
Z=c[981]
At=c[1044]
Au=c[987]
Av=c[389]
Aw=c[350]
Ax=c[979]
A6=c[364]
A7=c[995]
Ay=c[902]
S=c[565]
X=c[353]
Az=c[191]
AA=c[916]
AB=c[486]
AC=c[996]
AD=c[941]
AE=c[681]
AF=c[556]
A=a.updateHolder(c[41],A)
K=c[1042]
D=c[68]
O=c[695]
A8=c[1043]
AG=c[1022]
AH=c[837]
AI=c[341]
E=c[237]
AJ=c[186]
AK=c[334]
AL=c[387]
M=c[233]
N=c[899]
AM=c[239]
A_=c[275]
T=c[192]
AN=c[372]
AO=c[245]
AP=c[218]
A9=c[315]
F=c[896]
AQ=c[490]
AR=c[601]
Aa=c[337]
A0=c[437]
AS=c[744]
AT=c[346]
AU=c[478]
Q=c[217]
Ab=c[906]
AV=c[284]
Ac=c[180]
Y=c[209]
AW=c[937]
AX=c[642]
AY=c[934]
AZ=c[935]
Ad=c[936]
Ae=c[918]
Af=c[931]
B_=c[621]
P=c[330]
U=c[314]
R=c[365]
B0=c[933]
B1=c[909]
B2=c[908]
B3=c[910]
Ag=c[305]
Ah=c[254]
B4=c[928]
Ai=c[814]
L=c[357]
Aj=c[439]
B5=c[342]
B6=c[224]
B7=c[484]
Ak=c[900]
Al=c[901]
Am=c[313]
B8=c[643]
B9=c[219]
A1=c[223]
Ba=c[592]
Bb=c[269]
Bc=c[230]
Bd=c[560]
Be=c[932]
An=c[202]
Bf=c[321]
Bg=c[921]
G=c[351]
I=c[369]
Bh=c[164]
Bi=c[946]
Bj=c[938]
Bk=c[939]
Bl=c[474]
Bm=c[182]
Bn=c[948]
Bo=c[155]
Bp=c[732]
Bq=c[944]
A2=c[958]
A3=c[959]
Ao=c[215]
Br=c[165]
Bs=c[586]
Bt=c[176]
A.d0d.prototype={
seQ(d){var x=this
if(d.j(0,x.c0))return
x.c0=d
x.cN=new A.bu4(d,null)
x.bD()},
sfm(d){if(d===this.bN)return
this.bN=d
this.bD()},
svI(d){if(d.j(0,this.ck))return
this.ck=d
this.bD()},
aV(d){this.cN=new A.bu4(this.c0,null)
this.bvv(d)},
az(){this.cN=null
this.bvw()},
m(){this.cN=null
this.kL()},
J(d,e){var x,w=this,v=w.A$
if(v==null||!v.dy.w)return
x=new A.hhs(w,d,e,w.boW())
switch(w.bN.a){case 0:x.$0()
v=w.A$
v.toString
d.f5(v,e)
break
case 1:d.f5(v,e)
x.$0()
break}}}
A.d0r.prototype={
gn_(){var x=this.A$
if(x!=null)return x.gn_()
return G.iZ.prototype.gn_.call(this)},
eu(d){if(!(d.b instanceof G.FM))d.b=new G.FM(C.K)},
by(){var x=this,w=x.A$
w.toString
w.bk(y.cN.a(B.P.prototype.ga6.call(x)),!0)
x.dy=x.A$.dy},
J(d,e){var x=this.A$
if(x!=null)d.f5(x,e)},
K7(d,e,f){var x=this.A$
return x!=null&&x.dy.r>0&&x.agq(d,e,f)},
iZ(d,e){var x=d.b
x.toString
y.v.a(x).a0B(e)}}
A.ch4.prototype={
aV(d){var x
this.dM(d)
x=this.A$
if(x!=null)x.aV(d)},
az(){this.dN()
var x=this.A$
if(x!=null)x.az()}}
A.cHw.prototype={
aL(d){var x=new A.d0d(this.e,C.S,B.NT(d,null),null,B.aU())
x.aK()
x.sbr(null)
return x},
aZ(d,e){e.seQ(this.e)
e.sfm(C.S)
e.svI(B.NT(d,null))}}
A.c3b.prototype={
p(){return new A.c3u()}}
A.c3u.prototype={
geo(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.az(x.ax.c.b,w)
v=this.d=new G.cA(new B.dH(w,C.cM,C.bH),$.a6())}return v},
gj1(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.az(x.ax.c.c,w)
v=this.e=new G.cA(new B.dH(w,C.cM,C.bH),$.a6())}return v},
m(){var x=this.geo(),w=$.a6()
x.k1$=w
x.id$=0
x=this.gj1()
x.k1$=w
x.id$=0
this.R()},
cnh(){var x,w=this,v=null,u=w.a
if(u.c.a.c.oM(u.d).length===0)return D.awt(C.ay,Ax.xx,v,O.Gc,B.d(new E.e(w.a.c.a.c.b.b).i("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=D.bI(u)
if(x==null)x=$.bH()
u=w.a
return new M.rd(u.c.a.c,u.d,new A.iMG(x),new A.iMH(w),N.lO,v)},
b8j(){return new B6.rk(new A.iOJ(this),new A.iOL(this),null)},
ci(){var x=0,w=B.ah(y.H),v=this
var $async$ci=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.a.c.bO(),$async$ci)
case 2:if(e&&v.c!=null)v.a.c.a.c.cY(null)
return B.af(null,w)}})
return B.ag($async$ci,w)},
di(d){return this.cRZ(d)},
kC(){return this.di(null)},
cRZ(d){var x=0,w=B.ah(y.H),v,u=this,t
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
cni(d,e){var x,w,v,u,t=this,s=null,r=B.a([],y.p),q=d.r
if(q==null){q=t.c
q.toString
q=D.bI(q)
q=D.iR((q==null?$.bH():q).a,8)
x=d.c
w=E.m3(x.a[0])===F.dX?Ak.eO:Al.f8
v=t.c
v.toString
v=D.bI(v)
r.push(new D.fO(q,B.O(B.aS(w,s,s,(v==null?$.bH():v).a.dx,s,s,s,s,s,s,s,20,s,s),s,s),s))
q=x}else{x=d.c
r.push(D.nZC(1,q,8,E.az(x,t.a.c.a.c.b.b)))
q=x}x=d.w
w=x<1
if(w)r.push(K.cE1)
r=B.b8(new B.ac(C.H,s,C.a_,C.m,r,s),40,s)
v=t.a.c.a.c.b.b
q=B.d(E.az(q,v),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
if(w)x=new E.e(v).pC(x)
else{x=new E.e(v).jS(d.d)
v=t.a.c.a.c
u=v.b.b===F.ab?"\u060c ":" \xb7 "
v=x+u+v.bS(d.e)
x=v}x=B.d(x,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
v=w?D.F7(Ay.nb,s,new A.iNq(t,d),s,new E.e(t.a.c.a.c.b.b).i("Cancel upload","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0641\u0639","\u30a2\u30c3\u30d7\u30ed\u30fc\u30c9\u3092\u4e2d\u6b62","Hochladen abbrechen")):s
u=w?s:new A.iNr(t,e,d)
return D.yX(!1,new B.a5(!0,r,s),40,u,!1,!w,s,x,q,v,s)},
cng(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a.c.a.c.p_(d.a),o=B.a([],y.E)
for(x=p.length,w=0;w<p.length;p.length===x||(0,B.F)(p),++w){v=p[w]
if(!(v.w<1))o.push(v)}x=y.p
u=B.a([D.a67(new E.e(r.a.c.a.c.b.b).i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),!0)],x)
if(p.length!==0){t=B.a([],x)
for(s=p.length,w=0;w<p.length;p.length===s||(0,B.F)(p),++w)t.push(r.cni(p[w],o))
C.d.D(u,B.a([D.DL(t,q,q,q),AN.aq],x))}u.push(new M.qw(new A.iM0(r,d),new A.iM1(r,e,d),q))
return B.h(u,C.k,q,C.b,C.j,6,C.c)},
cnl(d,e){var x=this.c
x.toString
return D.eBR(new A.iOe(this,d,e),x,y.H)},
cnk(d){var x,w,v=this,u=null,t=v.a.c.a.c.jW(d.a)
if(t==null||v.c==null)return
x=v.a.c.gej()
w=v.c
w.toString
x=$.aF.CW$.x.v(0,x.c)
if(x==null)x=w
w=v.a.c.a.c.b.b
D.eBT(x,B.d(new E.e(w).pl(E.az(d.c,w)),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(new E.e(v.a.c.a.c.b.b).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.iNS(v,t))},
h(d){return new B.bf(new A.iUa(this,d),null,this.a.c.a.c,null)}}
A.c0G.prototype={
h(d){var x,w=this,v=null,u=B.d(w.d,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),t=B.S(d,C.z)
t=t==null?v:t.gS()
t=(t==null?C.y:t).Z(1)>=1.6?B.d(w.c.fQ(w.e),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v):v
x=B.S(d,C.z)
x=x==null?v:x.gS()
x=(x==null?C.y:x).Z(1)>=1.6?v:B.d(w.c.fQ(w.e),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return D.yX(!1,v,24,new A.ip2(w,d),!1,v,v,t,u,v,x)}}
A.aZH.prototype={
p(){return new A.esa()},
k0(d){return this.f.$1(d)}}
A.esa.prototype={
gdZ(){var x=this.d
return x===$?this.d=Am.mP(this.a.e):x},
m(){var x=this.gdZ(),w=x.c
w.k1$=$.a6()
w.id$=0
x.cL()
this.R()},
b8i(d){var x,w,v,u,t,s,r=null,q=this.c
q.toString
x=D.bI(q)
if(x==null)x=$.bH()
q=this.a.c.b.b
w=d.c
v=E.az(w,q)
w=E.m3(w.a[0])===F.dX?Ak.eO:Al.f8
u=x.a.dx
w=B.aS(w,r,r,u,r,r,r,r,r,r,r,40,r,r)
t=M.v8(d)
s=q===F.ab?"\u060c ":" \xb7 "
return B.J(r,r,r,new B9.rO(d,B.O(B.h(B.a([w,B.d(t+s+new E.e(q).i("No preview","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0639\u0627\u064a\u0646\u0629","\u30d7\u30ec\u30d3\u30e5\u30fc\u306a\u3057","Keine Vorschau"),r,r,r,r,r,r,r,r,r,x.b.r.u(u),r,r,r,r,r)],y.p),C.h,r,C.b,C.f,8,C.c),r,r),A0.i4,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,d.r!=null,r,r,r,r,r,v,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r)},
h(d){var x,w,v,u,t,s=this,r=s.a,q=r.c,p=q.b.b,o=r.d
r=y.w
x=B.X(d,C.a2,r).w.a.a<600
w=D.bI(d)
v=(w==null?$.bH():w).d.a.h9(AF.bI)
u=x?A1.n8(d,360,96,720):Math.max(A1.n8(d,360,96,720),Math.min(480,B.X(d,C.a2,r).w.a.a-96))
t=D.bI(d)
if(t==null)t=$.bH()
r=s.gdZ()
return new Q.tU(r,s.a.d.length,new B.bf(new A.mfk(s,o,new E.e(p),x,u,t,v,q,d),null,r,null),null)}}
A.cpw.prototype={
wO(d){return new A.bu4(this,null)},
j(d,e){if(e==null)return!1
return e instanceof A.cpw&&e.a.j(0,this.a)&&e.b===this.b},
ga7(d){return B.aJ(this.a,this.b,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.bu4.prototype={
mX(d,e,f){var x=f.e,w=e.a,v=e.b,u=this.b
return D.yC(d,new B.z(w,v,w+x.a,v+x.b),u.a,C.ag,O.kQ,u.b,C.U,1)}}
A.emP.prototype={
gmg(){return this.RG}}
A.emE.prototype={
gda(){return M.acB(new E.e(this.Q.b.b),this.a)}}
A.aWN.prototype={
p(){return new A.c4_()}}
A.c4_.prototype={
gc9(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.at
w=$.ds()
v=M.uH(x.j(0,B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0))?w:u.a.c.at)
u.d!==$&&B.aL()
u.d=v
t=v}return t},
m(){var x=this.gc9()
x.k1$=$.a6()
x.id$=0
this.R()},
h(d){return new B.bf(new A.iXo(this),null,this.gc9(),null)}}
A.dIr.prototype={
h(a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=D.bI(a4)
if(a3==null)a3=$.bH()
x=a3.a
w=$.ds()
v=B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0)
u=this.d
t=C.d.aO(u,0,new A.jph())
s=t<=0?60:C.i.a3(P.Vg(1,!0,t/60,0,0,2).d*60)
r=D.bI(a4)
r=D.iR(x,(r==null?$.bH():r).d.a.d)
q=this.c
p=a3.b.r
o=B.d(q.aP(s),a2,a2,a2,a2,a2,a2,a2,a2,a2,p.u(x.dx),a2,a2,a2,a2,a2)
n=y.p
m=B.a([],n)
for(u=H.a0(u,0,y.bL),l=J.Q(u.a),u=u.b,k=new H.a1(l,u),j=y.O,i=this.e;k.B();){h=k.c
h=h>=0?new B.v(u+h,l.gG()):B.N(B.a_())
g=h.a
f=h.b
h=B.V(B.ar(v),B.au(v),B.aG(v)+g,0,0,0,0)
h=q.gcv()[B.b9(h)-1]
e=q.aP(f)
d=""+g
a0=B.V(B.ar(v),B.au(v),B.aG(v)+g,0,0,0,0)
a0=a0.a===w.a&&a0.b===w.b&&a0.c===w.c
if(i){a1=B.V(B.ar(v),B.au(v),B.aG(v)+g,0,0,0,0)
a1=(q.a===F.ab?F.ch[B.b9(a1)-1]:q.gcv()[B.b9(a1)-1])[0]}else{a1=B.V(B.ar(v),B.au(v),B.aG(v)+g,0,0,0,0)
a1=q.a===F.ab?F.ch[B.b9(a1)-1]:q.gcv()[B.b9(a1)-1]}d=B.h(B.a([new G.bt(1,C.aa,new A.dE9(f/s,a0,new H.aB("today-day-slot-"+d,j)),a2),new B.M(a1,a2,p,a2,a2,a2,a2,a2,a2,a2,1,a2,a2,a2,a2,a2,new H.aB("today-day-label-"+d,j))],n),C.h,a2,C.b,C.j,4,C.c)
m.push(new G.bt(1,C.aa,new B.dl(new B.fP(a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,h+", "+e,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2,a2,a2,a2),!1,!1,a2,!0,!1,d,a2),a2))}return new D.fO(r,new B.n(A4.nz,B.h(B.a([o,G.R(new B.aj(new B.am(a2,a2,new B.cf(new B.aw(x.x,1,C.N,-1),C.p,C.p,C.p),a2,a2,a2,a2,C.V),C.S,G.C(m,C.k,a2,C.b,C.j,0,a2,a2),A2.B3),1)],n),C.k,a2,C.b,C.j,3,C.c),a2),N.jb)}}
A.dE9.prototype={
h(d){var x=D.bI(d)
return new H.a4(new A.jhY(this,(x==null?$.bH():x).a),null)}}
A.bum.prototype={
gej(){var x=this.d
return x===$?this.d=AJ.Ae(new A.mo_()):x},
grK(){var x,w=this,v=w.f
if(v===$){x=A.p04(w.a.c)
w.f!==$&&B.aL()
w.f=x
v=x}return v},
m(){var x=this.e
x.k1$=$.a6()
x.id$=0
this.grK().m()
this.R()},
bO(){var x=0,w=B.ah(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$bO=B.ai(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.ax
if((p==null?null:p.ghW())!==!0){v=!0
x=1
break}if(r.w){v=!1
x=1
break}r.w=!0
u=3
p=r.c
p.toString
x=6
return B.a9(D.eBR(new A.mnF(r),p,y.y),$async$bO)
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
r.w=!1
x=s.pop()
break
case 5:case 1:return B.af(v,w)
case 2:return B.ae(t.at(-1),w)}})
return B.ag($async$bO,w)},
bq(d){return this.bpk(d)},
bpk(d){var x=0,w=B.ah(y.H),v,u=this,t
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
d3(d){return this.cND(d)},
cND(d){var x=0,w=B.ah(y.H),v=this,u,t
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
ht(){var x,w=this,v=null,u=w.a.c
if(u.f){u=u.ax
u=(u==null?v:u.ghW())===!0&&w.a.c.jE()}else u=!1
if(u){AP.wV()
u=w.gej()
x=w.c
x.toString
u=$.aF.CW$.x.v(0,u.c)
if(u==null)u=x
D.eBT(u,B.d(new E.e(w.a.c.b.b).i("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),v,v)}},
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
if(!o.f||q.w||o.cy!=null)return
x=q.c
x.toString
o=new E.e(o.b.b).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.M)
for(v=0;v<4;++v){u=F.bJ[v]
t=new E.e(q.a.c.b.b)
s=u.a
w.push(new D.awg(new B.M([t.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new A.moD(q,u),new B.c4(A5.rJ[s],p,p,p,p,p,p,p,p,p,p,p,p,p),p))}t=B.d(new E.e(q.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w.push(D.cNI(B.aS(S.fo,p,p,p,p,p,p,p,p,p,p,p,p,p),t,A.ohW(q),p))
t=B.d(new E.e(q.a.c.b.b).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w.push(D.cNI(B.aS(B0.oI,p,p,p,p,p,p,p,p,p,p,p,p,p),t,q.giy(),p))
t=q.a.c
if(t.ax!=null){t=B.d(new E.e(t.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
s=q.c
s.toString
r=T.eC()
w.push(D.cNI(p,t,q.gir(),A_.iI(s,new B.cI(C.cV,!T.eC(),!1,!1,r,C.aP),!0)))}D.ox8(x,w,o)},
giP(){var x,w=new E.e(this.a.c.b.b).i("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),v=this.c
v.toString
x=T.eC()
return D.F7(K.dF_,null,this.glf(),null,w+"  "+A_.iI(v,new B.cI(C.fl,!T.eC(),!1,!1,x,C.aP),!0))},
jZ(d){var x,w,v,u,t=null,s=this.a.c
switch(s.Q.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new E.e(x).i("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new E.e(x).i("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=D.awt(B.a([D.ky(B.d(P.T(v).gi2(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,!1,t,s.ge0())],y.p),t,x,O.a9W,w)
s=w
break
case 0:s=new E.e(s.b.b).i("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(K.en5)
s=B.J(t,t,t,D.DL(x,t,t,t),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bf(new A.mmg(this),null,this.a.c,null)},
aIq(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k="Hours logged",j="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",i="\u8a18\u9332\u3057\u305f\u6642\u9593",h="Erfasste Stunden",g=y.k,f=J.l6(7,g)
for(x=0;x<7;++x)f[x]=B.V(B.ar(d),B.au(d),B.aG(d)+x,0,0,0,0)
w=m.a.c.hx(d)
v=y.s
u=B.a([],v)
for(t=0;t<7;++t){s=f[t]
r=m.a.c.b.b
u.push(r===F.ab?F.ch[B.b9(s)-1]:new E.e(r).gcv()[B.b9(s)-1])}r=new E.e(m.a.c.b.b).i(k,j,i,h)
q=B.a([],y.cw)
for(t=0;t<7;++t)q.push(w[t]/60)
p=m.c
p.toString
p=D.bI(p)
o=B.a([new D.DK(r,q,(p==null?$.bH():p).a.cy)],y.F)
v=B.a([],v)
for(g=H.a0(f,0,g),r=J.Q(g.a),g=g.b,q=new H.a1(r,g);q.B();){p=q.c
p=p>=0?new B.v(g+p,r.gG()):B.N(B.a_())
n=m.a.c.b.b
v.push(new E.e(n).gcv()[B.b9(p.b)-1]+" "+new E.e(n).aP(w[p.a]))}g=m.c
g.toString
g=B.S(g,C.z)
g=g==null?l:g.gS()
g=C.i.F((g==null?C.y:g).Z(12)/12,1,1.6)
r=m.a.c.b.b
q=new E.e(r).i(k,j,i,h)
r=C.d.aD(v,new E.e(r).i(", ","\u060c ","\u3001",", "))
return B.J(l,l,l,new B.a5(!0,D.nZr(155*g,u,new E.e(m.a.c.b.b).i(k,j,i,h),o,new Aw.ry("","",l,new A.mp_(m))),l),!1,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,q,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.o,r)}}
A.bUE.prototype={
p(){return new A.ehe(new B.aq(null,y.bq))}}
A.ehe.prototype={
gfC(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pf()
w=M.v_(x,v.a.c,$.oCM())
w.dt()
v.d!==$&&B.aL()
v.d=w
u=w}return u},
m(){this.gfC().m()
this.R()},
h(d){return new B.bf(new A.l_y(this),null,this.gfC().b,null)}}
A.cq3.prototype={
p(){var x=null,w=y.c7
return new A.bum(new G.cA(I.bx,$.a6()),new B.aq(x,y.r),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w))}}
A.cuk.prototype={
m(){this.RG.a4(this.gFG())
this.cL()}}
var z=a.updateTypes(["~(f5)","y(by)","DJ(c)","~()","eH(c,B)","fj(c)","b4<~>()","l(by)","a4()","b4<~>(ep)","~(fN)","~(H7)","DJ(c,b?)","c3(c,b,hs)","a4(c,b?)","kq<l>(c,B)","a_r<~>(b(c))","Po(c)","awl(c,+comment,opensDay,position(+at,id,person,status,task,text(aZ,l,l,e7?,l,+(l,l,l,l)),y,jg))","bb(c,cA,~()?)","N6(c)","aws()","yQ(c,B)","awj(c,y)","a6b(c,~(),y)","Pq(c)","ew(c,b?)","~(e0)","~(e2)","~(W<dA>)","~(U<dA>)","~(~(f5))","ew(c,B)","ew(c)","aZH(c)","ko<a8?>(c,b?)","b4<~>([l?])","hE(c,b?)","~(eY)","~(ef)","l(t,fp)","b(c,by)","Pq(c,ib<aZ>)","b(Pq)","vm(c,jN)","~(c0)","awy(c,ei)","F9(c,c0,W<Z>)","F8(c,W<Z>,b?)","b4<~>(by)","~(er)","a6f(b)","b(c,dZ,hY)","b(c,hT)","l(t,l,fp)","awe(c,b?)","Fb(dF)","aWN(c)"])
A.hhs.prototype={
$0(){var x,w,v,u=this,t=u.a,s=t.cN
s.toString
x=u.d
w=x.a
v=x.b
return s.mX(u.b.gel(),u.c.aw(0,new B.p(w,v)),t.ck.Nl(new B.D(x.c-w,x.d-v)))},
$S:0}
A.iMG.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,this.a.b.e,C.a1,x,x,x,x)},
$S:62}
A.iMH.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=E.az(t[5],u)
x=t[2]
w=x==="maya"?L.ck:L.fc
x=v.bS(x)
v=t[0]
return D.oML(null,e.c,x,w,t[3],u,v)},
$S:z+18}
A.iOJ.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mh(x.d,d)},
$S:1}
A.iOL.prototype={
$3(d,e,f){var x,w,v,u=null,t="Write a comment",s="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",r="Kommentar schreiben",q=this.a,p=q.a.c.a.c.b.b
p=G.R(D.bIe(e,!0,u,u,u,u,u,u,new E.e(p).i(t,s,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",r),u,u,u,4,1,u,u,u,!1,new E.e(p).i(t,s,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",r),u,u),1)
x=q.c
x.toString
w=D.bI(x)
w=(w==null?$.bH():w).giQ()
v=q.c
v.toString
v=D.bI(v)
return G.C(B.a([p,new B.r(new B.B(0,1/0,AO.dU(x,w,(v==null?$.bH():v).b.d),1/0),B.O(D.F7(AD.qq,u,f,u,new E.e(q.a.c.a.c.b.b).i("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden")),1,1),u)],y.p),C.cw,u,C.b,C.j,8,u,u)},
$S:z+19}
A.iNq.prototype={
$0(){return this.a.a.c.a.c.jW(this.b.a)},
$S:0}
A.iNr.prototype={
$0(){var x=this.b
return this.a.cnl(x,C.d.dU(x,this.c))},
$S:0}
A.iM0.prototype={
$1(d){return this.a.a.c.a.c.mf(this.b.a,d)},
$S:97}
A.iM1.prototype={
$2(d,e){var x,w,v=this.a,u=v.a
if(!this.b){x=new E.e(u.c.a.c.b.b).i("Drop files here, or add them from your device.","\u0623\u0641\u0644\u062a \u0627\u0644\u0645\u0644\u0641\u0627\u062a \u0647\u0646\u0627 \u0623\u0648 \u0623\u0636\u0641\u0647\u0627 \u0645\u0646 \u062c\u0647\u0627\u0632\u0643.","\u3053\u3053\u306b\u30d5\u30a1\u30a4\u30eb\u3092\u30c9\u30ed\u30c3\u30d7\u3059\u308b\u304b\u3001\u30c7\u30d0\u30a4\u30b9\u304b\u3089\u8ffd\u52a0\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Dateien hier ablegen oder vom Ger\xe4t hinzuf\xfcgen.")
w=x
x=u
u=w}else{x=new E.e(u.c.a.c.b.b).i("Proofs and photos from the site.","\u0646\u0645\u0627\u0630\u062c \u0648\u0635\u0648\u0631 \u0645\u0646 \u0627\u0644\u0645\u0648\u0642\u0639.","\u6821\u6b63\u5237\u308a\u3084\u73fe\u5730\u306e\u5199\u771f\u306a\u3069\u3002","Korrekturen und Fotos vom Ort.")
w=x
x=u
u=w}return D.nZz(new E.e(x.c.a.c.b.b).i("Add files","\u0625\u0636\u0627\u0641\u0629 \u0645\u0644\u0641\u0627\u062a","\u30d5\u30a1\u30a4\u30eb\u3092\u8ffd\u52a0","Dateien hinzuf\xfcgen"),e,O.dXR,u,null,new A.iLu(v,this.c),null)},
$S:z+23}
A.iLu.prototype={
$0(){return this.a.a.c.a.c.nC(this.b.a)},
$S:0}
A.iOe.prototype={
$1(d){var x=this.a
return new A.aZH(x.a.c.a.c,this.b,this.c,x.gcnj(),null)},
$S:z+34}
A.iNS.prototype={
$0(){var x=this.a.a.c.a.c,w=x.a
w.ps(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.iUa.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.ax
if(v==null||v.c.a!==w.d)return C.ai
return new B.bf(new A.iTO(x,v,this.b),null,v,null)},
$S:11}
A.iTO.prototype={
$2(c1,c2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null,d="Comments",a0="\u0627\u0644\u062a\u0639\u0644\u064a\u0642\u0627\u062a",a1="Kommentare",a2="Estimate (minutes)",a3="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a4="Sch\xe4tzung (Minuten)",a5="Priority",a6="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a7="Priorit\xe4t",a8="Erledigt",a9="Reminder",b0="Erinnerung",b1=this.a,b2=this.b,b3=b1.a.c.a.c.pB(b2.c.a),b4=b2.b,b5=!b4,b6=b5&&b1.a.c.a.c.x===F.h0,b7=B.X(this.c,C.a2,y.w).w.a.a>=600,b8=b2.c,b9=b2.d?b2.ju(new E.e(b1.a.c.a.c.b.b)):C.dH,c0=b1.a
if(b4){b4=c0.c
x=new E.e(b4.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe")
w=x
x=b4
b4=w}else{b4=c0.c
x=new E.e(b4.a.c.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
w=x
x=b4
b4=w}b4=D.b7B(C.ay,b1.giC(),B.d(b4,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e))
if(b6)c0=b7?e:b1.b8j()
else{c0.toString
c0=x.c
c0.toString
x=T.eC()
x=A_.iI(c0,new B.cI(C.cV,!T.eC(),!1,!1,x,C.aP),!0)
c0=b2.ghW()?b1.a.c.gir():e
x=D.nAi(D.LY(!1,B.d(new E.e(b1.a.c.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),K.dEw,e,c0),x)
c0=x}x=y.p
v=B.a([],x)
if(b5&&b7){u=b1.a.c.a.c
t=b2.a
v.push(new D.b7j(B.a([new D.U4(B.d(new E.e(u.b.b).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),b1.gkB()),new D.U4(B.d(u.bR(t.d),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),new A.iQd(b1,b2)),new D.U4(B.d(E.az(t.b,b1.a.c.a.c.b.b),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),e)],y.a),e))}if(b5){u=b1.a.c.a.c
t=u.x
u=u.b.b
s=B.d(new E.e(u).i("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
if(b3===0)u=B.d(new E.e(u).i(d,a0,"\u30b3\u30e1\u30f3\u30c8",a1),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
else{r=B.b6(e,e,e,e,e,e,e,e,e,e,new E.e(u).i(d,a0,"\u30b3\u30e1\u30f3\u30c8",a1))
u=new E.e(u)
q=u.i(", ","\u060c ","\u3001",", ")
u=u.q7(b3)
u=B.h3(B.b6(B.a([r,Bo.Sj(new B.n(Bp.qg,D.nZq(e,b3,e),e),q+u)],y.R),e,e,e,e,e,e,e,e,e,e),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)}v.push(D.nAf(new A.iQe(b1),t.a,B.a([s,u],x)))}if(b6){b2=B.a([b1.cnh()],x)
if(b7)b2.push(b1.b8j())
C.d.D(v,b2)}else{u=D.fxh(B.d(b8.a,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),e,O.Ln)
t=new E.e(b1.a.c.a.c.b.b).i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
t=D.bIe(b1.geo(),!0,e,b9.v(0,"title"),e,e,e,e,e,e,e,t,1,e,new A.iQf(b1,b2),e,e,!1,e,e,e)
s=new E.e(b1.a.c.a.c.b.b).i("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
s=D.nAh(b1.gj1(),e,e,s,7,3,new A.iQg(b1,b2))
r=new E.e(b1.a.c.a.c.b.b).i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
q=B.V(2020,1,1,0,0,0,0)
p=B.V(2040,12,31,0,0,0,0)
p=D.nZx($.ds(),b9.v(0,"due"),q,r,p,b2.grm(),b8.f)
r=D.a67(new E.e(b1.a.c.a.c.b.b).i(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),!0)
q=C.q.F(b8.r,5,480)
o=b1.a.c.a.c.b.b
q=B.a([r,new B.a7(C.C,e,e,D.nZL(new E.e(o).ga3y(),480,5,new A.iQh(b2,b8),new E.e(o).i(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),5,q),e)],x)
n=b9.v(0,"estimate")
if(n!=null)q.push(D.bHw(e,n,e,e))
r=B.h(q,C.k,e,C.b,C.j,4,C.c)
q=b1.a.c.a.c.b.b
o=D.a67(new E.e(q).i(a5,a6,"\u512a\u5148\u5ea6",a7),!0)
q=new E.e(q).i(a5,a6,"\u512a\u5148\u5ea6",a7)
m=B.a([],y.g)
for(l=y.C,k=0;k<3;++k){j=F.iV[k]
i=new E.e(b1.a.c.a.c.b.b)
m.push(new D.Bf(j,new B.M([i.i("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),i.i("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),i.i("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][j.a],e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),l))}q=B.h(B.a([o,D.fwB(!0,new A.iQj(b2,b8),m,b8.w,q,y.W)],x),C.k,e,C.b,C.j,6,C.c)
o=D.a67(new E.e(b1.a.c.a.c.b.b).i("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),!0)
m=B.a([],x)
for(l=b8.x,k=0;k<3;++k){h=F.bO[k]
i=new E.e(b1.a.c.a.c.b.b)
m.push(new D.a_o(new B.M([i.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),i.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),i.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][h.a],e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),l.k(0,h),new A.iQk(b2,h),e))}o=B.h(B.a([o,Ag.hJ(m,I.at,C.x,8,8)],x),C.v,e,C.b,C.j,6,C.c)
m=b1.a.c.a.c.b.b
l=b8.z
m=B.a([D.yX(!1,e,24,e,!1,e,e,e,B.d(new E.e(m).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a8),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),D.nZt(new A.iQl(b2,b8),new E.e(m).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a8),b8.y),e),D.yX(!1,e,24,e,!1,e,e,e,B.d(new E.e(m).i(a9,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",b0),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),D.nZN(new A.iQm(b2,b8),new E.e(m).i(a9,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",b0),l),e)],x)
if(l){l=b1.a.c.a.c.b.b
m.push(new A.c0G(new E.e(l),new E.e(l).i("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b8.Q,new A.iQn(b2),e))}u=B.a([new B.a7(C.C,e,e,u,e),t,s,new H.a4(new A.iQo(b1,b8,b9,b2),e),p,r,q,o,D.DL(m,0,e,e)],x)
if(b5){b2=b2.a
b5=b1.cng(b2,!b7)
g=b1.a.c.a.c.a.f.$0()
f=b1.a.c.a.c.pA(b2.a,g)
t=b1.a.c.a.c
s=B.d(new E.e(t.b.b).i("Created by","\u0623\u0646\u0634\u0623\u0647\u0627","\u4f5c\u6210\u8005","Erstellt von"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
t=B.d(t.bS(b2.as),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
r=b1.a.c.a.c.b.b
q=B.d(new E.e(r).i("Created","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0625\u0646\u0634\u0627\u0621","\u4f5c\u6210\u65e5\u6642","Erstellt"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
r=B.d(new E.e(r).hU(b2.at,g),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
p=b1.a.c.a.c.b.b
o=B.d(new E.e(p).i("Last edited","\u0622\u062e\u0631 \u062a\u0639\u062f\u064a\u0644","\u6700\u7d42\u66f4\u65b0","Zuletzt bearbeitet"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
b2=B.d(new E.e(p).hU(b2.ax,g),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
p=b1.a.c.a.c.b.b
m=B.d(new E.e(p).i("Time tracked","\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Zeit"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
C.d.D(u,B.a([b5,new D.b7n(B.a([new D.Pi(s,t),new D.Pi(q,r),new D.Pi(o,b2),new D.Pi(m,B.d(f===0?new E.e(p).i("None yet","\u0644\u0627 \u0634\u064a\u0621 \u0628\u0639\u062f","\u307e\u3060\u3042\u308a\u307e\u305b\u3093","Noch keine"):new E.e(p).aP(f),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e))],y.i),e)],x))}C.d.D(v,u)}return G.q1(!1,A.awn(B.h(v,C.k,e,C.b,C.j,18,C.c),c0,!1,!0,b4),new A.iQp(b1),y.X)},
$S:z+35}
A.iQp.prototype={
$2(d,e){if(!d)this.a.ci()},
$S:90}
A.iQd.prototype={
$0(){return this.a.di(this.b.a.d)},
$S:0}
A.iQe.prototype={
$1(d){return this.a.a.c.a.c.qX(Bq.lI[d])},
$S:2}
A.iQf.prototype={
$1(d){return this.b.pu(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iQg.prototype={
$1(d){return this.b.pp(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iQo.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=this,m=null,l=B.X(d,C.a2,y.w).w,k=e.b
if(k>=600){x=B.S(d,C.z)
x=x==null?m:x.gS()
w=(x==null?C.y:x).Z(1)<1.5}else w=!1
if(!(l.a.a<600))k=w?(k-16)/2:C.i.F(k,0,320)
l=n.a
x=new E.e(l.a.c.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
v=n.b
u=y.s
t=B.a([],u)
for(s=0;s<3;++s)t.push(F.bi[s].a)
r=n.c
q=n.d
p=y.N
t=D.nA8(l.a.c.a.c.gkT(),r.v(0,"project"),m,x,new A.iPp(q,v),t,!0,v.d,p)
x=l.a.c.a.c.b.b
o=new E.e(x).i("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
x=new E.e(x).i("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
u=B.a([],u)
for(s=0;s<5;++s)u.push(F.bb[s].a)
return G.bh(I.L,B.a([new B.u(k,m,t,m),new B.u(k,m,D.nA8(l.a.c.a.c.gj2(),r.v(0,"assignee"),x,o,new A.iPq(q,v),u,!0,v.e,p),m)],y.p),I.at,C.x,I.L,16,16,m)},
$S:z+4}
A.iPp.prototype={
$1(d){var x=this.a
x.c=this.b.pc(d)
x.V()
return null},
$S:1}
A.iPq.prototype={
$1(d){var x=this.a
x.c=this.b.p8(d)
x.V()
return null},
$S:1}
A.iQh.prototype={
$1(d){var x=this.a
x.c=this.b.p9(d)
x.V()
return null},
$S:2}
A.iQj.prototype={
$1(d){var x=this.a
x.c=this.b.pb(d)
x.V()
return null},
$S:z+50}
A.iQk.prototype={
$1(d){return this.a.nw(this.b)},
$S:3}
A.iQl.prototype={
$1(d){var x=this.a
x.c=this.b.nq(d===!0)
x.V()
return null},
$S:25}
A.iQm.prototype={
$1(d){var x=this.a
x.c=this.b.nE(d)
x.V()
return null},
$S:3}
A.iQn.prototype={
$1(d){var x=this.a
x.c=x.c.pd(d)
x.V()
return null},
$S:2}
A.ip2.prototype={
$0(){return this.bom()},
bom(){var x=0,w=B.ah(y.H),v=this,u,t,s,r
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.e
t.a=new D.H7(C.q.cu(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.a9(D.eBS(new A.ioT(t,s),r,null,B.d(s.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),y.D),$async$$0)
case 2:u=e
if(u!=null&&r.e!=null)s.f.$1(u.a*60+u.b)
return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.ioT.prototype={
$1(d){return new Ah.fj(new A.ioN(this.a,this.b),null)},
$S:z+5}
A.ioN.prototype={
$2(d,e){var x=null,w=this.a,v=this.b
return B.h(B.a([D.nZR(1,new A.ioI(w,e),v.d,w.a),D.LY(!1,B.d(v.c.i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.ioJ(w,d))],y.p),C.h,x,C.b,C.f,16,C.c)},
$S:295}
A.ioI.prototype={
$1(d){return this.b.$1(new A.ioH(this.a,d))},
$S:z+11}
A.ioH.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ioJ.prototype={
$0(){var x=this.a.a
B.ay(this.b,!1).aI(x)
return null},
$S:0}
A.mfk.prototype={
$2(a4,a5){var x,w,v=this,u=null,t="Remove file",s="\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0644\u0641",r="Datei entfernen",q="Schlie\xdfen",p=v.b,o=v.a,n=p[C.q.F(o.gdZ().b,0,p.length-1)],m=new A.mfG(o,a4,n),l=new A.mg0(a4),k=v.c,j=D.ky(B.d(k.i(t,s,"\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664",r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!0,u,m),i=D.LY(!1,B.d(k.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b",q),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,l),h=v.d,g=v.e,f=v.f,e=k.jS(n.d),d=k.a,a0=d===F.ab,a1=a0?"\u060c ":" \xb7 ",a2=v.w,a3=a2.bS(n.e)
a2=a2.a.f.$0()
a0=a0?"\u060c ":" \xb7 "
x=y.p
f=B.a([new H.a4(new A.meJ(o,h,p,k,g,f,v.r),u),B.d(e+a1+(a3+a0+k.hU(n.f,a2)),u,u,u,u,u,u,u,u,u,f.b.r.u(f.a.dx),u,u,u,u,u)],x)
if(h)f.push(new B.n(Ba.e2,G.C(B.a([G.R(j,1),G.R(i,1)],x),C.h,u,C.b,C.j,8,u,u),u))
w=B.h(f,C.k,u,C.b,C.f,10,C.c)
p=h?u:V.dV(u,u,u,u,u,u,u,u,u,u,u,new B.aE(new B.D(g+48,1/0),y.T),u,u,u,u,u,u,u,u,u,W.aJ,u,u)
d=B.d(E.az(n.c,d),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
o=v.x
g=B.X(o,C.a2,y.w).w
o=B.S(o,C.z)
o=o==null?u:o.gS()
o=Math.max(160,g.a.b-80-(o==null?C.y:o).Z(184))
g=G.a3(w,C.m,u,C.t,u,u,u,u,u,u,!1,C.w)
m=h?O.dXS:B.a([new D.Cn(B.d(k.i(t,s,"\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664",r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m,!1,!0),new D.Cn(B.d(k.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b",q),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),l,!0,!1)],y.K)
return new D.DJ(d,new B.r(new B.B(0,1/0,0,o),g,u),m,p,u)},
$S:z+12}
A.mfG.prototype={
$0(){B.ay(this.b,!1).aI(null)
this.a.a.k0(this.c)},
$S:0}
A.mg0.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.meJ.prototype={
$2(d,e){var x=this,w=null,v="Attachments",u="\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a",t=x.e,s=x.a,r=x.c,q=x.d
return x.b?Am.nj(!1,w,C.m,s.gdZ(),w,0,new A.me4(s,r),r.length,w,new A.me5(e,t,x.f,x.r,q),!1,B8.h9,w,q.i(v,u,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),w,C.G,1):B.O(new B.r(new B.B(0,Math.min(e.b,t)*3/4*4/3,0,1/0),D.nZs(1.3333333333333333,s.gdZ(),new A.me7(s,r),r.length,q.i(v,u,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge")),w),w,w)},
$S:9}
A.me4.prototype={
$2(d,e){return this.a.b8i(this.b[e])},
$S:53}
A.me5.prototype={
$3(d,e,f){var x,w,v=this,u=null,t=v.a.b,s=v.c,r=s.a,q=v.d
q=B.a([new B.u(u,Math.min(t,v.b)*3/4,new D.fO(D.iR(r,q),new B.n(Aj.eC,new B.fm(B.b0(q-3),u,C.ar,e,u),u),u),u)],y.p)
x=f.b
w=f.a
if(x*48<=t)q.push(D.nAa(f.f,w,x))
else q.push(B.d(v.e.qt(w+1,x),u,u,u,u,u,u,u,u,u,s.b.r.u(r.dx),C.a1,u,u,u,u))
return B.h(q,C.h,u,C.b,C.f,8,C.c)},
$S:z+13}
A.me7.prototype={
$2(d,e){return this.a.b8i(this.b[e])},
$S:53}
A.ks4.prototype={
$1(d){return new E.e(this.a.a.c.b.b).aP(C.i.a3(d))},
$S:4}
A.lFX.prototype={
$1(d){var x=this.a.r.gbe()
return x==null?null:x.j0()},
$S:100}
A.lFW.prototype={
$1(d){return A.nJR(new A.lFL(this.a))},
$S:108}
A.lFL.prototype={
$1(d){var x=this.a
return new B.bf(new A.lFw(x),null,x.a.c,null)},
$S:130}
A.lFw.prototype={
$2(d,e){return new H.a4(new A.lFh(this.a),null)},
$S:z+14}
A.lFh.prototype={
$2(d,e){var x=e.b>=840,w=x&&this.a.a.c.y===F.dD,v=x&&!w,u=this.a,t=u.a.c.ax
t=t==null?null:t.c.a
return Q.wn(new A.lEr(u,v),new A.lEt(),new A.lEu(u),new A.lEv(u,v,x,w),462,new A.lEw(u),t,v,y.N)},
$S:z+15}
A.lEw.prototype={
$1(d){if(d==null)this.a.a.c.cY(null)},
$S:65}
A.lEv.prototype={
$1(d){var x=this,w=x.a
return w.gej().tl(A.p27(w,x.d,x.c),x.b)},
$S:7}
A.lEt.prototype={
$1(d){return D.nAb(d,null,y.H)},
$S:z+16}
A.lEr.prototype={
$2(d,e){var x=this.a
return x.gej().t9(new H.a4(new A.lDQ(e,x),null),this.b)},
$S:91}
A.lDQ.prototype={
$2(d,e){var x
if(e.b<96)x=C.ai
else{x=this.a
x=new A.c3b(this.b,x,new H.aB(x,y.O))}return x},
$S:9}
A.lEu.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=D.b7B(C.ay,w,B.d(new E.e(u.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.Q===N.eb&&u.gj6().length!==0
v=v.a.c.b.b
x=B.d(new E.e(v).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.awn(A.p8j(Bb.pf(D.awt(C.ay,Ap.LC,B.d(new E.e(v).i("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),O.Gc,x),!1,!1,!1,u)),w,!1,!1,t)},
$S:z+17}
A.lyt.prototype={
$0(){return A.ohm(this.a)},
$S:0}
A.lA7.prototype={
$1(d){return d.lv()},
$S:z+0}
A.lxZ.prototype={
$0(){return A.lqq(this.a)},
$S:8}
A.lyC.prototype={
$1(d){return A.lAx(this.a,d)},
$S:z+9}
A.lCA.prototype={
$1(d){var x=this.a.a.c
new A.lBd(d).$1(x.c)
x.V()
return null},
$S:1}
A.lBd.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lCB.prototype={
$1(d){var x,w=null,v=this.a,u=A.p1a(v,this.b),t=v.a.c,s=t.e
t=t.b.b
x=[u,D.ky(B.d(s?new E.e(t).i("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new E.e(t).i("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,!1,w,new A.lBc(v))]
return Ac.tT(C.d.gai(x),w,w,6,C.d.gb4(x),8)},
$S:z+20}
A.lBc.prototype={
$0(){return this.a.a.c.px()},
$S:0}
A.lCC.prototype={
$1(d){var x=this.a.a.c
new A.lBb().$1(x.c)
x.V()
return null},
$S:3}
A.lBb.prototype={
$1(d){return d.a=F.fy},
$S:z+0}
A.lCD.prototype={
$1(d){var x=this.a.a.c
new A.lBa(this.b).$1(x.c)
x.V()
return null},
$S:3}
A.lBa.prototype={
$1(d){return d.d=d.d.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lCE.prototype={
$1(d){var x=this.a.a.c
new A.lB9(this.b).$1(x.c)
x.V()
return null},
$S:3}
A.lB9.prototype={
$1(d){return d.e=d.e.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lCG.prototype={
$1(d){var x=this.a.a.c
new A.lB8(this.b).$1(x.c)
x.V()
return null},
$S:3}
A.lB8.prototype={
$1(d){return d.f=d.f.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lCH.prototype={
$0(){return this.a},
$S:z+21}
A.lCI.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this,p=null,o=(e.b-1080)/2,n=q.a
if(o>n)n=o
x=q.b
w=x.c
w.toString
w=Bm.MR(w)
v=B.aM(q.d,y.l)
u=q.e
t=u.length
if(t===0)v.push(q.f)
else v.push(D.awo(B.d(new E.e(x.a.c.b.b).mm(t),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)))
t=y.p
v=B.a([new Ao.lB(B.h(v,C.k,p,C.b,C.j,12,C.c),p)],t)
if(q.r&&u.length!==0){u=x.grK()
v.push(new Ao.lB(D.nZw(u.gVm(),u,x.gkb(),x.a.c.e,y.G),p))}else{s=q.w
r=x.c
r.toString
r=B.S(r,C.jB)
r=r==null?p:r.as
v.push(new A.cHw(new A.cpw(s,r===!0),Br.Ka(new A.lB6(u,q.x,s,x),u.length,p),p))}return AT.tv(0,p,C.m,p,C.t,p,I.ho,p,p,p,!1,p,C.w,!1,B.a([new G.BG(new B.K(n,24,n,32+w+q.c.r.d),new Bh.N5(v,p),p)],t))},
$S:z+22}
A.lB6.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a,r=s[e],q=e===0?u.b:C.av
q=AM.B_(e===s.length-1?u.b:C.av,q)
x=u.c.d
w=B.di(t,t,x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,!0,t,t,t,t,t,t,t,t)
v=B.a([],y.p)
if(e>0)v.push(K.cDs)
v.push(A.p0G(u.d,s[e]))
return new B.fm(q,t,C.ar,B.bu(G.bo(B.h(v,C.k,t,C.b,C.f,0,C.c),t,t,t,t,w,t,t,t),new B.bc(t,t,t,t,t,x,t,t,t)),new H.aB("task-well-row-"+r.a,y.O))},
$S:1262}
A.loY.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.ml(v.a):x.d3(v)},
$S:0}
A.loZ.prototype={
$0(){var x=this.a,w=this.b
return A.bsT(x,w,new A.loC(x,w,this.c))},
$S:0}
A.loC.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c.y)},
$S:0}
A.lp_.prototype={
$0(){return A.oha(this.a,this.b)},
$S:0}
A.lnn.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.lnp.prototype={
$1(d){return d.y},
$S:z+1}
A.lnq.prototype={
$0(){var x=this.a,w=this.b
return A.bsT(x,w,new A.ln7(x,w,this.c))},
$S:0}
A.ln7.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c)},
$S:0}
A.lnr.prototype={
$0(){return A.en3(this.a,this.b)},
$S:0}
A.lns.prototype={
$0(){return A.oha(this.a,this.b)},
$S:0}
A.lpO.prototype={
$3(d,e,f){var x=this.a.a.c.b.b,w=new E.e(x).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.F7(K.dEc,null,e,null,w+(x===F.ab?"\u060c ":" \xb7 ")+this.b)},
$S:z+24}
A.lzR.prototype={
$0(){var x=null,w=this.a,v=w.a.c.pg(this.b),u=w.gej(),t=w.c
t.toString
u=$.aF.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
D.eBT(u,B.d(new E.e(t).i("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new E.e(t).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lzF(w,v))},
$S:0}
A.lzF.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pt(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.lzg.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=F.bi[w]
t.push(new D.F8(new B.M(E.az(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,u,u,new A.lz6(d,v),!1,u,!1,u,24,u))}return D.DL(t,u,u,u)},
$S:z+25}
A.lz6.prototype={
$0(){B.ay(this.a,!1).aI(this.b.a)
return null},
$S:0}
A.lzh.prototype={
$0(){return this.a.a.c.p5(this.b,this.c)},
$S:0}
A.lwV.prototype={
$1(d){var x=null,w=this.a,v=w.giJ(),u=this.b.a
if(v===0)w=new E.e(u.c.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{v=u.c.b.b
w=new E.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new E.e(v).cR(w.giJ())+")"}return D.ky(B.d(w,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),K.dEl,!1,x,d)},
$S:45}
A.lwn.prototype={
$3(d,e,f){return this.a.$1(e)},
$S:214}
A.lwo.prototype={
$2(d,e){var x=this.a
return new B.r(new B.B(0,1/0,0,C.i.F(B.X(d,C.a2,y.w).w.a.b-240,240,1/0)),new B.bf(new A.lvY(x),null,x.a.c,null),null)},
$S:175}
A.lvY.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c,u=A.ogI(w,v.c,v.ghP(),!0)
w=A.ogT(w)
return G.a3(B.h(B.a([u,new B.a7(C.C,x,x,D.ky(B.d(new E.e(v.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,w),x)],y.p),C.k,x,C.b,C.f,12,C.c),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+26}
A.ltL.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d=null,a0="Assignee",a1="Zust\xe4ndig",a2="Labels"
if(B.X(a3,C.a2,y.w).w.a.a>=600){x=B.S(a3,C.z)
x=x==null?d:x.gS()
w=a4.b/(x==null?C.y:x).Z(1)>=350}else w=!1
v=a4.b
if(w)v=(v-24)/2
x=e.a
u=new E.e(x.a.c.b.b).i("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=e.b
s=t.a
r=B.a([],y.aM)
for(q=y._,p=0;p<3;++p){o=F.h5[p]
n=new E.e(x.a.c.b.b)
r.push(new D.rX(o,new B.M([n.i("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.i("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),q))}q=e.c
s=D.b7w(r,u,new A.lsG(q),s,y.A)
u=new E.e(x.a.c.b.b).i("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.cs)
for(m=y.f,p=0;p<3;++p){o=N.hm[p]
l=new E.e(x.a.c.b.b)
n.push(new D.rX(o,new B.M([l.i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.i("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),m))}u=D.b7w(n,u,new A.lsH(q),r,y.cL)
r=new E.e(x.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(F.bi[p].a)
l=x.a.c
k=y.N
m=D.fu_(d,d,l.gkT(),r,new A.lsJ(q),m,d,t.d,k)
r=e.d
l=l.b.b
if(r){l=new E.e(l).i(a0,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",a1)
n=B.a([],n)
for(p=0;p<5;++p)n.push(F.bb[p].a)
n=D.fu_(d,d,x.a.c.gj2(),l,new A.lsK(q),n,d,t.e,k)}else{j=new E.e(l).i(a0,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",a1)
l=new E.e(l).i("Anyone","\u0623\u064a \u0634\u062e\u0635","\u5168\u54e1","Alle")
i=B.a([],n)
for(p=0;p<5;++p)i.push(F.bb[p].a)
h=x.a.c
n=B.a([],n)
for(p=0;p<5;++p){g=F.bb[p].a
if(t.e.k(0,g))n.push(g)}n=D.nAg(h.gj2(),l,j,new A.lsL(q),i,n,k)}x=x.a
if(r){x=x.c.b.b
t=D.fu_(d,d,new E.e(x).gkY(),new E.e(x).i(a2,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",a2),new A.lsM(q),F.bO,d,t.f,y.n)
x=t}else{x=x.c.b.b
r=new E.e(x).i(a2,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",a2)
l=new E.e(x).i("Any label","\u0623\u064a \u0648\u0633\u0645","\u3059\u3079\u3066\u306e\u30e9\u30d9\u30eb","Alle Labels")
k=B.a([],y.bn)
for(p=0;p<3;++p){f=F.bO[p]
if(t.f.k(0,f))k.push(f)}x=D.nAg(new E.e(x).gkY(),l,r,new A.lsN(q),F.bO,k,y.n)}t=y.p
return G.bh(I.L,B.a([new B.u(v,d,s,d),new B.u(v,d,u,d),new B.u(v,d,m,d),new B.u(v,d,B.h(B.a([n,x],t),C.k,d,C.b,C.j,16,C.c),d)],t),I.at,C.x,I.L,16,24,d)},
$S:z+4}
A.lsG.prototype={
$1(d){return this.a.$1(new A.lr3(d))},
$S:z+27}
A.lr3.prototype={
$1(d){return d.a=this.a},
$S:z+0}
A.lsH.prototype={
$1(d){return this.a.$1(new A.lr1(d))},
$S:z+28}
A.lr1.prototype={
$1(d){return d.b=this.a},
$S:z+0}
A.lsJ.prototype={
$1(d){return this.a.$1(new A.lr0(d))},
$S:17}
A.lr0.prototype={
$1(d){return d.d=this.a},
$S:z+0}
A.lsK.prototype={
$1(d){return this.a.$1(new A.lr_(d))},
$S:17}
A.lr_.prototype={
$1(d){return d.e=this.a},
$S:z+0}
A.lsL.prototype={
$1(d){return this.a.$1(new A.lqZ(d))},
$S:59}
A.lqZ.prototype={
$1(d){return d.e=J.n9(this.a)},
$S:z+0}
A.lsM.prototype={
$1(d){return this.a.$1(new A.lqY(d))},
$S:z+29}
A.lqY.prototype={
$1(d){return d.f=this.a},
$S:z+0}
A.lsN.prototype={
$1(d){return this.a.$1(new A.lqX(d))},
$S:z+30}
A.lqX.prototype={
$1(d){return d.f=J.n9(this.a)},
$S:z+0}
A.ly7.prototype={
$0(){return A.lum(this.a)},
$S:8}
A.lvA.prototype={
$1(d){return new Ah.fj(new A.lva(this.a,this.b),null)},
$S:z+5}
A.lva.prototype={
$2(d,e){var x=this.b
return A.ogI(this.a,x,new A.luH(e,x),!1)},
$S:162}
A.luH.prototype={
$1(d){return this.a.$1(new A.lux(d,this.b))},
$S:z+31}
A.lux.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.lvz.prototype={
$1(d){var x=this.a,w=x.a.c.b.b
return B.a([new B.Nx(new E.e(w).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),new A.lvb(x,d)),new B.Nx(new E.e(w).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),new A.lvc(x,this.b,d))],y.L)},
$S:401}
A.lvb.prototype={
$0(){A.ohm(this.a)
this.b.$0()},
$S:0}
A.lvc.prototype={
$0(){var x=this.a.a.c
new A.luI(this.b).$1(x.c)
x.V()
this.c.$0()},
$S:0}
A.luI.prototype={
$1(d){return d.kc(0,this.a)},
$S:z+0}
A.ms0.prototype={
$2(d,e){var x=null
return G.a3(new B.r(new B.B(0,1/0,e.d,1/0),B.O(this.a,x,x),x),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+32}
A.mAh.prototype={
$1(d){var x=null
return G.a3(this.a.$1(d),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+33}
A.mAf.prototype={
$1(d){var x,w,v,u=null,t=this.a.$1(new A.mzM(d,this.b)),s=B.a([],y.p),r=J.cz(t)
if(r.gfd(t)){x=r.gb4(t).b
s.push(D.LY(!1,B.d(r.gb4(t).a,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,x))}for(r=r.gCG(t),r=B.ft(r,1,u,r.$ti.l("cw.E")),x=r.$ti,r=new B.dk(r,r.gag(0),x.l("dk<cw.E>")),x=x.l("cw.E");r.B();){w=r.d
if(w==null)w=x.a(w)
v=w.b
s.push(new D.H5(new B.M(w.a,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),v,u,!1,u,!1,O.a9U,u))}return B.h(s,C.k,u,C.b,C.f,8,C.c)},
$S:174}
A.mzM.prototype={
$1(d){B.ay(this.a,!1).aI(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mAi.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=p==null?q:p.$1(new A.mzK(d,r.e))
if(o==null)o=As.XG
p=B.d(r.b,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=G.a3(r.c.$1(d),C.m,q,C.t,q,q,q,q,q,q,!1,C.w)
w=B.a([],y.K)
for(v=J.iO(o),u=v.gCG(o),u=B.ft(u,1,q,u.$ti.l("cw.E")),t=u.$ti,u=new B.dk(u,u.gag(0),t.l("dk<cw.E>")),t=t.l("cw.E");u.B();){s=u.d
if(s==null)s=t.a(s)
w.push(new D.Cn(new B.M(s.a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),s.b,!1,!1))}w.push(new D.Cn(B.d(r.d,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.mzL(d),!1,!1))
if(v.gfd(o))w.push(new D.Cn(B.d(v.gb4(o).a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),v.gb4(o).b,!0,!1))
return new D.DJ(p,x,w,q,q)},
$S:z+2}
A.mzK.prototype={
$1(d){B.ay(this.a,!1).aI(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mzL.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.ll7.prototype={
$1(d){return d.a},
$S:z+7}
A.lS9.prototype={
$1(d){var x=this.a.a.c
x.w=Ab.eY[d]
x.V()
return null},
$S:2}
A.lRT.prototype={
$0(){return new H.a4(new A.lRC(this.a,this.b,this.c),null)},
$S:z+8}
A.lRC.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=e.b,m=n>=760,l=y.p,k=B.a([],l),j=this.a,i=this.b
if(m)k.push(G.C(B.a([G.R(j,1),new B.u(280,o,A.ohN(i),o)],l),C.h,o,C.b,C.j,32,o,o))
else C.d.D(k,B.a([j,A.ohN(i)],l))
switch(this.c.a){case 0:n=i.c
n.toString
n=D.bI(n)
x=(n==null?$.bH():n).b
n=i.a.c
w=n.jl(n.at)
n=i.a.c
v=n.b.e
u=A1.vz(n)
n=i.c
n.toString
n=B.S(n,C.z)
n=n==null?o:n.gS()
t=(n==null?C.y:n).Z(1)
n=i.a.c.b.b
j=new E.e(n).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new E.e(n).gnu()
r=D.nZB(o,j,o,u.b,o,new E.e(n).q1(w,v),160*C.i.F(t,1,1.6),u.a,s)
s=i.a.c.b.b
q=B.h(B.a([B.d(new E.e(s).i("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),o,o,o,o,o,o,o,o,o,x.e,o,o,o,o,o),B.d(new E.e(s).aP(v),o,o,o,o,o,o,o,o,o,x.c,o,o,o,o,o),B.d(new E.e(i.a.c.b.b).pw(w,v),o,o,o,o,o,o,o,o,o,x.f,o,o,o,o,o)],l),C.v,o,C.b,C.j,4,C.c)
s=B.a([],l)
if(t>1.4)C.d.D(s,B.a([B.O(r,o,o),q],l))
else s.push(G.C(B.a([r,G.R(q,1)],l),C.h,o,C.b,C.j,24,o,o))
if(w>0)s.push(i.aIq(i.a.c.at))
n=A.ohW(i)
s.push(D.LY(!1,B.d(new E.e(i.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),Af.aDC,o,n))
s=D.cNG(B.h(s,C.k,o,C.b,C.j,12,C.c),o,AH.ql,o)
i=A.p2U(i,m)
n=m?G.C(B.a([G.R(s,2),G.R(i,3)],l),C.v,o,C.b,C.j,24,o,o):B.h(B.a([s,i],l),C.k,o,C.b,C.j,24,C.c)
break
case 1:n=m?(n-24)/2:o
p=A.oZh(i)
if(n==null){n=B.a([new Y.fY(A.of0(i),150,8,o),A.oeG(i)],l)
if(p!=null)n.push(p)
n.push(A.oem(i,220))}else{j=B.aM(A.of0(i),y.l)
if(p!=null)j.push(p)
n=B.a([new Y.fY(j,150,8,o),new Y.fY(B.a([A.oeG(i),A.oem(i,Math.max(220,n*7/12-45))],l),300,24,o)],l)}n=B.h(n,C.k,o,C.b,C.j,24,C.c)
break
default:n=o}k.push(n)
return B.h(k,C.k,o,C.b,C.j,24,C.c)},
$S:16}
A.lLI.prototype={
$0(){return this.a.a.c.k7(-1)},
$S:0}
A.lLJ.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=D.bI(p)
x=(p==null?$.bH():p).b.e
p=this.b
w=B.b6(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gS()
t=An.kG(r,w,v,u==null?C.y:u)
q=q.a.c
s=new E.e(q.b.b).pD(q.at,!0)
return B.d(t<=e.b?p:C.A.kj(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:102}
A.lLK.prototype={
$0(){return this.a.a.c.k7(1)},
$S:0}
A.lL2.prototype={
$1(d){var x=this.a.a.c
x.dy.a1(0,this.b,d)
x.V()
return null},
$S:121}
A.lL1.prototype={
$1(d){return d.a[0].j(0,this.a)},
$S:95}
A.lNf.prototype={
$0(){return A.lMi(this.a)},
$S:8}
A.lMG.prototype={
$1(d){return new A.aWN(this.a.a.c,this.b)},
$S:z+57}
A.lMF.prototype={
$1(d){return B.a([new B.Nx(new E.e(this.a.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),new A.lMu(this.b,d))],y.L)},
$S:460}
A.lMu.prototype={
$0(){var x=this.a.gbe()
x=x==null?null:x.a.c.oZ(x.gc9())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lNp.prototype={
$0(){return A.lQZ(this.a)},
$S:8}
A.lRv.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new D.DJ(B.d(new E.e(w).i("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,B.a([new D.Cn(B.d(new E.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lR8(d),!1,!1),new D.Cn(B.d(new E.e(w).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lR9(d),!0,!0)],y.K),x,x)},
$S:z+2}
A.lR8.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.lR9.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.lQL.prototype={
$1(d){return new B.n(AX.fh,d,null)},
$S:24}
A.lQg.prototype={
$1(d){var x=this.a
new A.lO4(x,d).$0()
x.V()
return null},
$S:z+38}
A.lO4.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lQh.prototype={
$1(d){var x=this.a
new A.lO2(x,d).$0()
x.V()
return null},
$S:10}
A.lO2.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lQi.prototype={
$1(d){var x=this.a
new A.lO1(x,d).$0()
x.V()
return null},
$S:z+39}
A.lO1.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lQj.prototype={
$1(d){var x=this.a
new A.lO0(x,d).$0()
x.V()
return null},
$S:3}
A.lO0.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lQk.prototype={
$2(d,e){return new E.e(this.a.a.c.b.b).aP(C.i.a3(d*60))},
$S:z+40}
A.lQl.prototype={
$1(d){var x=this.a
new A.lO_(x,d).$0()
x.V()
return null},
$S:10}
A.lO_.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.lQn.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=y.p,r=x.d
return e.b>=760?G.C(B.a([G.R(B.h(B.a([v,u,t],s),C.k,w,C.b,C.j,18,C.c),2),G.R(r,3)],s),C.v,w,C.b,C.j,24,w,w):B.h(B.a([v,r,u,t],s),C.k,w,C.b,C.j,18,C.c)},
$S:48}
A.iXo.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new E.e(s),q=t.gc9(),p=q.f?q.ju(r):C.dH,o=r.i("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:E.qe(q.a,q.b),m=B.V(2020,1,1,0,0,0,0),l=B.V(2040,12,31,0,0,0,0),k=y.p
k=B.a([D.nZy($.ds(),p.v(0,"start"),m,u,o,l,q.gqb(),n),D.DL(B.a([new A.c0G(r,r.i("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iWZ(t),u)],k),0,u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(D.bHw(u,x,u,u))
o=r.i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.bj)
for(m=y.o,w=0;w<3;++w){v=F.bi[w]
n.push(new D.rX(v.a,new B.M(E.az(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(D.b7w(n,o,new A.iX_(t),q,y.N))
s=r.i("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.i("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(D.nAh(u,p.v(0,"note"),q,s,5,2,new A.iX0(t)))
return B.h(k,C.k,u,C.b,C.j,12,C.c)},
$S:58}
A.iWZ.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWu(x,d).$0()
w.V()
return null},
$S:2}
A.iWu.prototype={
$0(){return this.a.gc9().c=this.b},
$S:0}
A.iX_.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWt(x,d).$0()
w.V()
return null},
$S:1}
A.iWt.prototype={
$0(){return this.a.gc9().d=this.b},
$S:0}
A.iX0.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWs(x,d).$0()
w.V()
return null},
$S:1}
A.iWs.prototype={
$0(){return this.a.gc9().e=this.b},
$S:0}
A.m8b.prototype={
$0(){return new H.a4(new A.m77(this.a),null)},
$S:z+8}
A.m77.prototype={
$2(b9,c0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4=null,b5="Today\u2019s plan",b6="\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645",b7="Plan f\xfcr heute",b8=B.S(b9,C.z)
b8=b8==null?b4:b8.gS()
b8=(b8==null?C.y:b8).Z(1)
x=B.S(b9,C.z)
x=x==null?b4:x.gS()
w=32*C.i.F((x==null?C.y:x).Z(1),1,1.25)
x=this.a
v=x.a.c.gnQ()
u=v.length===0?b4:B.fJ(D.nZH(new A.m6d(x),v,new A.m6e(x),x.a.c.gqy(),y.G),N.hD,b4,b4)
t=new E.e(x.a.c.b.b).i(b5,b6,"\u4eca\u65e5\u306e\u4e88\u5b9a",b7)
s=y.p
r=B.a([],s)
if(v.length===0)r.push(new H.cm(D.yX(!1,b4,24,b4,!1,b4,b4,b4,B.d(new E.e(x.a.c.b.b).i("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),b4,b4),N.hD))
q=x.a.c.b.b
p=B.d(new E.e(q).i("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4)
q=v.length===0?b4:new E.e(q).oK(new B.aX(v,new A.m6f(),B.aN(v).l("aX<1>")).gag(0),v.length)
q=q==null?b4:B.d(q,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4)
r.push(D.yX(!1,B2.U9,24,new A.m6g(x),!1,b4,b4,q,p,b4,b4))
o=D.DL(r,52,t,B1.kG)
n=x.a.c.gop()
t=new E.e(x.a.c.b.b).i("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
r=B.a([],s)
if(n.length===0)r.push(D.yX(!1,b4,24,b4,!1,b4,b4,b4,B.d(new E.e(x.a.c.b.b).i("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),b4,b4))
for(q=H.a0(n,0,y.a5),p=J.Q(q.a),q=q.b,m=new H.a1(p,q),l=y.w,k=y.O,j=y.bw;m.B();){i=m.c
i=i>=0?new B.v(q+i,p.gG()):B.N(B.a_())
h=i.a
g=i.b
i=n.length
f=x.c.q(j)
f=f==null?b4:f.w.c
e=(f==null?$.bH():f).a
f=h>0?e.x:C.F
i=h+1<i?e.x:C.F
i=B.h(B.a([new G.bt(1,C.aa,new B.aC(f,!0,C.bv,b4),b4),new G.bt(1,C.aa,new B.aC(i,!0,C.bv,b4),b4)],s),C.h,b4,C.b,C.j,0,C.c)
f=D.oC(e,b4).aeF(0.12,0)
d=x.a.c.b.b
a0=g.a
a1=E.az(a0[3],d)
d=new E.e(d).oc(g)
a2=x.c
a2.toString
a2=B.X(a2,C.z,l)
a2=a2==null?b4:a2.w
a2=a2==null?b4:a2.gS()
if((a2==null?C.y:a2).Z(1)>=1.5)a2="\n"
else a2=x.a.c.b.b===F.ab?"\u060c ":" \xb7 "
r.push(new B.ac(C.M,b4,C.a_,C.m,B.a([new B.dg(27,0,b4,0,2,b4,i,b4),new D.F8(new B.M(a1,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.M(d+a2+x.a.c.bR(a0[4]),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.u(13,13,new D.fO(f,b4,b4),new H.aB("today-blocks-lead-"+h,k)),b4,b4,b4,!1,b4,!1,b4,24,b4)],s),b4))}r.push(D.yX(!1,K.dFx,24,new A.m6h(x),!1,b4,b4,b4,B.d(new E.e(x.a.c.b.b).i("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),b4,b4))
a3=D.DL(r,52,t,A3.nN)
a4=x.a.c.gn8()
t=new E.e(x.a.c.b.b).i("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
r=B.a([],s)
if(a4.length===0)r.push(D.yX(!1,b4,24,b4,!1,b4,b4,b4,B.d(new E.e(x.a.c.b.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),b4,b4))
for(q=a4.length,a5=0;a5<a4.length;a4.length===q||(0,B.F)(a4),++a5){a6=a4[a5]
p=x.a.c.b.b
m=E.az(a6.b,p)
p=new E.e(p).gcv()[B.b9(a6.f)-1]
i=x.c
i.toString
i=B.X(i,C.z,l)
i=i==null?b4:i.w
i=i==null?b4:i.gS()
if((i==null?C.y:i).Z(1)>=1.5)i="\n"
else i=x.a.c.b.b===F.ab?"\u060c ":" \xb7 "
r.push(new D.F8(new B.M(m,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.M(p+i+x.a.c.bR(a6.d),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.c4(B3.ro,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,new H.aB("today-later-lead-"+a6.a,k)),b4,b4,new A.m6j(x,a6),!1,b4,!1,b4,24,b4))}a7=D.DL(r,52,t,A3.nP)
t=new E.e(x.a.c.b.b).i("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=B.a([],s)
for(q=y.x,a5=0;a5<5;++a5){a8=F.bb[a5]
p=a8.a
m=a8.b
l=E.az(m,x.a.c.b.b)
i=x.c.q(j)
i=i==null?b4:i.w.c
i=V.dV(b4,b4,b4,b4,b4,b4,b4,b4,new B.aE((i==null?$.bH():i).a.db,q),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,W.aJ,b4,b4)
f=x.a.c
m=E.az(m,f.b.b)
a9=f.jx(p)
A:{if(a9!=null){f=x.a.c.b.b
f=E.az(a9.b,f)
break A}f=new E.e(x.a.c.b.b).i("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}r.push(new D.F8(new B.M(m,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.M(f,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4),new B.a5(!0,new B.u(24,24,new AK.Hs(C.H,w,w,w,w,AL.eJ,new D.F6(l,b4,w,i,new H.aB("today-team-lead-"+p,k)),b4),b4),b4),b4,b4,b4,!1,b4,!1,b4,24,b4))}b0=D.DL(r,52,t,A3.l8)
t=x.c
t.toString
t=B.S(t,C.z)
t=t==null?b4:t.gS()
t=(t==null?C.y:t).Z(1)
r=x.a.c.hZ(F.ec)
b1=M.i_(new A.m6k(x,t>=1.6),x.a.c.a.f.$0(),r,y.k)
r=new A.m7A()
b2=new H.cm(A.p5x(x),x.x)
b3=new H.cm(A.p5T(x),x.z)
t=x.a.c.b.b
q=$.ds()
p=new E.e(t).gcv()[B.b9(q)-1]
m=t===F.ab?"\u060c ":" \xb7 "
q=new E.e(t).fO(q)
t=x.c
t.toString
t=D.bI(t)
if(t==null)t=$.bH()
l=x.c
l.toString
l=D.bI(l)
if(l==null)l=$.bH()
l=B.d(p+m+q,b4,b4,b4,b4,b4,b4,b4,b4,b4,t.b.e.u(l.a.cy),b4,b4,b4,b4,b4)
t=new E.e(x.a.c.b.b).i("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=x.c
q.toString
q=D.bI(q)
t=B.a([B.h(B.a([l,B.J(b4,b4,b4,B.d(t,b4,b4,b4,b4,b4,b4,b4,b4,b4,(q==null?$.bH():q).b.b,b4,b4,b4,b4,b4),!1,b4,b4,b4,b4,b4,!1,b4,!1,b4,b4,!0,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,C.o,b4)],s),C.v,b4,C.b,C.j,4,C.c)],s)
if(c0.b>=590*b8)C.d.D(t,B.a([U.ms(b4,B.a([new U.fM(b4,b4,B.a([b2,C.ai,b3],s))],y.S),A2.oN,R.dO,R.he),A.p4Q(x,o,b0,u,v.length!==0),G.C(B.a([G.R(r.$1(B.a([a3,a7],s)),1),G.R(b1,1)],s),C.v,b4,C.b,C.j,24,b4,b4)],s))
else{b8=u==null?o:B.h(B.a([B.h(B.a([D.awo(B.d(new E.e(x.a.c.b.b).i(b5,b6,"\u4eca\u65e5\u306e\u4e88\u5b9a",b7),b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4,b4)),u],s),C.k,b4,C.b,C.j,0,C.c),D.DL(o.d,o.r,b4,o.a)],s),C.k,b4,C.b,C.j,12,C.c)
C.d.D(t,B.a([b2,b3,B.fJ(b8,x.y,b4,b4),a3,b0,b1,a7],s))}return r.$1(t)},
$S:9}
A.m6e.prototype={
$1(d){return E.az(d.b,this.a.a.c.b.b)},
$S:z+7}
A.m6d.prototype={
$2(d,e){return A.p4Z(this.a,e)},
$S:z+41}
A.m6f.prototype={
$1(d){return d.y},
$S:z+1}
A.m6g.prototype={
$0(){return this.a.bq(F.d_)},
$S:0}
A.m6h.prototype={
$0(){return this.a.bq(F.fq)},
$S:0}
A.m6j.prototype={
$0(){return this.a.d3(this.b)},
$S:0}
A.m6k.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=this.a,l=new E.e(m.a.c.b.b).i("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),k=B.a([],y.p)
if(J.fi(m.a.c.as.a[0]))k.push(D.yX(!1,n,24,n,!1,n,n,n,B.d(new E.e(m.a.c.b.b).i("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,n))
else{x=B.a([],y.cA)
for(w=J.Q(m.a.c.as.a[0]),v=this.b,u=e.b;w.B();){t=w.gG()
s=m.a.c
r=s.b.b
q=t.a
s=new E.e(r).ln(t,s.bS(q[3]))
if(v)r=n
else{r=m.a.c.b.b
p=q[0]
u.toString
p=new B.M(new E.e(r).mQ(p,u),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=p}p=m.a
if(v){p=p.c.b.b
o=E.az(q[4],p)
q=q[0]
u.toString
q=new E.e(p).mQ(q,u)
q=o+"\n"+B.lI(q," ","\xa0")}else{p=p.c.b.b
p=E.az(q[4],p)
q=p}x.push(new D.a6e(new B.M(s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),r,new B.M(q,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!1))}k.push(new B.n(I.b1,new D.b7z(x,Bn.l6),n))}return D.DL(k,52,l,K.fm2)},
$S:z+42}
A.m7A.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:63}
A.lZe.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=o.c
n.toString
n=D.bI(n)
if(n==null)n=$.bH()
x=o.c
x.toString
x=D.bI(x)
if(x==null)x=$.bH()
x=D.iR(n.a,x.d.a.d)
o=o.c
o.toString
o=D.bI(o)
o=B.b0((o==null?$.bH():o).d.a.d)
n=y.p
w=B.a([],n)
for(v=H.a0(d.d,0,y.l),u=J.Q(v.a),v=v.b,t=new H.a1(u,v),s=d.r;t.B();){r=t.c
r=r>=0?new B.v(v+r,u.gG()):B.N(B.a_())
q=B.a([],n)
if(r.a>0)q.push(new D.a_p(s==null?52:s,2,p))
q.push(r.b)
C.d.D(w,q)}return new D.fO(x,new B.fm(o,p,C.ar,B.h(w,C.k,p,C.cF,C.f,0,C.c),p),d.a)},
$S:z+43}
A.lZf.prototype={
$3$level(d,e,f){var x=f?R.he:R.nq
return U.ms(null,B.a([new U.fM(null,null,B.a([d,C.ai,e],y.p))],y.S),A2.oN,R.dO,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:187}
A.m_h.prototype={
$2(d,e){var x=y.be
return new D.vm(this.a,Az.FK(C.H,new B.aK(this.b,null),null,new B.bl(y.m.a(e.a),new B.br(0.96,1,x),x.l("bl<bN.T>"))),null)},
$S:z+44}
A.m0B.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.m17.prototype={
$0(){var x=0,w=B.ah(y.H),v=this,u,t,s,r
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new E.e(s.c.b.b).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new E.e(s.c.b.b).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=v.c
x=2
return B.a9(A.p5e(t,new A.m1J(r,t,48*C.i.F(s,1,1.6),s,v.d,v.e)),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oq(u)
t.as=s.gfv()
t.V()}return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.m1J.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([new D.Cn(B.d(new E.e(n.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.m1x(d),!1,!1)],y.K),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.c)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.F)(x),++u){t=x[u]
s=n.a.c
j.push(new A9.c0(E.az(t.b,s.b.b),q,q,q,q,B.a([s.bR(t.d)],v),q,!0,t.a))}x=r.f
return new D.DJ(o,A9.r5(!0,j,q,new A.m1y(n),new A.m1z(n),q,q,new A.m1f(n,x,l),new A.m1g(x),l*k,q,new A.m1h(d),q,p),m,q,q)},
$S:z+2}
A.m1x.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.m1h.prototype={
$1(d){var x=B.fQ(d.x)
B.ay(this.a,!1).aI(x)
return null},
$S:z+45}
A.m1z.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return D.bIe(e.a,!0,x,x,e.b,x,x,x,new E.e(t).i(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,1,x,x,new A.m1a(e),Bl.km,!1,new E.e(t).i(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x)},
$S:z+46}
A.m1a.prototype={
$1(d){return this.a.c.$0()},
$S:1}
A.m1y.prototype={
$1(d){var x=null
return new B.n(AQ.aX,B.d(new E.e(this.a.a.c.b.b).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:27}
A.m1f.prototype={
$3(d,e,f){var x,w,v=null,u=B.d(e.a,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
if(f.k(0,C.u)){x=this.a.a.c.b.b===F.ab?Z.aCY:Z.aCz
x=B.aS(x,v,v,this.b.cy,v,v,v,v,v,v,v,16,v,v)}else x=v
w=B.al(y.cD)
if(f.k(0,C.u))w.E(0,C.T)
if(f.k(0,C.B))w.E(0,C.B)
return D.awk(v,!1,u,w,V.dV(v,v,v,v,v,v,v,v,v,v,v,v,new B.aE(new B.D(0,this.c),y.T),v,v,v,v,v,v,v,v,W.aJ,v,v),x)},
$S:z+47}
A.m1g.prototype={
$3(d,e,f){var x=null
return B.h(B.a([e,new G.at(1,C.R,new D.fO(D.iR(this.a,12),new B.n(Bd.b2,f,x),x),x)],y.p),C.k,x,C.b,C.f,8,C.c)},
$S:128}
A.m_X.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ae:d.dJ(s.a)
x=new E.e(t).oC(s)
u=new E.e(u.a.c.b.b).pj(x)
t=w.e
t=w.d?t.cy:t.dx
return new B.ht(B.J(v,v,v,Aa.cL(C.C,B.d(x,N.jz,v,v,v,v,v,v,v,v,w.c.a.vK(t,A6.a7,43,1.12),v,C.U,v,v,v),A0.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:98}
A.m0C.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=E.az(x.c.b,v)}else v=new E.e(v.c.b.b).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,N.jy,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:337}
A.m0D.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.a.c,s=e.b
s.toString
x=t.qq(s)
A:{if(x!=null){t=x.b
s=x.a
w=C.i.F(t/s,0,1)
u=u.a.c.b.b
s=new B.n(B_.dE,B.h(B.a([D.nZG(12,new E.e(u).i("Time against estimate","\u0627\u0644\u0648\u0642\u062a \u0645\u0642\u0627\u0628\u0644 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u306b\u5bfe\u3059\u308b\u6642\u9593","Zeit gegen\xfcber Sch\xe4tzung"),w),B.d(new E.e(u).pG(t,s),v,v,v,v,v,v,v,v,v,this.b.f,v,v,v,v,v)],y.p),C.k,v,C.b,C.j,6,C.c),v)
u=s
break A}u=C.ai
break A}return u},
$S:118}
A.m0E.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:89}
A.m0F.prototype={
$2(d,e){var x,w,v=this,u=null,t=B.aS(Ae.pt,u,u,u,u,u,u,u,u,u,u,14*C.i.F(v.a,1,1.4),u,u),s=v.b.a.c,r=s.b.b,q=D.LY(!1,B.d(new E.e(r).i("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),t,Ad.i1,s.goV())
t=v.c.length===0
s=t?u:v.d
x=D.ky(B.d(new E.e(r).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!1,Ad.im,s)
if(v.e)w=Ac.tT(q,u,u,u,x,8)
else{t=t?u:v.d
w=D.LY(!1,B.d(new E.e(r).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),Af.aDD,u,t)}t=e.d<1/0?C.aa:C.R
return B.h(B.a([new G.at(1,t,v.f,u),w],y.p),C.k,u,C.cF,C.f,12,C.c)},
$S:16}
A.m3W.prototype={
$4(d,e,f,g){var x=null,w=this.b
return new D.fO(D.iR(this.a,10),new B.n(C.dG,B.J(x,x,x,B.h(B.a([B.d(e,x,x,x,x,x,x,x,x,x,w.r,x,x,x,x,x),Aa.cL(C.C,B.d(f,x,x,x,x,x,x,x,x,x,w.c.de(A6.a7),x,x,x,x,x),A0.aB)],y.p),C.k,x,C.cF,C.j,3,C.c),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e+", "+g,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),x),new H.aB("today-stat-"+d,y.O))},
$S:391}
A.m3H.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=B.S(d,C.z)
p=p==null?q:p.gS()
p=(p==null?C.y:p).Z(1)
x=r.a
w=x.a.c
v=new E.e(w.b.b).cR(w.gjg().length)
u=new E.e(x.a.c.b.b).aP(r.b)
w=x.a.c.b.b
t=new A.dIr(new E.e(w),r.c,e.b/p<230,q)
p=r.d
s=y.p
s=B.a([U.ms(q,B.a([new U.fM(q,q,B.a([p.$4("tasks",new E.e(w).i("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,v),C.ai,p.$4("hours",new E.e(x.a.c.b.b).i("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,u)],s))],y.S),AG.Zj,R.dO,R.he)],s)
if(e.d<1/0)s.push(G.R(t,1))
else{p=B.S(d,C.z)
p=p==null?q:p.gS()
s.push(new B.u(q,136*C.i.F((p==null?C.y:p).Z(1),1,1.5),t,q))}return B.h(s,C.k,q,C.b,C.j,12,C.c)},
$S:16}
A.lZH.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.lZG.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=o.c
n.toString
n=D.bI(n)
x=(n==null?$.bH():n).a
n=D.iR(x,6)
w=x.dx
v=x.a===C.J?0.64:0.52
u=n.Jm(B.A(x.r,w,v))
v=q.b
o=B.d(E.az(v.b,o.a.c.b.b),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
n=B.d(q.c,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
t=v.y
if(t)w=V.dV(p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,W.aJ,p,new B.aE(B.di(p,p,w,p,C.ky,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p),y.e))
else w=q.d?V.dV(p,p,p,p,p,p,p,p,new B.aE(x.cy,y.x),p,p,p,p,p,p,p,p,p,p,p,p,W.aJ,p,A8.b5S):p
s=t||e.k(0,C.B)?1:0
r=x.k2
s=u.Jt(e.k(0,C.u)?r:r.C(0),s)
return D.yX(!1,new D.kI(p,s,B.b8(t?B.aS(S.de,p,p,x.cy,p,p,p,p,p,p,p,17,p,p):p,24,p),new H.aB("today-plan-lead-"+v.a,y.O)),24,p,!1,p,w,n,o,p,p)},
$S:z+48}
A.jph.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.jhY.prototype={
$2(d,e){var x,w,v,u=null,t=C.i.F(e.b*0.55,0,20),s=this.a,r=s.c,q=r<=0
if(q)x=0
else{w=e.d
r=w*r
x=C.i.F(r<t?t:r,0,w)}r=this.b
w=t/2
v=D.iR(r,w)
if(q)s=new B.u(t,2,new B.aC(r.dx,!0,u,u),u)
else{q=B.b0(w+2)
s=s.d?AV.e_(r.CW,1,C.N,2):u
w=new B.aj(new B.am(u,u,s,q,u,u,u,C.V),C.S,new B.u(t,x,new D.fO(D.y3(r,w).pa(0),u,u),u),u)
s=w}return B.O(new B.u(t,u,new D.fO(v,new B.a7(Av.bf,u,u,s,u),u),u),u,u)},
$S:87}
A.mo_.prototype={
$1(d){return new D.a6f(d,null)},
$S:z+51}
A.mnF.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new D.DJ(B.d(new E.e(w).i("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new E.e(w).i("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.a([new D.Cn(B.d(new E.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.mn6(d),!1,!1),new D.Cn(B.d(new E.e(w).i("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.mn8(d),!1,!0),new D.Cn(B.d(new E.e(w).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.mn9(d),!0,!1)],y.K),x,x)},
$S:z+2}
A.mn6.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.mn8.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.mn9.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.moD.prototype={
$0(){return this.a.bq(this.b)},
$S:0}
A.mmg.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=this.a,j=k.a.c
if(!j.f){j=j.b.b
x=B.d(new E.e(j).i("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
return A.awn(D.awt(B.a([D.LY(!1,B.d(new E.e(j).i("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,l,new A.mlD(k))],y.p),l,l,O.Gc,x),l,!1,!0,l)}w=B.X(d,C.a2,y.w).w.a.a
j=B.a([],y.d)
for(x=H.a0(B.a([new B.v(k.x,L.aG),new B.v(k.y,L.bt),new B.v(k.z,L.bt),new B.v(k.Q,L.aG)],y.U),0,y.b),v=J.Q(x.a),x=x.b,u=new H.a1(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gG()):B.N(B.a_())
s=t.a
r=t.b
t=k.a.c.b.b
j.push(new D.a6h(r.a,new E.e(t).gkx()[s].a,new E.e(t).gkx()[s].b,r.b))}x=k.a.c
v=x.cy
if(w<600)u=L.bn
else u=w<1024?L.cB:L.bP
t=x.ax
q=B.a([],y.aZ)
for(p=0;p<4;++p){o=F.bJ[p]
n=new E.e(k.a.c.b.b)
m=o.a
q.push(new P.dZ([n.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),n.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),n.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][m],new B.c4(A5.rJ[m],l,l,l,l,l,l,l,l,l,l,l,l,l),l,!0,l))}n=k.a.c.r.a
switch(n){case 0:m=A.p69(k)
break
case 1:m=A.p2z(k)
break
case 2:m=A.p3w(k)
break
case 3:m=A.p3i(k)
break
default:m=l}return D.nZS(Bf.uU(B.J(l,l,l,new M.jG(m,l),!0,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.o,l),new A.mlE(k),q,!1,u,l,l,new A.mlF(k),l,new A.mlH(k),n,t==null),x.gqe(),v,j)},
$S:142}
A.mlD.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fh(F.bl)
return null},
$S:0}
A.mlH.prototype={
$1(d){return this.a.bq(F.bJ[d])},
$S:2}
A.mlE.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=f.b,k=l===L.bP,j=l===L.cB,i=f.a,h=i.k(0,C.Y)
l=this.a
x=l.c
x.toString
x=D.bI(x)
w=(x==null?$.bH():x).a
if(h)v=k&&w.a===C.J?w.db:w.cy
else v=w.dx
u=B.ne(e.b,new B.bc(20,m,m,m,m,v,m,m,m),m)
x=e.a
l=l.c
if(k){l.toString
l=D.bI(l)
l=(l==null?$.bH():l).b.e}else{l.toString
l=D.bI(l)
l=(l==null?$.bH():l).b.r}l=D.KS(l.u(v),w)
t=B.d(x,m,m,m,m,m,m,m,m,m,l,k?C.X:C.a1,m,m,m,m)
if(!k)s=D.iR(w,14)
else s=h?D.eBm(w,m,12):D.bvp(w,m,1,0,12)
r=w.b.C(0)
l=h||i.k(0,C.B)||i.k(0,C.T)?s:D.ud(r,m,m,C.F,C.F,v,C.F,0,0,C.F,r,14,O.lZ,m,m,m,r,0)
q=w.k2
p=l.tI(i.k(0,C.u)?q:q.C(0))
l=k?12:1
q=k?10:6
o=y.p
if(k)o=G.C(B.a([u,G.R(t,1)],o),C.h,m,C.b,C.j,12,m,m)
else{o=B.a([u],o)
if(!j)o.push(t)
o=B.h(o,C.h,m,C.b,C.f,2,C.c)}n=new B.n(Aj.eC,new D.fO(p,new B.n(new B.K(l,q,l,q),o,m),m),m)
return j?D.nAi(n,x):n},
$S:z+52}
A.mlF.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=e.a
if(l===L.bn){l=this.a
x=l.c
x.toString
x=D.bI(x)
w=(x==null?$.bH():x).b.r
x=B.a([],y.t)
for(v=y.I,u=y.w,t=0;t<4;++t){s=F.bJ[t]
r=new E.e(l.a.c.b.b)
r=[r.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),r.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),r.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),r.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s.a]
q=d.q(v).w
p=B.X(d,C.z,u)
p=p==null?m:p.w
p=p==null?m:p.gS()
if(p==null)p=C.y
x.push(C.i.cd(An.kG(m,new B.bS(r,m,m,C.a3,m,m,m,m,m,m,w),q,p)+18))}o=C.d.cM(x,new A.mkV((B.X(d,C.a2,u).w.a.a-8)/4))
l=B.a([],y.p)
for(v=e.b,t=0;t<4;++t){s=F.bJ[t]
u=o?1:x[s.a]
l.push(new G.bt(u,C.aa,v[s.a],m))}return D.bHe(H.es(!0,new B.n(AS.pk,G.C(l,C.h,m,C.b,C.j,0,m,m),m),!0,!1,C.G,!0,!1),C.fA)}n=l===L.bP
l=n?240:68
x=n?15:8
v=n?C.C:C.H
u=this.a
r=u.c
if(n){r.toString
r=D.bI(r)
if(r==null)r=$.bH()
u=u.c
u.toString
u=D.bI(u)
if(u==null)u=$.bH()
u=B.d("Stint",m,m,m,m,m,m,m,m,m,D.KS(r.b.c,u.a),m,m,m,m,m)}else{r.toString
u=D.bI(r)
u=B.aS(Bg.rq,m,m,(u==null?$.bH():u).a.cy,m,m,m,m,m,m,m,m,m,m)}u=B.a([new B.u(m,56,new B.n(new B.ak(x,0,8,0),new B.a7(v,m,m,u,m),m),m),AU.bg],y.p)
C.d.D(u,e.b)
return new B.u(l,m,D.bHe(H.es(!0,new B.n(AB.jG,B.h(u,C.k,m,C.b,C.j,0,C.c),m),!0,!1,C.G,!0,!0),C.fB),m)},
$S:z+53}
A.mkV.prototype={
$1(d){return d<=this.a},
$S:42}
A.mp_.prototype={
$3(d,e,f){return new E.e(this.a.a.c.b.b).aP(C.i.a3(d*60))},
$S:z+54}
A.l_y.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfC().b,u=new A.l_z(w),t=new A.l_A(v),s=t.$1(C.ag),r=t.$1(C.J),q=x
switch(v.a.a){case 0:break
case 1:q=C.ag
break
case 2:q=C.J
break}return D.nZp(q,new A.l_v(w,v),r,!1,x,new B.m8(v.b.b,x,x),x,new A.l_w(u),new A.l_x(u),N.hU,s,"Stint")},
$S:z+55}
A.l_z.prototype={
$1(d){var x=this.a
return new A.cq3(x.gfC(),x.e)},
$S:7}
A.l_A.prototype={
$1(d){var x=this.a,w=D.oxp(x.r,x.f,d)
if(x.c)return w.lS(Ar.ik)
return w},
$S:z+56}
A.l_w.prototype={
$1(d){return B.a([A.nJR(this.a)],y.ci)},
$S:159}
A.l_x.prototype={
$1(d){return A.nJR(this.a)},
$S:108}
A.l_v.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.X(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.y}else q=new B.c6(q)
q=r.pe(!0,q)
r=this.a
x=B.aA(y.c8,y.aI)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a1(0,new B.cI(C.cV,!u,!1,!1,u,C.aP),new A.l_t(r))}e.toString
return new M.hE(s,B.hI(Bt.E9(new B5.hv(x,e,t),new A.l_u(r)),q),t)},
$S:z+37}
A.l_u.prototype={
$0(){var x=this.a.e.gbe()
return x==null?null:x.ii()},
$S:0}
A.l_t.prototype={
$0(){var x=this.a.e.gbe()
return x==null?null:x.ht()},
$S:0}
A.mB_.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:134};(function aliases(){var x=A.ch4.prototype
x.bvv=x.aV
x.bvw=x.az})();(function installTearOffs(){var x=a._instance_0u,w=a.installInstanceTearOff,v=a._instance_1u
var u
x(u=A.c3u.prototype,"giC","ci",6)
w(u,"gkB",0,0,null,["$1","$0"],["di","kC"],36,0,0)
v(u,"gcnj","cnk",10)
v(u=A.bum.prototype,"gkb","d3",49)
x(u,"gir","ht",3)
x(u,"giy","ek",6)
x(u,"glf","ii",3)
x(A.cuk.prototype,"giK","m",3)})();(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(A.ch4,G.iZ)
w(A.d0r,A.ch4)
w(A.d0d,A.d0r)
v(B.dW,[A.hhs,A.iNq,A.iNr,A.iLu,A.iNS,A.iQd,A.ip2,A.ioH,A.ioJ,A.mfG,A.mg0,A.lyt,A.lxZ,A.lBc,A.lCH,A.loY,A.loZ,A.loC,A.lp_,A.lnq,A.ln7,A.lnr,A.lns,A.lzR,A.lzF,A.lz6,A.lzh,A.ly7,A.lux,A.lvb,A.lvc,A.mzL,A.lRT,A.lLI,A.lLK,A.lNf,A.lMu,A.lNp,A.lR8,A.lR9,A.lO4,A.lO2,A.lO1,A.lO0,A.lO_,A.iWu,A.iWt,A.iWs,A.m8b,A.m6g,A.m6h,A.m6j,A.m17,A.m1x,A.lZH,A.mn6,A.mn8,A.mn9,A.moD,A.mlD,A.l_u,A.l_t])
w(A.cHw,B.be)
v(B.k,[A.c3b,A.aZH,A.aWN,A.bUE,A.cq3])
v(B.m,[A.c3u,A.esa,A.c4_,A.bum,A.ehe])
v(B.dX,[A.iMG,A.iMH,A.iM1,A.iUa,A.iTO,A.iQp,A.iQo,A.ioN,A.mfk,A.meJ,A.me4,A.me7,A.lFw,A.lFh,A.lEr,A.lDQ,A.lCI,A.lB6,A.lwo,A.lvY,A.ltL,A.lva,A.ms0,A.lRC,A.lLJ,A.lQk,A.lQn,A.iXo,A.m77,A.m6d,A.m6k,A.m_h,A.m1z,A.m0D,A.m0E,A.m0F,A.m3H,A.jph,A.jhY,A.mmg,A.mlF,A.l_y,A.l_v])
v(B.dc,[A.iOJ,A.iOL,A.iM0,A.iOe,A.iQe,A.iQf,A.iQg,A.iPp,A.iPq,A.iQh,A.iQj,A.iQk,A.iQl,A.iQm,A.iQn,A.ioT,A.ioI,A.me5,A.ks4,A.lFX,A.lFW,A.lFL,A.lEw,A.lEv,A.lEt,A.lEu,A.lA7,A.lyC,A.lCA,A.lBd,A.lCB,A.lCC,A.lBb,A.lCD,A.lBa,A.lCE,A.lB9,A.lCG,A.lB8,A.lnn,A.lnp,A.lpO,A.lzg,A.lwV,A.lwn,A.lsG,A.lr3,A.lsH,A.lr1,A.lsJ,A.lr0,A.lsK,A.lr_,A.lsL,A.lqZ,A.lsM,A.lqY,A.lsN,A.lqX,A.lvA,A.luH,A.lvz,A.luI,A.mAh,A.mAf,A.mzM,A.mAi,A.mzK,A.ll7,A.lS9,A.lL2,A.lL1,A.lMG,A.lMF,A.lRv,A.lQL,A.lQg,A.lQh,A.lQi,A.lQj,A.lQl,A.iWZ,A.iX_,A.iX0,A.m6e,A.m6f,A.m7A,A.lZe,A.lZf,A.m0B,A.m1J,A.m1h,A.m1a,A.m1y,A.m1f,A.m1g,A.m_X,A.m0C,A.m3W,A.lZG,A.mo_,A.mnF,A.mlH,A.mlE,A.mkV,A.mp_,A.l_z,A.l_A,A.l_w,A.l_x,A.mB_])
v(B.i,[A.c0G,A.dIr,A.dE9])
w(A.cpw,B.jz)
w(A.bu4,B.tu)
w(A.cuk,D.awx)
w(A.emP,A.cuk)
w(A.emE,D.Ph)
x(A.ch4,B.bK)
x(A.cuk,M.R3)})()
B.cF(b.typeUniverse,JSON.parse('{"d0d":{"iZ":[],"bK":["iZ"],"P":[],"aY":[]},"d0r":{"iZ":[],"bK":["iZ"],"P":[],"aY":[]},"cHw":{"be":[],"aV":[],"b":[]},"c3b":{"k":[],"b":[]},"aZH":{"k":[],"b":[]},"aWN":{"k":[],"b":[]},"c4_":{"m":["aWN"]},"bum":{"m":["cq3"]},"bUE":{"k":[],"b":[]},"cq3":{"k":[],"b":[]},"c3u":{"m":["c3b"]},"c0G":{"i":[],"b":[]},"esa":{"m":["aZH"]},"cpw":{"jz":[]},"bu4":{"tu":[]},"emP":{"awx":["by"],"kp":["by"],"Y":[],"kp.R":"by"},"emE":{"Ph":["by"],"cG":["by"]},"dIr":{"i":[],"b":[]},"dE9":{"i":[],"b":[]},"ehe":{"m":["bUE"]}}'))
var y=(function rtii(){var x=B.L
return{m:x("cC<t>"),h:x("eY"),k:x("aZ"),I:x("e8"),C:x("Bf<er>"),B:x("Bf<ep>"),J:x("Bf<y>"),V:x("rX<eY>"),q:x("rX<ef>"),o:x("rX<l>"),f:x("rX<e2>"),_:x("rX<e0>"),u:x("rX<t>"),D:x("H7"),E:x("o<fN>"),P:x("o<LZ>"),M:x("o<awg>"),a:x("o<U4>"),Y:x("o<Ph<by>>"),i:x("o<Pi>"),K:x("o<Cn>"),Q:x("o<Pj>"),Z:x("o<a6c>"),g:x("o<Bf<er>>"),z:x("o<Bf<ep>>"),j:x("o<Bf<y>>"),ak:x("o<rX<eY>>"),bG:x("o<rX<ef>>"),bj:x("o<rX<l>>"),cs:x("o<rX<e2>>"),aM:x("o<rX<e0>>"),cT:x("o<rX<t>>"),F:x("o<DK>"),cl:x("o<U5>"),ad:x("o<Pp>"),cA:x("o<a6e>"),d:x("o<a6h>"),R:x("o<fy>"),bn:x("o<dA>"),c:x("o<c0>"),aZ:x("o<dZ>"),U:x("o<+(dR<m<k>>,jF)>"),L:x("o<+label,run(l,~())>"),ci:x("o<da<@>>"),s:x("o<l>"),S:x("o<fM>"),p:x("o<b>"),cw:x("o<t>"),t:x("o<x>"),n:x("dA"),r:x("aq<fr>"),c7:x("aq<m<k>>"),c1:x("aq<c4_>"),bq:x("aq<bum>"),w:x("eZ"),ax:x("a8"),W:x("er"),b:x("+(dR<m<k>>,jF)"),a5:x("+date,end,id,note,project,start(aZ,x,l,+(l,l,l,l),l,x)"),c8:x("hd"),cN:x("ra"),v:x("FM"),aa:x("ef"),N:x("l"),G:x("by"),b9:x("ep"),cL:x("e2"),A:x("e0"),be:x("br<t>"),aF:x("lX<l>"),O:x("aB<l>"),cb:x("aB<l?>"),l:x("b"),cD:x("Z"),x:x("aE<f?>"),T:x("aE<D?>"),e:x("aE<aH?>"),bw:x("bmR"),y:x("y"),bk:x("t"),bL:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){K.cDs=new D.a_p(0,2,null)
K.cE1=new D.a_t(20,null,null)
K.dEc=new B.c4(AA.kl,16,null,null,null,null,null,null,null,null,null,null,null,null)
K.dEl=new B.c4(At.Ly,16,null,null,null,null,null,null,null,null,null,null,null,null)
K.dEw=new B.c4(S.de,16,null,null,null,null,null,null,null,null,null,null,null,null)
K.dF_=new B.c4(S.hl,18,null,null,null,null,null,null,null,null,null,null,null,null)
K.dFx=new B.c4(Bi.ps,null,null,null,null,null,null,null,null,null,null,null,null,A8.b5B)
K.cE_=new D.awq(null,25,null)
K.en5=new B.n(I.b1,K.cE_,null)
K.fm2=new H.aB("today-feed-well",y.O)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pID","oCM",()=>{var w,v,u,t,s=B.a([],B.L("o<p0>"))
for(w=$.nPU(),v=w.length,u=0;u<w.length;w.length===v||(0,B.F)(w),++u){t=w[u]
s.push(M.wB(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["+TF8IvHqWBbjD40bzqwSXw0kx1Y="]=a.current})($__dart_deferred_initializers__);