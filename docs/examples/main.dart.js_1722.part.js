((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A5,A6,Ao,Ap,H,U,A7,Aq,Ar,As,V,At,Au,Av,Aw,Ax,Ay,Az,AA,AB,AC,A8,W,A9,AD,AE,AF,X,Aa,AG,A_,A={
o0y(d,e,f,g,h,i){return new A.cQ8(f,i,d,g,h,e)},
cQ8:function cQ8(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
fEK:function fEK(d,e,f){this.a=d
this.b=e
this.c=f},
cQC:function cQC(d,e,f,g){var _=this
_.d=d
_.r=e
_.w=f
_.a=g},
fGp:function fGp(d,e){this.a=d
this.b=e},
cPW:function cPW(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.a=j},
b8M:function b8M(d,e,f){this.f=d
this.b=e
this.a=f},
o0t(d){return new A.cQ0(d,null)},
cQ0:function cQ0(d,e){this.d=d
this.a=e},
dzA:function dzA(d,e){this.b=d
this.a=e},
ofg(d){var x,w,v,u,t=Q.wG(d.a.c).a,s=t[3],r=t[1],q=t[0],p=t[2]
t=d.a.c.b.b
x=new D.e(t).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
t=new D.e(t).aP(s)
w=new D.e(d.a.c.b.b).n4(s)
v=r===0
u=v?null:new D.e(d.a.c.b.b).aP(Math.abs(r))
v=v?null:new D.e(d.a.c.b.b).i("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche")
w=A.nBc(u,r>0,v,x,t,w)
t=d.a.c.b.b
x=new D.e(t).i("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
t=new D.e(t).aP(q)
v=new D.e(d.a.c.b.b).n4(q)
return B.a([w,A.nBc(null,!0,new D.e(d.a.c.b.b).qA(p),x,t,v)],y.g)},
oZf(d){var x,w,v,u=d.a.c.glz().length
A:{if(0===u){x=null
break A}x=d.a.c
w=x.b.b
v=new D.e(w).i("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pS(x.gq8(),u)
x=A.nBc(null,!0,new D.e(d.a.c.b.b).i("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,x,null)
break A}return x},
oeU(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wE(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).i(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).i(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glt()
r=E.o0x(t.b,60,0,t.a,p,Q.wF(s),r,t.c)
return B.h(B.a([E.a6T(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),E.fE2(r)],y.p),C.k,x,C.b,C.j,0,C.c)},
oek(d,e){var x,w,v,u,t,s=null,r="Estimate and actual time",q="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",p="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",o="Gesch\xe4tzte und tats\xe4chliche Zeit",n=d.a.c.b.b,m=new D.e(n).i(r,q,p,o)
n=new D.e(n).i("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.cQ(x)
n=B.d(n,s,s,s,s,s,s,s,s,s,(x==null?$.cN():x).b.f,s,s,s,s,s)
x=d.a.c
w=new D.e(x.b.b).i(r,q,p,o)
x=Q.wC(x)
v=d.a.c
u=new D.e(v.b.b).glt()
v=Q.wD(v)
t=y.p
u=B.h(B.a([n,E.o0F(new D.e(d.a.c.b.b).i("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.ks2(d),e,w,v,x,u)],t),C.k,s,C.b,C.j,12,C.c)
return B.h(B.a([E.a6T(B.d(m,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),s),E.fE2(u)],t),C.k,s,C.b,C.j,0,C.c)},
p2x(d){var x=null
return Bc.w5(B.J(x,x,x,B.ug(C.m,x,d.f,C.e7,B.va(),new A.lFS(d),x,x,C.jn,!1,x,C.jx),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lFT(d),y.H)},
ogR(d){return new A.lyr(d)},
ohk(d){var x
d.e.fP(I.dv)
x=d.a.c
new A.lA5().$1(x.c)
x.V()},
lqo(d){var x=0,w=B.ah(y.H)
var $async$lqo=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=2
return B.a9(d.bO(),$async$lqo)
case 2:if(f&&d.c!=null)d.a.c.po()
return B.af(null,w)}})
return B.ag($async$lqo,w)},
p1q(d){return new A.lxX(d)},
lAv(d,e){var x=0,w=B.ah(y.H),v,u
var $async$lAv=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:x=e===F.dD&&d.a.c.ax!=null?3:4
break
case 3:x=5
return B.a9(d.bO(),$async$lAv)
case 5:if(!g||d.c==null){x=1
break}d.a.c.cY(null)
case 4:u=d.a.c
u.y=e
u.V()
case 1:return B.af(v,w)}})
return B.ag($async$lAv,w)},
p26(d,e,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null,i=d.a.c,h=i.c,g=i.gj6(),f=J.hq(d.a.c.as.a[6])&&h.gnB()
i=d.a.c
x=i.b.b
w=B.d(new D.e(x).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
v=new D.e(x).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe")
u=A.p1q(d)
v=E.Up(E.z4(!1,B.aS(At.zA,j,j,j,j,j,j,j,j,j,j,j,j,j),j,u,v,j),v)
x=new D.e(x).i("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
u=y.p
t=E.b8z(B.a([v,E.Up(E.z4(!1,B.aS(B6.qp,j,j,j,j,j,j,j,j,j,j,j,j,j),j,i.ge0(),x,j),x),d.giP()],u),j,w)
w=d.a.c.b.b
w=B.a([E.o0G(d.e,new D.e(w).i("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.lCq(d),new D.e(w).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aK(new A.lCr(d,a0),j)],u)
if(a0){i=new D.e(d.a.c.b.b).i("View","\u0637\u0631\u064a\u0642\u0629 \u0627\u0644\u0639\u0631\u0636","\u8868\u793a","Ansicht")
x=B.a([],y.d)
for(v=y.ao,s=0;s<2;++s){r=M.jk[s]
q=new D.e(d.a.c.b.b)
x.push(new E.qA(r,new B.M([q.i("List","\u0642\u0627\u0626\u0645\u0629","\u30ea\u30b9\u30c8","Liste"),q.i("Table","\u062c\u062f\u0648\u0644","\u8868","Tabelle")][r.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j,v))}v=y.b9
w.push(new B.a7(C.C,j,j,E.fFU(!1,new A.lCs(d),x,B.bZ([d.a.c.y],v),i,v),j))}if(h.giJ()>0){i=B.a([],u)
x=h.a
if(x!==F.fy)i.push(E.o0m(B.d(new D.e(d.a.c.b.b).tz(x),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),new A.lCt(d),!0))
for(x=h.d,x=x.gaM(x);x.B();){v=x.gG()
i.push(new E.a6P(new B.M(d.a.c.bR(v),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),!0,new A.lCv(d,v),j))}for(x=h.e,x=x.gaM(x);x.B();){v=x.gG()
i.push(new E.a6P(new B.M(d.a.c.bS(v),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),!0,new A.lCw(d,v),j))}for(x=h.f,x=x.gaM(x);x.B();){v=x.gG()
u=new D.e(d.a.c.b.b)
i.push(new E.a6P(new B.M([u.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),u.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),u.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][v.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),!0,new A.lCx(d,v),j))}w.push(Ag.hJ(i,I.at,C.x,8,8))}if(d.a.c.e)w.push(A.p0m(d))
i=B.aS(f?Aw.zB:V.Gj,j,j,j,j,j,j,j,j,j,j,j,j,j)
x=d.a
if(f){v=x.c
u=new D.e(v.b.b).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
p=u
u=v
v=p}else{v=x.c
u=new D.e(v.b.b).i("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
p=u
u=v
v=p}v=B.d(v,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
q=u.b
if(f){x.toString
o=new D.e(q.b).i("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck.")}else{x.toString
o=new D.e(q.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an.")}o=B.d(o,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
if(f){n=A.ogR(d)
x.toString
n=E.k1(B.d(new D.e(q.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j,!1,j,n)
q=n}else q=j
m=E.bJX(q,i,o,L.Ul,v)
x.toString
if(u.Q!==M.eb){i=B.aM(w,y.l)
i.push(d.jZ(new A.lCy(m)))
return E.nB9(A.axR(B.h(i,C.k,j,C.b,C.j,16,C.c),j,!1,1040,!0,t),u.ge0())}i=d.c
i.toString
l=B.X(i,j,y.w).w
i=l.a.a
if(i>=1024)k=32
else k=i>=600?24:16
i=d.a.c
return E.nB9(A.axR(new H.a4(new A.lCz(k,l,w,g,m,d,e),j),j,!0,1040,!1,t),i.ge0())},
p0m(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.ogh(d,W.fB(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.nBe(B.d(new D.e(m.b.b).oQ(W.fB(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,L.aEb),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=G.bh(I.L,B.a([m,E.a6O(B.d(new D.e(x.b.b).i("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.goP())],w),I.ax,C.x,I.L,8,8,p)
m=new D.e(d.a.c.b.b).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.aF,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mz(o)
q.D(0,r.d)
r=new W.lX(q,u).gag(0)===0?p:s.d
v.push(new E.DS(L.b67,r,new B.M(s.a,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,s.x,!1,p))}return B.h(B.a([x,E.nBg(v,!1,new A.lnX(d,n),m)],w),C.k,p,C.b,C.j,8,C.c)},
p0E(d,e){var x,w,v,u,t,s=null,r=e.a,q=y.N,p=B.bZ([r],q),o=d.a.c
if(o.e)x=W.fB(o.d,q).a.k(0,r)
else{q=o.ax
x=(q==null?s:q.c.a)===r}q=d.a.c
if(q.e){q=d.c
q.toString
q=E.cQ(q)
if(q==null)q=$.cN()
q=new A.Rs(E.fGP(x,new A.loQ(),L.ab5,C.n,s,q),s)}else q=new E.a_N(2,q.bS(e.e),36,s,s)
o=d.a.c
w=B.d(D.az(e.b,o.b.b),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
o=o.bR(e.d)
v=d.a.c.b.b
u=v===F.ab?"\u060c ":" \xb7 "
v=B.d(o+u+new D.e(v).fO(e.f),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
r=d.a.c.e?s:A.p0O(d,p,r)
t=E.w0(!0,!1,new B.a5(!0,q,s),3,4,new A.loR(d,e),x,s,!1,s,v,w,r,s,s)
r=d.a.c
if(r.e)t=new B.cT(B.J(s,s,x,t,!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s),s)
r=r.b.b
q=e.y?new D.e(r).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(r).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
return E.o0J(t,B.a([new Al.eo(q,s,new A.loS(d,p,e),!1,s),new Al.eo(new D.e(r).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),s,new A.loU(d,p),!0,s)],y.Q))},
ogh(d,e){var x,w,v,u=null,t=e.gfd(e)&&J.mI(d.a.c.as.a[6],new A.lnO(e)).cM(0,new A.lne()),s=d.a
if(t){x=s.c
w=new D.e(x.b.b).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=s.c
w=new D.e(x.b.b).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}s.toString
w=w.b.b
return B.a([new A1.cY(x,u,u,new A.lnf(d,e,t),u,u,u,u,!1,!1),new A1.cY(new D.e(w).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,new A.lng(d,e),u,u,u,u,!1,!1),new A1.cY(new D.e(w).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,new A.lnh(d,e),u,u,u,u,!0,!1)],y.r)},
p0O(d,e,f){var x,w="Task actions",v="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",u="Aufgabenaktionen",t=A.ogh(d,e),s=d.a.c.b.b,r=new D.e(s).i(w,v,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",u),q=s===F.ab?"\u060c ":" \xb7 "
s=new D.e(s).i(w,v,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",u)
x=B.aM(B.ft(t,0,B.jk(2,"count",y.S),B.aN(t).c),y.E)
x.push(B5.I5)
x.push(C.d.gb4(t))
return E.nB4(new A.lpM(r+q+f),x,s)},
bsR(d,e,f){var x=0,w=B.ah(y.H),v,u,t
var $async$bsR=B.ai(function(g,h){if(g===1)return B.ae(h,w)
for(;;)switch(x){case 0:u=d.a.c.ax
t=e.k(0,u==null?null:u.c.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.a9(d.bO(),$async$bsR)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.af(v,w)}})
return B.ag($async$bsR,w)},
oh8(d,e){return A.bsR(d,e,new A.lzP(d,e))},
en1(d,e){var x=0,w=B.ah(y.H),v,u,t
var $async$en1=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.mzA(null,new A.lzw(d),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$en1)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.a9(A.bsR(d,e,new A.lzd(d,e,u)),$async$en1)
case 5:case 4:return B.af(null,w)}})
return B.ag($async$en1,w)},
p2g(d){return new B.bf(new A.lDD(d),null,d.a.c.gfD(),null)},
p18(d,e){var x=d.a.c,w=new A.lwT(x.c,d)
if(!e)return w.$1(A.p1y(d))
return E.o0A(new A.lwj(w),new A.lwk(d),new D.e(x.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),520)},
ogG(d,e,f,g){return new H.a4(new A.ltJ(d,e,f,g),null)},
luk(d){var x=0,w=B.ah(y.H),v,u,t
var $async$luk=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=d.a.c.c.mS()
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.mzA(new A.lvO(d,u),new A.lvw(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$luk)
case 2:return B.af(null,w)}})
return B.ag($async$luk,w)},
p1y(d){return new A.ly5(d)},
p8y(d){return new H.a4(new A.msf(d),null)},
mzA(d,e,f,g,h,i){var x,w,v,u=null
if(B.X(g,C.a2,y.w).w.a.a<600){x=B.ay(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mA9(x,i))
if(v==null)v=C.ay
return E.nMY(new A.mAa(e),g,v,w,i)}return E.bvH(new A.mAb(d,h,e,f,i),g,i)},
p3u(d){var x,w,v,u,t,s=null,r="Zeiterfassung",q=d.a.c,p=q.w,o=new D.e(q.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),n=B.a([],y.o)
for(x=y.aZ,w=0;w<2;++w){v=AS.eY[w]
u=new D.e(d.a.c.b.b)
n.push(new E.qA(v,new B.M([u.i("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.i("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),s,x))}t=E.nBd(q.gWj(),o,n,p,y.aG)
q=B.d(new D.e(d.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
q=E.b8z(B.a([d.giP()],y.p),s,q)
return A.axR(d.jZ(new A.lS6(t,d,p)),s,!1,1136,!0,q)},
ohL(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qR(u.at)
u=d.a.c.b.b
x=new D.e(u).i("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Up(E.z4(!1,B.aS(Bd.rs,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lM5(d),x,v),x)
w=G.R(B.J(v,v,v,new B.a5(!0,new H.a4(new A.lM6(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).i("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return G.C(B.a([x,w,E.Up(E.z4(!1,B.aS(Be.rr,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lLE(d),u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
p2S(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.at,a2=a0.mM(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gS()
x=(a0==null?C.y:a0).Z(1)>=1.6
if(a2.length===0)return E.bJX(d,AE.vq,d,L.Ul,B.d(new D.e(a3.a.c.b.b).i("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.q2(a1,a4)
w=y.p
v=B.a([],w)
for(u=a3.a.c.nH(a1),t=u.length,s=0;s<u.length;u.length===t||(0,B.F)(u),++s){r=u[s]
q=new D.e(a3.a.c.b.b).nG(r)
p=a3.a.c
p=new D.e(p.b.b).aP(p.hx(a1)[B.b9(r)-1])
o=B.a([],w)
for(n=C.d.gaM(a2),m=new B.mm(n,new A.lKY(r));m.B();){l=n.gG().a
k=l[4]
j=a3.a.c.b.b
i=D.az(l[3],j)
j=new D.e(j).fQ(l[5])
h=new D.e(a3.a.c.b.b).fQ(l[1])
g=a3.a.c
f=g.b.b===F.ab?"\u060c ":" \xb7 "
g=g.bR(l[4])
e=x?"\n"+new D.e(a3.a.c.b.b).aP(l[1]-l[5]):""
l=x?d:new B.M(new D.e(a3.a.c.b.b).aP(l[1]-l[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.PF(new B.M(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),4,new B.M(j+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new A.Rs(new A.bpb(k,d),d),d,l,d,d,!1,d,!1,!0,4,d,d,d))}v.push(new E.a6Q(r,new B.M(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.M(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,d))}return E.o0f(v,a0,Br.dI,!0,new A.lKZ(a3,a1),y.k)},
p3E(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Hours logged",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",k="\u8a18\u9332\u3057\u305f\u6642\u9593",j="Erfasste Stunden",i=y.k,h=J.l6(7,i)
for(x=0;x<7;++x)h[x]=B.V(B.ar(e),B.au(e),B.aG(e)+x,0,0,0,0)
w=d.a.c.hx(e)
v=y.s
u=B.a([],v)
for(i=H.a0(h,0,i),t=J.Q(i.a),i=i.b,s=new H.a1(t,i);s.B();){r=s.c
r=r>=0?new B.v(i+r,t.gG()):B.N(B.a_())
q=d.a.c.b.b
u.push(new D.e(q).gcv()[B.b9(r.b)-1]+" "+new D.e(q).aP(w[r.a]))}i=d.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
i=(i==null?C.y:i).Z(12)
t=d.a.c.b.b
s=new D.e(t).i(m,l,k,j)
t=C.d.aD(u,new D.e(t).i(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=h[p]
u=d.a.c.b.b
v.push(u===F.ab?F.ch[B.b9(o)-1]:new D.e(u).gcv()[B.b9(o)-1])}u=new D.e(d.a.c.b.b).i(m,l,k,j)
r=B.a([],y.j)
for(p=0;p<7;++p)r.push(w[p]/60)
u=B.a([new E.M6(u,r)],y.i)
r=new D.e(d.a.c.b.b).i(m,l,k,j)
return B.J(n,n,n,new B.a5(!0,E.o0i(180*C.i.F(i/12,1,1.6),v,r,u,new A.lSd(d)),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,t)},
lMg(d){var x=0,w=B.ah(y.H),v,u,t
var $async$lMg=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=new B.aq(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.mzA(new A.lMB(u,d),new A.lMC(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lMg)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.eBW(t,B.d(new D.e(d.a.c.b.b).i("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.af(null,w)}})
return B.ag($async$lMg,w)},
lN1(d){return new A.lNd(d)},
p31(d){return new A.lNn(d)},
lQX(d){var x=0,w=B.ah(y.H),v
var $async$lQX=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.a9(E.bvH(new A.lRt(d),v,y.y),$async$lQX)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fh(F.bl)}return B.af(null,w)}})
return B.ag($async$lQX,w)},
lK4(d,e,f,g,h,i,j){var x=null
return E.w0(!0,!1,x,1,x,new A.lKQ(i,d,e,h,f,g,j),!1,x,x,x,x,B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,B.d(f.$1(i),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
p3g(d){var x,w,v,u,t,s,r,q,p=null,o="Fieldwork Studio",n="Weekly target",m="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",l="Wochenziel",k=d.a.c,j=k.b,i=B.d(new D.e(j.b).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
k=k.bS("maya")
x=B.d(d.a.c.bS("maya"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=d.a.c.b.b
x=E.w0(!0,!1,new B.a5(!0,new E.a_N(2,k,36,p,p),p),1,p,p,!1,p,p,p,B.d(new D.e(w).i(o,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",o),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x,p,p,p)
w=B.d(new D.e(w).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
k=y.p
v=E.Uk(B.a([x,E.w0(!0,!0,Bg.Gs,1,p,A.p31(d),!1,p,!1,p,p,w,p,p,p)],k),i)
i=d.a.c.b.b
w=B.d(new D.e(i).i("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
i=A.lK4(d,new D.e(i).i("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gDE(),new A.lPY(j),M.iT,j.a,y.h)
x=new D.e(d.a.c.b.b).i("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
u=j.d
if(u==null)u=0
t=E.Uk(B.a([i,A.lK4(d,x,new A.lPZ(d),new A.lQ_(j),Bs.xM,u,y.bk),A.lK4(d,new D.e(d.a.c.b.b).i("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lQ1(),new A.lQ2(j),F.ic,j.b,y.aV),A.lK4(d,new D.e(d.a.c.b.b).i("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.lQ3(d),new A.lQ4(j),Bt.Hd,j.c,y.y)],k),w)
w=d.a.c.b.b
u=B.d(new D.e(w).i("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=B.d(new D.e(w).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
i=B.a([B.d(O.eC()?"Cmd":"Ctrl",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),B.d("K",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)],k)
i=E.w0(!0,!1,p,1,p,p,!1,p,p,p,p,w,new E.b8Q(p,i,O.eC()?"Command K":"Control K",p),p,p)
x=B.d(new D.e(d.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=B.a([B.d(O.eC()?"Cmd":"Ctrl",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),B.d("S",p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)],k)
s=E.Uk(B.a([i,E.w0(!0,!1,p,1,p,p,!1,p,p,p,p,x,new E.b8Q(p,w,O.eC()?"Command S":"Control S",p),p,p)],k),u)
i=d.a.c.b.b
x=E.a6T(B.d(new D.e(i).i(n,m,"\u9031\u306e\u76ee\u6a19\u6642\u9593",l),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p)
w=j.e
u=new D.e(i).gnu()
r=B.h(B.a([x,E.o0E(p,5,60,5,new A.lQ5(j),new D.e(i).i(n,m,"\u9031\u306e\u76ee\u6a19\u6642\u9593",l),w/60,u)],k),C.k,p,C.b,C.j,0,C.c)
u=d.a.c.b.b
w=B.d(new D.e(u).i("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
q=E.Uk(B.a([E.w0(!0,!1,AG.xw,1,8,p,!1,p,p,p,p,B.d(new D.e(u).i("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p,p)],k),w)
w=B.d(new D.e(d.a.c.b.b).i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
return A.axR(new H.a4(new A.lQ6(v,r,q,t,s,d),p),p,!1,1136,!0,E.b8z(B.a([d.giP()],k),p,w))},
p6_(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.y:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===F.ab?"\u060c ":" \xb7 "
return x},
p67(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b8z(B.a([E.Up(E.z4(!1,B.aS(B2.oI,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.giy(),w,x),w),new H.cm(d.giP(),d.z)],y.p),x,v)
return A.axR(d.jZ(new A.m89(d)),x,!1,1136,!0,v)},
p4L(d,e,f,g){var x=null,w=new A.lZi(),v=y.p,u=B.a([w.$2(E.a6T(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),E.a6T(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x))],v),t=d.x
if(g)u.push(new Y.fY(B.a([B.fJ(e.a4D(),t,x,x),f.a4D()],v),0,24,x))
else u.push(w.$3$level(B.fJ(e.a4D(),t,x,x),f.a4D(),!1))
return B.h(u,C.k,x,C.b,C.j,0,C.c)},
p5v(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.as.a[7],j=l.jx("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gjg()
v=B.aN(w).l("aX<1>")
u=B.aM(new B.aX(w,new A.m0r(k),v),v.l("ba.E"))
w=d.c
w.toString
w=E.cQ(w)
t=(w==null?$.cN():w).a
w=d.c
w.toString
w=E.cQ(w)
s=(w==null?$.cN():w).b
r=B.hX(d.a.c.as.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?m:w.gS()
q=(w==null?C.y:w).Z(1)
w=new A.m_V(d,k,s,x,t)
v=C.i.F(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).i("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.cx:t.ch
n=y.p
o=G.C(B.a([new A.c9P(x,8*v,AW.nO),new G.at(1,C.R,B.d(p.toUpperCase(),AX.mv,m,m,m,m,m,m,m,m,s.w.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=j==null?m:j.a
p=d.c
p.toString
p=R.bW(p)!==P.ac?C.ae:AP.iM
v=B.a([o,R.fu(new A.m0s(x,d,j,s),m,C.dt,p,new H.aB(v,y.cb),m,new B.ki(t.ch,t.ay),y.d1)],n)
if(x)v.push(B.d(d.a.c.bR(j.d)+A.p6_(d)+new D.e(d.a.c.b.b).oR(k.a),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))
else{if(r!=null){p=r.a
p=p[1]===F.lw&&p[3]==="maya"}else p=!1
if(p){p=d.a.c
v.push(B.d(new D.e(p.b.b).ln(r,p.bS(r.a[3])),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))}else if(u.length===0)v.push(B.d(new D.e(d.a.c.b.b).i("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.f,m,m,m,m,m))}if(x){p=d.a.c.hZ(F.ec)
v.push(N.i_(new A.m0t(d,s),d.a.c.a.f.$0(),p,y.k))}v=B.h(v,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.f.$0())
else{l=p.c.hZ(C.eW)
l=N.i_(new A.m0u(w),d.a.c.a.f.$0(),l,y.k)}return new H.a4(new A.m0v(d,u,new A.m15(x,d,q,u),x,E.pt(m,m,B.h(B.a([v,l],n),C.k,m,C.cF,C.j,8,C.c),!0,AU.lv,m,I.b1,!0,m,m)),M.ja)},
p5R(d){var x=$.ds(),w=B.V(B.ar(x),B.au(x),B.aG(x)+(1-B.b9(x)),0,0,0,0)
return new H.a4(new A.m3F(d,d.a.c.jl(w),d.a.c.hx(w)),null)},
p58(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.as.a[7]
l=l==null?n:l.b
x=e.a
w=l===x
v=m.bR(e.d)
m=d.a.c.b.b
u=D.az(e.b,m)
l=y.O
t=e.y
s=B.d(u,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=B.d(v,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
q=u+", "+v
m=w?q+", "+new D.e(m).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):q
if(t){q=d.c
q.toString
q=E.cQ(q)
q=U.dV(n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,A7.aJ,n,new B.aE(B.di(n,n,(q==null?$.cN():q).a.ch,n,C.ky,n,n,n,n,n,n,n,n,n,n,n,n,!0,n,n,n,n,n,n,n,n),y.aX))}else q=n
p=d.c
p.toString
p=E.cQ(p)
if(p==null)p=$.cN()
p=E.fGP(t,new A.lZD(),L.ab5,C.n,n,p)
o=w?K.ftH:n
return new B.cT(B.J(n,n,t,E.w0(!0,!1,new B.a5(!0,new A.Rs(p,new H.aB("today-plan-lead-"+x,l)),n),1,n,new A.lZE(d,e),!1,m,!1,q,r,s,o,n,n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),new H.aB("plan-"+x,l))},
nmA(d){var x=0,w=B.ah(y.l),v
var $async$nmA=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9(E.ouu(),$async$nmA)
case 3:v=new A.bUG(d,null)
x=1
break
case 1:return B.af(v,w)}})
return B.ag($async$nmA,w)},
nJQ(d){return AI.Ab(new A.mAZ(d),C.ae,null,C.ae,y.H)},
c3q:function c3q(d,e,f){this.c=d
this.d=e
this.a=f},
c3J:function c3J(){var _=this
_.e=_.d=$
_.c=_.a=null},
iMB:function iMB(d){this.a=d},
iMC:function iMC(d){this.a=d},
iOF:function iOF(d){this.a=d},
iOG:function iOG(d){this.a=d},
iNl:function iNl(d,e){this.a=d
this.b=e},
iNm:function iNm(d,e,f){this.a=d
this.b=e
this.c=f},
iLW:function iLW(d,e){this.a=d
this.b=e},
iLX:function iLX(d,e,f){this.a=d
this.b=e
this.c=f},
iLL:function iLL(d,e){this.a=d
this.b=e},
iOc:function iOc(d,e,f){this.a=d
this.b=e
this.c=f},
iO6:function iO6(d,e){this.a=d
this.b=e},
iUp:function iUp(d,e){this.a=d
this.b=e},
iTL:function iTL(d,e,f){this.a=d
this.b=e
this.c=f},
iQ0:function iQ0(d){this.a=d},
iPP:function iPP(d,e){this.a=d
this.b=e},
iPQ:function iPQ(d,e){this.a=d
this.b=e},
iPR:function iPR(d,e){this.a=d
this.b=e},
iQ_:function iQ_(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iPl:function iPl(d,e){this.a=d
this.b=e},
iPm:function iPm(d,e){this.a=d
this.b=e},
iPS:function iPS(d,e){this.a=d
this.b=e},
iPT:function iPT(d,e){this.a=d
this.b=e},
iPU:function iPU(d,e){this.a=d
this.b=e},
iPV:function iPV(d,e){this.a=d
this.b=e},
iPW:function iPW(d,e){this.a=d
this.b=e},
iPY:function iPY(d,e){this.a=d
this.b=e},
iPZ:function iPZ(d){this.a=d},
c0F:function c0F(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
ip1:function ip1(d,e){this.a=d
this.b=e},
ip4:function ip4(d,e){this.a=d
this.b=e},
ioY:function ioY(d,e){this.a=d
this.b=e},
ioX:function ioX(d,e){this.a=d
this.b=e},
ioW:function ioW(d,e){this.a=d
this.b=e},
ioR:function ioR(d,e){this.a=d
this.b=e},
ioM:function ioM(d,e){this.a=d
this.b=e},
ioS:function ioS(d,e,f){this.a=d
this.b=e
this.c=f},
ioK:function ioK(d){this.a=d},
ioL:function ioL(d,e){this.a=d
this.b=e},
aZF:function aZF(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
es8:function es8(){this.d=$
this.c=this.a=null},
mfi:function mfi(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
mfF:function mfF(d,e,f){this.a=d
this.b=e
this.c=f},
mg_:function mg_(d){this.a=d},
meC:function meC(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
me1:function me1(d,e){this.a=d
this.b=e},
me2:function me2(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
me3:function me3(d,e){this.a=d
this.b=e},
ks2:function ks2(d){this.a=d},
lFT:function lFT(d){this.a=d},
lFS:function lFS(d){this.a=d},
lFJ:function lFJ(d){this.a=d},
lFu:function lFu(d){this.a=d},
lFf:function lFf(d){this.a=d},
lEl:function lEl(d){this.a=d},
lEk:function lEk(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lEi:function lEi(){},
lEg:function lEg(d,e){this.a=d
this.b=e},
lDO:function lDO(d,e){this.a=d
this.b=e},
lEj:function lEj(d){this.a=d},
lyr:function lyr(d){this.a=d},
lA5:function lA5(){},
lxX:function lxX(d){this.a=d},
lCq:function lCq(d){this.a=d},
lB5:function lB5(d){this.a=d},
lCr:function lCr(d,e){this.a=d
this.b=e},
lB4:function lB4(d){this.a=d},
lCs:function lCs(d){this.a=d},
lCt:function lCt(d){this.a=d},
lB3:function lB3(){},
lCv:function lCv(d,e){this.a=d
this.b=e},
lB2:function lB2(d){this.a=d},
lCw:function lCw(d,e){this.a=d
this.b=e},
lB1:function lB1(d){this.a=d},
lCx:function lCx(d,e){this.a=d
this.b=e},
lB0:function lB0(d){this.a=d},
lCy:function lCy(d){this.a=d},
lCz:function lCz(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lB_:function lB_(d,e){this.a=d
this.b=e},
lnX:function lnX(d,e){this.a=d
this.b=e},
lnT:function lnT(d){this.a=d},
loQ:function loQ(){},
loR:function loR(d,e){this.a=d
this.b=e},
loS:function loS(d,e,f){this.a=d
this.b=e
this.c=f},
loA:function loA(d,e,f){this.a=d
this.b=e
this.c=f},
loU:function loU(d,e){this.a=d
this.b=e},
lnO:function lnO(d){this.a=d},
lne:function lne(){},
lnf:function lnf(d,e,f){this.a=d
this.b=e
this.c=f},
ln5:function ln5(d,e,f){this.a=d
this.b=e
this.c=f},
lng:function lng(d,e){this.a=d
this.b=e},
lnh:function lnh(d,e){this.a=d
this.b=e},
lpM:function lpM(d){this.a=d},
lzP:function lzP(d,e){this.a=d
this.b=e},
lzD:function lzD(d,e){this.a=d
this.b=e},
lzw:function lzw(d){this.a=d},
lz4:function lz4(d,e){this.a=d
this.b=e},
lzd:function lzd(d,e,f){this.a=d
this.b=e
this.c=f},
lDD:function lDD(d){this.a=d},
lDi:function lDi(d){this.a=d},
lwT:function lwT(d,e){this.a=d
this.b=e},
lwj:function lwj(d){this.a=d},
lwk:function lwk(d){this.a=d},
lwa:function lwa(d){this.a=d},
ltJ:function ltJ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lsr:function lsr(d){this.a=d},
lqO:function lqO(d){this.a=d},
lss:function lss(d){this.a=d},
lqN:function lqN(d){this.a=d},
lst:function lst(d){this.a=d},
lqM:function lqM(d){this.a=d},
lsu:function lsu(d){this.a=d},
lqL:function lqL(d){this.a=d},
lsv:function lsv(d){this.a=d},
lqK:function lqK(d){this.a=d},
lsw:function lsw(d){this.a=d},
lqJ:function lqJ(d){this.a=d},
lsy:function lsy(d){this.a=d},
lqI:function lqI(d){this.a=d},
ly5:function ly5(d){this.a=d},
lvw:function lvw(d,e){this.a=d
this.b=e},
lv3:function lv3(d,e){this.a=d
this.b=e},
luW:function luW(d,e){this.a=d
this.b=e},
luv:function luv(d,e){this.a=d
this.b=e},
lvO:function lvO(d,e){this.a=d
this.b=e},
lv4:function lv4(d,e){this.a=d
this.b=e},
lv5:function lv5(d,e,f){this.a=d
this.b=e
this.c=f},
luE:function luE(d){this.a=d},
msf:function msf(d){this.a=d},
bu3:function bu3(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
mAa:function mAa(d){this.a=d},
mA9:function mA9(d,e){this.a=d
this.b=e},
mAb:function mAb(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mzG:function mzG(d,e){this.a=d
this.b=e},
mzH:function mzH(d){this.a=d},
lS6:function lS6(d,e,f){this.a=d
this.b=e
this.c=f},
lRO:function lRO(d,e,f){this.a=d
this.b=e
this.c=f},
lM5:function lM5(d){this.a=d},
lM6:function lM6(d,e){this.a=d
this.b=e},
lLE:function lLE(d){this.a=d},
lKZ:function lKZ(d,e){this.a=d
this.b=e},
lKY:function lKY(d){this.a=d},
lSd:function lSd(d){this.a=d},
lNd:function lNd(d){this.a=d},
lMC:function lMC(d,e){this.a=d
this.b=e},
lMB:function lMB(d,e){this.a=d
this.b=e},
lMs:function lMs(d,e){this.a=d
this.b=e},
lNn:function lNn(d){this.a=d},
lRt:function lRt(d){this.a=d},
lRn:function lRn(d){this.a=d},
lR5:function lR5(d){this.a=d},
lKQ:function lKQ(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lKJ:function lKJ(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lKw:function lKw(d,e){this.a=d
this.b=e},
lKI:function lKI(d,e,f){this.a=d
this.b=e
this.c=f},
lKi:function lKi(d,e){this.a=d
this.b=e},
lPY:function lPY(d){this.a=d},
lNV:function lNV(d,e){this.a=d
this.b=e},
lPZ:function lPZ(d){this.a=d},
lQ_:function lQ_(d){this.a=d},
lNU:function lNU(d,e){this.a=d
this.b=e},
lQ1:function lQ1(){},
lQ2:function lQ2(d){this.a=d},
lNS:function lNS(d,e){this.a=d
this.b=e},
lQ3:function lQ3(d){this.a=d},
lQ4:function lQ4(d){this.a=d},
lNR:function lNR(d,e){this.a=d
this.b=e},
lQ5:function lQ5(d){this.a=d},
lNQ:function lNQ(d,e){this.a=d
this.b=e},
lQ6:function lQ6(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aY3:function aY3(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
ccR:function ccR(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jRr:function jRr(d){this.a=d},
jRi:function jRi(d,e){this.a=d
this.b=e},
aWL:function aWL(d,e){this.c=d
this.a=e},
c3Y:function c3Y(){this.d=$
this.c=this.a=null},
iXm:function iXm(d){this.a=d},
iWS:function iWS(d){this.a=d},
iWn:function iWn(d,e){this.a=d
this.b=e},
iWT:function iWT(d){this.a=d},
iWm:function iWm(d,e){this.a=d
this.b=e},
iWU:function iWU(d){this.a=d},
iWl:function iWl(d,e){this.a=d
this.b=e},
m89:function m89(d){this.a=d},
m75:function m75(d){this.a=d},
m5Y:function m5Y(d){this.a=d},
m5W:function m5W(d){this.a=d},
m5Z:function m5Z(){},
m6_:function m6_(d){this.a=d},
m60:function m60(d){this.a=d},
m61:function m61(d,e){this.a=d
this.b=e},
m62:function m62(d,e){this.a=d
this.b=e},
m7y:function m7y(){},
lZi:function lZi(){},
m0r:function m0r(d){this.a=d},
m15:function m15(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m1H:function m1H(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m1t:function m1t(d){this.a=d},
m1u:function m1u(d){this.a=d},
m_V:function m_V(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m0s:function m0s(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m0t:function m0t(d,e){this.a=d
this.b=e},
m0u:function m0u(d){this.a=d},
m0v:function m0v(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m3F:function m3F(d,e,f){this.a=d
this.b=e
this.c=f},
m3u:function m3u(d){this.a=d},
m3v:function m3v(d){this.a=d},
lZE:function lZE(d,e){this.a=d
this.b=e},
lZD:function lZD(){},
Rs:function Rs(d,e){this.c=d
this.a=e},
bpb:function bpb(d,e){this.c=d
this.a=e},
jYf:function jYf(d){this.a=d},
c9P:function c9P(d,e,f){this.c=d
this.d=e
this.a=f},
cnH:function cnH(d,e,f){this.b=d
this.c=e
this.a=f},
Xr:function Xr(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
dJ8:function dJ8(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
jrX:function jrX(){},
dux:function dux(d,e,f){this.c=d
this.d=e
this.a=f},
iEt:function iEt(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
buB:function buB(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
mob:function mob(){},
mnU:function mnU(d){this.a=d},
mn0:function mn0(d){this.a=d},
mn1:function mn1(d){this.a=d},
mn2:function mn2(d){this.a=d},
moB:function moB(d,e){this.a=d
this.b=e},
mmv:function mmv(d){this.a=d},
mlw:function mlw(d){this.a=d},
mly:function mly(d){this.a=d},
mlx:function mlx(d){this.a=d},
ehl:function ehl(d){this.a=d},
bUG:function bUG(d,e){this.c=d
this.a=e},
ehg:function ehg(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
l_K:function l_K(d){this.a=d},
l_L:function l_L(d){this.a=d},
l_M:function l_M(d){this.a=d},
l_I:function l_I(d){this.a=d},
l_J:function l_J(d){this.a=d},
l_H:function l_H(d,e){this.a=d
this.b=e},
l_G:function l_G(d){this.a=d},
l_F:function l_F(d){this.a=d},
mAZ:function mAZ(d){this.a=d},
cq1:function cq1(d,e){this.c=d
this.a=e},
dJ9:function dJ9(){},
jrY:function jrY(d){this.a=d},
ehh:function ehh(d){this.a=d},
axR(d,e,f,g,h,i){return new E.Uo(d,i,e,h,f,g,null)},
nBc(d,e,f,g,h,i){return new E.a_T(g,h,i,d,e,null,f,null)}},K,E,L,AH,AI,D,AJ,AK,N,M,AL,A0,O,AM,Ab,AN,S,F,AO,AP,AQ,Ac,AR,Q,AS,Ad,AT,Ae,Y,AU,AV,AW,AX,Af,AY,R,AZ,B_,Z,T,B0,B1,B2,B3,B4,Ag,Ah,A1,B5,P,B6,B7,B8,Ai,Aj,Ak,B9,Ba,A2,Bb,Bc,Bd,Be,Bf,Bg,Bh,Bi,Bj,G,I,Bk,Bl,Bm,Al,Bn,Bo,Bp,A3,Am,A4,An,Bq,Br,Bs,Bt,Bu
J=c[1]
B=c[0]
C=c[2]
A5=c[972]
A6=c[973]
Ao=c[974]
Ap=c[915]
H=c[354]
U=c[301]
A7=c[371]
Aq=c[983]
Ar=c[982]
As=c[991]
V=c[988]
At=c[1026]
Au=c[987]
Av=c[389]
Aw=c[993]
Ax=c[979]
Ay=c[364]
Az=c[986]
AA=c[1048]
AB=c[992]
AC=c[902]
A8=c[565]
W=c[353]
A9=c[725]
AD=c[985]
AE=c[996]
AF=c[941]
X=c[400]
Aa=c[1049]
AG=c[681]
A_=c[556]
A=a.updateHolder(c[43],A)
K=c[1047]
E=c[70]
L=c[739]
AH=c[496]
AI=c[341]
D=c[237]
AJ=c[186]
AK=c[697]
N=c[233]
M=c[899]
AL=c[345]
A0=c[275]
O=c[192]
AM=c[372]
Ab=c[433]
AN=c[218]
S=c[315]
F=c[896]
AO=c[555]
AP=c[601]
AQ=c[337]
Ac=c[437]
AR=c[346]
Q=c[217]
AS=c[906]
Ad=c[284]
AT=c[904]
Ae=c[180]
Y=c[209]
AU=c[937]
AV=c[642]
AW=c[934]
AX=c[935]
Af=c[936]
AY=c[621]
R=c[330]
AZ=c[911]
B_=c[174]
Z=c[314]
T=c[365]
B0=c[250]
B1=c[440]
B2=c[933]
B3=c[909]
B4=c[961]
Ag=c[305]
Ah=c[254]
A1=c[256]
B5=c[926]
P=c[357]
B6=c[925]
B7=c[342]
B8=c[224]
Ai=c[900]
Aj=c[901]
Ak=c[313]
B9=c[643]
Ba=c[219]
A2=c[223]
Bb=c[269]
Bc=c[230]
Bd=c[929]
Be=c[930]
Bf=c[560]
Bg=c[932]
Bh=c[202]
Bi=c[920]
Bj=c[921]
G=c[351]
I=c[369]
Bk=c[164]
Bl=c[938]
Bm=c[948]
Al=c[266]
Bn=c[732]
Bo=c[132]
Bp=c[877]
A3=c[958]
Am=c[960]
A4=c[959]
An=c[215]
Bq=c[165]
Br=c[586]
Bs=c[963]
Bt=c[964]
Bu=c[176]
A.cQ8.prototype={
h(d){var x,w,v=null,u=E.cQ(d)
if(u==null)u=$.cN()
x=B.S(d,C.jB)
x=x==null?v:x.as
w=E.KU(B.a([null,u.as],y.L))
return R.bF(v,!1,new A.fEK(this,u,x!==!0),v,v,!0,v,!0,v,v,!1,v,!0,C.r,!1,w,v,v,this.f,v,P.ad,!1,v,this.r,v,v,v,v)}}
A.cQC.prototype={
h(d){var x=this,w=null,v=x.w,u=x.r,t=E.cQ(d)
t=(t==null?$.cN():t).bm
return new B.cT(B.J(w,w,w,new A.b8M(u,E.w0(!0,!1,w,1,w,new A.fGp(x,v),!1,w,!1,t,w,x.d,new B.fU(!0,new B.a5(!0,E.o0K(v,w,u),w),w),w,w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,C.o,w),w)}}
A.cPW.prototype={
h(d){var x,w=this,v=E.cQ(d)
if(v==null)v=$.cN()
x=E.cQ(d)
x=B.a([null,(x==null?$.cN():x).y1],y.L)
return E.nB5(E.uy(new U.w(x,C.n),E.onp(!0,w.d,w.r,w.f,w.x,w.e)),v.y1)}}
A.b8M.prototype={
aX(d){return d.f!==this.f}}
A.cQ0.prototype={
h(d){var x,w,v,u,t,s,r=null,q=E.cQ(d)
if(q==null)q=$.cN()
x=q.b.f
w=this.d
v=w.length===0?r:B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
if(v==null)return C.ai
u=x.r
if(u==null)u=14
t=x.as
if(t==null)t=1
s=q.a.cy
return new B.n(AO.dR,B.J(r,r,r,G.C(B.a([new B.u(r,u*t,B.O(B.aa(E.mY(d,AH.dx,s,16),r,!1,r,new A.dzA(s,r),C.r,!1),r,r),r),Ab.aD,G.R(E.mb(v,r,r,x.u(s),r),1)],y.p),C.v,r,C.b,C.j,0,r,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),r)}}
A.dzA.prototype={
J(d,e){var x,w,v=e.dg(C.K),u=e.gaH()
$.E()
x=B.G()
w=this.b
x.r=w.C(w.a*0.45).gt()
x.z=AK.me
return d.bY(v,u/2+1,x)},
X(d){return!d.b.j(0,this.b)}}
A.c3q.prototype={
p(){return new A.c3J()}}
A.c3J.prototype={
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
cnv(){var x,w=this,v=null,u=w.a
if(u.c.a.c.oM(u.d).length===0)return E.bJX(v,Ax.xx,v,L.Ul,B.d(new D.e(w.a.c.a.c.b.b).i("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.cQ(u)
if(x==null)x=$.cN()
u=w.a
return new N.rd(u.c.a.c,u.d,new A.iMB(x),new A.iMC(w),M.lO,v)},
cnA(){return new B8.rk(new A.iOF(this),new A.iOG(this),null)},
ci(){var x=0,w=B.ah(y.H),v=this
var $async$ci=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.a.c.bO(),$async$ci)
case 2:if(e&&v.c!=null)v.a.c.a.c.cY(null)
return B.af(null,w)}})
return B.ag($async$ci,w)},
di(d){return this.cRX(d)},
kC(){return this.di(null)},
cRX(d){var x=0,w=B.ah(y.H),v,u=this,t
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
cnw(d,e){var x,w,v=this,u=null,t=B.a([],y.p),s=d.r,r=v.a,q=d.c
if(s==null){s=D.az(q,r.c.a.c.b.b)
r=D.m3(q.a[0])===F.dX?Ai.eO:Aj.f8
x=v.c
x.toString
x=E.cQ(x)
t.push(E.nB3(1.3333333333333333,u,B.aS(r,u,u,(x==null?$.cN():x).a.ch,u,u,u,u,u,u,u,20,u,u),s))}else t.push(E.nB3(1.3333333333333333,s,u,D.az(q,r.c.a.c.b.b)))
s=d.w
r=s<1
if(r)t.push(E.nBb(u,u,24,s))
x=v.a.c.a.c.b.b
q=B.d(D.az(q,x),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
if(r)s=new D.e(x).pC(s)
else{s=new D.e(x).jS(d.d)
x=v.a.c.a.c
w=x.b.b===F.ab?"\u060c ":" \xb7 "
x=s+w+x.bS(d.e)
s=x}s=B.d(s,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=r?E.z4(!1,AC.nb,u,new A.iNl(v,d),new D.e(v.a.c.a.c.b.b).i("Cancel upload","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0641\u0639","\u30a2\u30c3\u30d7\u30ed\u30fc\u30c9\u3092\u4e2d\u6b62","Hochladen abbrechen"),u):u
r=r?u:new A.iNm(v,e,d)
return E.w0(!0,!1,new B.a5(!0,new B.u(48,u,new B.ac(C.H,u,C.a_,C.m,t,u),u),u),1,u,r,!1,u,u,u,s,q,x,u,u)},
cnu(d,e){var x,w,v,u,t,s=this,r=s.a.c.a.c.p_(d.a),q=B.a([],y.J)
for(x=r.length,w=0;w<r.length;r.length===x||(0,B.F)(r),++w){v=r[w]
if(!(v.w<1))q.push(v)}x=y.p
u=B.a([new N.qw(new A.iLW(s,d),new A.iLX(s,e,d),null)],x)
if(r.length!==0){x=B.a([],x)
for(t=r.length,w=0;w<r.length;r.length===t||(0,B.F)(r),++w)x.push(s.cnw(r[w],q))
u.push(E.Uk(x,null))}return B.h(u,C.k,null,C.b,C.j,16,C.c)},
cnz(d,e){var x=this.c
x.toString
return E.bvH(new A.iOc(this,d,e),x,y.H)},
cny(d){var x,w,v=this,u=null,t=v.a.c.a.c.jW(d.a)
if(t==null||v.c==null)return
x=v.a.c.gej()
w=v.c
w.toString
x=$.aF.CW$.x.v(0,x.c)
if(x==null)x=w
w=v.a.c.a.c.b.b
E.eBW(x,B.d(new D.e(w).pl(D.az(d.c,w)),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(new D.e(v.a.c.a.c.b.b).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.iO6(v,t))},
h(d){return new B.bf(new A.iUp(this,d),null,this.a.c.a.c,null)}}
A.c0F.prototype={
h(d){var x=this,w=null
return E.w0(!0,!1,w,1,w,new A.ip1(x,d),!1,w,w,w,w,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w,B.d(x.c.fQ(x.e),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))}}
A.aZF.prototype={
p(){return new A.es8()},
k0(d){return this.f.$1(d)}}
A.es8.prototype={
gdZ(){var x=this.d
return x===$?this.d=Ak.mP(this.a.e):x},
m(){var x=this.gdZ(),w=x.c
w.k1$=$.a6()
w.id$=0
x.cL()
this.R()},
b8k(d){var x,w,v,u,t,s=null,r=this.c
r.toString
x=E.cQ(r)
if(x==null)x=$.cN()
r=this.a.c.b.b
w=d.c
v=D.az(w,r)
w=D.m3(w.a[0])===F.dX?Ai.eO:Aj.f8
w=B.aS(w,s,s,x.a.ch,s,s,s,s,s,s,s,40,s,s)
u=N.v8(d)
t=r===F.ab?"\u060c ":" \xb7 "
return B.J(s,s,s,new Ba.rO(d,B.O(B.h(B.a([w,B.d(u+t+new D.e(r).i("No preview","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0639\u0627\u064a\u0646\u0629","\u30d7\u30ec\u30d3\u30e5\u30fc\u306a\u3057","Keine Vorschau"),s,s,s,s,s,s,s,s,s,x.b.f,s,s,s,s,s)],y.p),C.h,s,C.b,C.f,8,C.c),s,s),Ac.i4,s),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,d.r!=null,s,s,s,s,s,v,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)},
h(d){var x,w,v,u=this,t=u.a,s=t.c,r=s.b.b,q=t.d
t=y.w
x=B.X(d,C.a2,t).w.a.a<600
w=x?A2.n8(d,360,96,720):Math.max(A2.n8(d,360,96,720),Math.min(480,B.X(d,C.a2,t).w.a.a-96))
v=E.cQ(d)
if(v==null)v=$.cN()
t=u.gdZ()
return new Q.tU(t,u.a.d.length,new B.bf(new A.mfi(u,q,x,new D.e(r),w,v,s,d),null,t,null),null)}}
A.bu3.prototype={
h(d){var x,w,v=null,u=this.c,t=u?0:-48
t=B.dN(this.d?0:-48,K.dJq,v,v,0,0,t,v)
x=y.p
w=B.a([],x)
if(!u)w.push(L.ab2)
w.push(this.e)
return B.eg(new B.ac(C.M,v,C.a_,C.D,B.a([t,B.h(w,C.k,v,C.b,C.f,0,C.c)],x),v),C.m,v)}}
A.aY3.prototype={
p(){return new A.ccR(this.$ti.l("ccR<1>"))}}
A.ccR.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.o0C(t,w.e,new A.jRr(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aWL.prototype={
p(){return new A.c3Y()}}
A.c3Y.prototype={
gc9(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.at
w=$.ds()
v=N.uH(x.j(0,B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0))?w:u.a.c.at)
u.d!==$&&B.aL()
u.d=v
t=v}return t},
m(){var x=this.gc9()
x.k1$=$.a6()
x.id$=0
this.R()},
h(d){return new B.bf(new A.iXm(this),null,this.gc9(),null)}}
A.Rs.prototype={
h(d){return B.b8(B.O(this.c,null,null),24,null)}}
A.bpb.prototype={
h(d){var x=E.cQ(d),w=(x==null?$.cN():x).a,v=C.q.a5(C.d.ec(F.bi,new A.jYf(this)),3)
A:{if(0===v){x=w.as
break A}if(1===v){x=w.Q
break A}x=w.z
break A}return B.b8(new E.M5(E.fE0(x,w).l6(4),L.qr.ny(16),!0,null,null),16,null)}}
A.c9P.prototype={
h(d){var x,w,v,u,t,s=null,r=E.cQ(d),q=(r==null?$.cN():r).a
r=R.bW(d)!==P.ac?C.ae:B1.iL
x=this.d
w=this.c
v=w?q.as.a:q.d
u=Ad.e_(w?q.as.b:q.id,-1,C.N,1)
t=B.a([],y.V)
if(w)t.push(new B.cj(0,C.aN,q.as.a.C(0.45),C.K,x))
return B0.l0(s,s,s,s,C.aK,new B.am(v,s,u,s,t,s,s,C.bD),r,s,x,s,s,s,s,s,x)}}
A.cnH.prototype={
J(d,e){var x,w,v,u=this.b
if(u<=0)return
x=$.E()
w=B.G()
v=this.c
w.r=v.C(v.gbo()*u).gt()
w.b=C.a0
w.c=2
w.d=I.aR
w.e=I.bz
x=new B.ad(x.r,C.P,null,null,B.a([],y.v))
u=e.a
v=e.b
x.K(new B.bw(u*0.14,v*0.52))
x.K(new B.as(u*0.4,v*0.76))
x.K(new B.as(u*0.86,v*0.26))
d.ab(x,w)},
X(d){return d.b!==this.b||!d.c.j(0,this.c)}}
A.Xr.prototype={
a4D(){var x,w,v,u,t,s,r=null,q=y.p,p=B.a([],q)
for(x=H.a0(this.d,0,y.l),w=J.Q(x.a),x=x.b,v=new H.a1(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gG()):B.N(B.a_())
t=B.a([],q)
if(u.a>0)t.push(L.ab2)
t.push(u.b)
C.d.D(p,t)}s=E.pt(r,r,B.h(p,C.k,r,C.b,C.f,0,C.c),!0,this.a,r,C.G,!0,r,r)
p=this.e
if(p==null)return s
return B.h(B.a([p,s],q),C.k,r,C.cF,C.j,12,C.c)},
h(d){var x=this,w=null,v=x.c
return x.e==null?E.Uk(x.d,B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)):B.h(B.a([E.a6T(B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w),x.a4D()],y.p),C.k,w,C.b,C.j,0,C.c)}}
A.dJ8.prototype={
h(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=E.cQ(a8)
if(a7==null)a7=$.cN()
x=a7.a
w=$.ds()
v=B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0)
u=this.d
t=C.q.cu(C.d.aO(u,480,new A.jrX())+479,480)*480
s=this.c
r=a7.b.w
q=B.d(s.aP(t),a6,a6,a6,a6,a6,a6,a6,a6,a6,r,a6,a6,a6,a6,a6)
p=y.p
o=B.a([],p)
for(u=H.a0(u,0,y.S),n=J.Q(u.a),u=u.b,m=new H.a1(n,u),l=x.ch,k=y.O,j=this.e,i=x.ay,h=s.a===F.ab,g=w.a,f=w.b,w=w.c;m.B();){e=m.c
e=e>=0?new B.v(u+e,n.gG()):B.N(B.a_())
d=e.a
a0=e.b
e=B.V(B.ar(v),B.au(v),B.aG(v)+d,0,0,0,0)
e=s.gcv()[B.b9(e)-1]
a1=s.aP(a0)
a2=""+d
a3=B.V(B.ar(v),B.au(v),B.aG(v)+d,0,0,0,0)
a3=a3.a===g&&a3.b===f&&a3.c===w
if(j){a4=B.V(B.ar(v),B.au(v),B.aG(v)+d,0,0,0,0)
a4=(h?F.ch[B.b9(a4)-1]:s.gcv()[B.b9(a4)-1])[0]}else{a4=B.V(B.ar(v),B.au(v),B.aG(v)+d,0,0,0,0)
a4=h?F.ch[B.b9(a4)-1]:s.gcv()[B.b9(a4)-1]}a5=B.V(B.ar(v),B.au(v),B.aG(v)+d,0,0,0,0)
a2=B.h(B.a([new G.bt(1,C.aa,new A.dux(a0/t,a3,new H.aB("today-day-slot-"+a2,k)),a6),new B.M(a4,a6,r.ze(a5.a===g&&a5.b===f&&a5.c===w?i:l,0),a6,a6,a6,a6,a6,a6,a6,1,a6,a6,a6,a6,a6,new H.aB("today-day-label-"+a2,k))],p),C.h,a6,C.b,C.j,8,C.c)
o.push(new G.bt(1,C.aa,new B.dl(new B.fP(a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,e+", "+a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6,a6,a6,a6),!1,!1,a6,!0,!1,a2,a6),a6))}return E.pt(a6,a6,B.h(B.a([q,G.R(G.C(o,C.k,A3.B3,C.b,C.j,0,a6,a6),1)],p),C.k,a6,C.b,C.j,4,C.c),!0,M.jb,a6,AV.fh,!1,a6,a6)}}
A.dux.prototype={
h(d){var x,w=null,v=E.cQ(d),u=(v==null?$.cN():v).a,t=this.d?u.as:u.Q
v=t.a
x=B_.t5(v,B.a([u.d],y.Z),3)
return B.O(new B.u(14,w,new H.a4(new A.iEt(this,u,x,x.j(0,v)?t.c:B.dK(I.fR,x)),w),w),w,w)}}
A.buB.prototype={
gej(){var x=this.d
return x===$?this.d=AJ.Ae(new A.mob()):x},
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
return B.a9(E.bvH(new A.mnU(r),p,y.y),$async$bO)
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
bq(d){return this.bpz(d)},
bpz(d){var x=0,w=B.ah(y.H),v,u=this,t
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
d3(d){return this.cNS(d)},
cNS(d){var x=0,w=B.ah(y.H),v=this,u,t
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
if(v){AN.wV()
v=x.gej()
u=x.c
u.toString
v=$.aF.CW$.x.v(0,v.c)
if(v==null)v=u
E.eBW(v,B.d(new D.e(x.a.c.b.b).i("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
ek(){var x=0,w=B.ah(y.H),v=this,u
var $async$ek=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.bq(F.bl),$async$ek)
case 2:if(v.c!=null&&v.a.c.r===F.bl){u=v.a.c
u.fh(F.bl)
u.cy=0
u.V()}return B.af(null,w)}})
return B.ag($async$ek,w)},
ii(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.cy!=null)return
x=p.c
x.toString
n=n.b.b
w=new D.e(n).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
n=B.d(new D.e(n).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=B.a([],y.c)
for(u=0;u<4;++u){t=F.bJ[u]
s=new D.e(p.a.c.b.b)
v.push(new S.c0([s.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),s.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),s.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),s.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t.a],o,o,new A.moB(p,t),o,C.ap,o,!0,o))}v.push(new S.c0(new D.e(p.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,A.lN1(p),o,C.ap,o,!0,o))
v.push(new S.c0(new D.e(p.a.c.b.b).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),o,o,p.giy(),o,C.ap,o,!0,o))
s=p.a.c
if(s.ax!=null){s=new D.e(s.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
r=p.c
r.toString
q=O.eC()
v.push(new S.c0(s,o,o,p.gir(),o,C.ap,A0.iI(r,new B.cI(C.cV,!O.eC(),!1,!1,q,C.aP),!0),!0,o))}E.oxa(v,x,n,w)},
giP(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.X(r,C.a2,y.w).w
x=u.glf()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).i(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Up(E.z4(!1,B.aS(A8.hl,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,r,t),r)}else{r=new D.e(w.c.b.b).i(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=O.eC()
v=r+"  "+A0.iI(w,new B.cI(C.fl,!O.eC(),!1,!1,v,C.aP),!0)
v=E.Up(E.z4(!1,B.aS(AT.rp,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,v,t),v)
r=v}return r},
jZ(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.Q.a){case 1:r=d.$0()
break
case 2:x=B.aS(Aq.Gl,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=r.b.b
v=B.d(new D.e(w).i("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=B.d(new D.e(w).i("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
u=this.c
u.toString
v=E.bJX(E.k1(B.d(R.T(u).gi2(),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),Bl.vs,!1,s,r.ge0()),x,w,L.ab4,v)
r=v
break
case 0:r=new D.e(r.b.b).i("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(t=0;t<4;++t)x.push(K.dJ6)
r=B.J(s,s,s,B.h(x,C.k,s,C.b,C.j,8,C.c),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bf(new A.mmv(this),null,this.a.c,null)}}
A.ehl.prototype={
h(d){var x,w,v=null,u=E.cQ(d)
if(u==null)u=$.cN()
x=u.a
w=E.fE0(x.as,x)
return B.J(v,v,v,G.C(B.a([B.b8(new E.M5(w,L.qr.ny(40),!0,B.O(B.aS(Bj.rq,v,v,w.e,v,v,v,v,v,v,v,18,v,v),v,v),v),40,v),new G.at(1,C.R,B.d("Stint",v,v,v,v,v,v,v,v,v,u.b.c,v,v,v,v,v),v)],y.p),C.h,v,C.b,C.j,12,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,"Stint",v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)}}
A.bUG.prototype={
p(){return new A.ehg(new B.aq(null,y.t))}}
A.ehg.prototype={
gfC(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pf()
w=N.v_(x,v.a.c,$.oCK())
w.dt()
v.d!==$&&B.aL()
v.d=w
u=w}return u},
m(){this.gfC().m()
this.R()},
h(d){return new B.bf(new A.l_K(this),null,this.gfC().b,null)}}
A.cq1.prototype={
p(){var x=null,w=y.z
return new A.buB(new G.cA(I.bx,$.a6()),new B.aq(x,y.bs),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w))}}
A.dJ9.prototype={
mw(d){return C.d.cg(M.hU,new A.jrY(d))},
i7(d){var x=d.gff()==="en"?L.akH:new A.ehh(new D.e(Bo.bUI(d.gff())))
return new B.hl(x,y.bG)},
mn(d){return!1}}
A.ehh.prototype={
gTG(){return this.a.i("done","\u062a\u0645\u0651\u062a","\u5b8c\u4e86","erledigt")},
ajS(d){return d}}
var z=a.updateTypes(["~(f5)","DT(c)","y(by)","~()","b4<~>()","eH(c,B)","a4()","a_S<~>(b(c))","ko<a8?>(c,b?)","b4<~>([l?])","~(W<er>)","b8W(c,~(~()))","~(eB)","DS(c)","~(fN)","DT(c,b?)","c3(c,b,hs)","a4(c,b?)","kq<l>(c,B)","bm(c,W<Z>,b?)","Uo(c)","axQ(c,+comment,opensDay,position(+at,id,person,status,task,text(aZ,l,l,e7?,l,+(l,l,l,l)),y,jg))","N6(c)","~(W<ep>)","axT()","yQ(c,B)","bu3(c,x)","b8K(c,U<x>)","b8G(c,ck)","bb(c,cA,~()?)","b8Y(c,ck)","b8J(c)","b(c,ck)","ew(c,b?)","~(e0)","~(e2)","~(W<dA>)","hE(c,b?)","fj(c)","~(~(f5))","ew(c,B)","ew(c)","axN(c,y)","aWL(c)","~(eY)","l(ef)","~(ef)","l(by)","b(c,by)","Xr(c,ib<aZ>)","~(c0)","b4<~>(by)","aZF(c)","a6Y(b)","axL(c,b?)","a6W(dF)","~(U<dA>)"])
A.fEK.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=this.b,j=new U.w(B.a([null,k.as],y.L),e),i=E.xg(j,E.v9(k,L.jf,e,this.c,A_.aj,!1,l),k.d.a,A_.aj),h=j.gbi()
h=h==null?l:h.b
if(h==null)h=76
x=k.b
w=x.r
h=E.tG(d,h,w,l)
x=x.x
v=E.tG(d,0,x,l)
u=B.S(d,C.z)
u=u==null?l:u.gS()
if(u==null)u=C.y
t=w.r
t.toString
t=u.Z(t)
u=w.as
if(u==null)u=1
s=B.S(d,C.z)
s=s==null?l:s.gS()
if(s==null)s=C.y
r=j.gaq()
q=s.Z(r==null?18:r)
s=j.gds()
v=E.AP(j,1/0,1/0,h+v,0)
h=j.gis()
r=k.c
r=k.e.ny(48+r.b*r.c)
k=j.W(d.q(y.I).w)
if(k==null)k=AA.Si
p=y.p
o=B.a([],p)
n=i.e
m=this.a
C.d.D(o,B.a([new B.u(l,Math.max(q,t*u),B.O(B.bu(m.e,new B.bc(q,l,l,l,l,n,l,l,l)),l,l),l),Ab.aD],p))
o.push(G.R(E.mb(m.c,2,C.W,w.I(j.gH()).u(n),l),1))
w=B.a([G.C(o,C.v,l,C.b,C.j,0,l,l)],p)
C.d.D(w,B.a([AM.aq,E.mb(m.d,1,l,x.u(B.A(n,i.a,0.25)),C.bV)],p))
return new R.bm(s,P.a4,new B.r(v,new E.u8(i,r,!0,h,new B.n(k,B.h(w,C.k,l,C.cF,C.f,0,C.c),l),l),l),l)},
$S:z+19}
A.fGp.prototype={
$0(){return this.b.$1(!this.a.r)},
$S:0}
A.iMB.prototype={
$2(d,e){var x=null
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,this.a.b.w,C.a1,x,x,x,x)},
$S:62}
A.iMC.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.az(t[5],u)
x=t[2]
v=v.bS(x)
w=t[0]
return E.cQe(!0,null,x==="maya",e.c,v,t[3],u,w)},
$S:z+21}
A.iOF.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mh(x.d,d)},
$S:1}
A.iOG.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return G.C(B.a([G.R(E.a6V(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).i(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(t).i(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.z4(!1,AF.qq,x,f,new D.e(t).i("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cw,x,C.b,C.j,8,x,x)},
$S:z+29}
A.iNl.prototype={
$0(){return this.a.a.c.a.c.jW(this.b.a)},
$S:0}
A.iNm.prototype={
$0(){var x=this.b
return this.a.cnz(x,C.d.dU(x,this.c))},
$S:0}
A.iLW.prototype={
$1(d){return this.a.a.c.a.c.mf(this.b.a,d)},
$S:97}
A.iLX.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c.a.c.b.b,u=B.d(new D.e(v).i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=B.d(new D.e(v).i("Add files","\u0625\u0636\u0627\u0641\u0629 \u0645\u0644\u0641\u0627\u062a","\u30d5\u30a1\u30a4\u30eb\u3092\u8ffd\u52a0","Dateien hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.o0r(e,t,B.d(!this.b?new D.e(v).i("Drop files here, or add them from your device.","\u0623\u0641\u0644\u062a \u0627\u0644\u0645\u0644\u0641\u0627\u062a \u0647\u0646\u0627 \u0623\u0648 \u0623\u0636\u0641\u0647\u0627 \u0645\u0646 \u062c\u0647\u0627\u0632\u0643.","\u3053\u3053\u306b\u30d5\u30a1\u30a4\u30eb\u3092\u30c9\u30ed\u30c3\u30d7\u3059\u308b\u304b\u3001\u30c7\u30d0\u30a4\u30b9\u304b\u3089\u8ffd\u52a0\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Dateien hier ablegen oder vom Ger\xe4t hinzuf\xfcgen."):new D.e(v).i("Proofs and photos from the site.","\u0646\u0645\u0627\u0630\u062c \u0648\u0635\u0648\u0631 \u0645\u0646 \u0627\u0644\u0645\u0648\u0642\u0639.","\u6821\u6b63\u5237\u308a\u3084\u73fe\u5730\u306e\u5199\u771f\u306a\u3069\u3002","Korrekturen und Fotos vom Ort."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u,new A.iLL(w,this.c))},
$S:z+42}
A.iLL.prototype={
$0(){return this.a.a.c.a.c.nC(this.b.a)},
$S:0}
A.iOc.prototype={
$1(d){var x=this.a
return new A.aZF(x.a.c.a.c,this.b,this.c,x.gcnx(),null)},
$S:z+52}
A.iO6.prototype={
$0(){var x=this.a.a.c.a.c,w=x.a
w.ps(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.iUp.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.ax
if(v==null||v.c.a!==w.d)return C.ai
return new B.bf(new A.iTL(x,v,this.b),null,v,null)},
$S:11}
A.iTL.prototype={
$2(c3,c4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1="Task details",a2="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a3="Comments",a4="\u0627\u0644\u062a\u0639\u0644\u064a\u0642\u0627\u062a",a5="\u30b3\u30e1\u30f3\u30c8",a6="Kommentare",a7="Estimate (minutes)",a8="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a9="Sch\xe4tzung (Minuten)",b0="Priority",b1="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",b2="Priorit\xe4t",b3=this.a,b4=this.b,b5=b3.a.c.a.c.pB(b4.c.a),b6=B.X(c3,C.a2,y.w).w.a.a>=600,b7=b4.b,b8=!b7,b9=b8&&b3.a.c.a.c.x===F.h0,c0=b4.c,c1=b4.d?b4.ju(new D.e(b3.a.c.a.c.b.b)):C.dH,c2=b3.a
if(b7){b7=c2.c
x=new D.e(b7.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe")
w=x
x=b7
b7=w}else{b7=c2.c
x=new D.e(b7.a.c.b.b).i(a1,a2,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
w=x
x=b7
b7=w}b7=E.b8z(C.ay,b3.giC(),B.d(b7,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0))
if(b9)c2=b3.cnA()
else{v=b6?a0:1/0
c2.toString
x=x.c
x.toString
c2=O.eC()
c2=A0.iI(x,new B.cI(C.cV,!O.eC(),!1,!1,c2,C.aP),!0)
x=b4.ghW()?b3.a.c.gir():a0
c2=new B.u(v,a0,E.Up(E.z3(!1,B.d(new D.e(b3.a.c.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),AD.pu,!1,a0,x),c2),a0)}x=y.p
v=B.a([],x)
if(b8&&b6){u=this.c.q(y.I).w===C.E?6:-6
t=b3.a.c.a.c
s=t.b.b
r=new D.e(s).i("Breadcrumb","\u0645\u0633\u0627\u0631 \u0627\u0644\u062a\u0646\u0642\u0644","\u30d1\u30f3\u304f\u305a\u30ea\u30b9\u30c8","Navigationspfad")
q=b4.a
v.push(B.et(E.o0j(B.a([new E.Ui(B.d(new D.e(s).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),b3.gkB()),new E.Ui(B.d(t.bR(q.d),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),new A.iPP(b3,b4)),new E.Ui(B.d(D.az(q.b,b3.a.c.a.c.b.b),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),a0)],y.a),r),new B.p(u,0),!0))}if(b8){u=b3.a.c.a.c
t=u.b.b
s=new D.e(t).i(a1,a2,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
r=u.x
q=B.d(new D.e(t).i("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
p=y.bI
o=b5===0
t=o?B.d(new D.e(t).i(a3,a4,a5,a6),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0):B.h3(B.b6(B.a([B.b6(a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,new D.e(t).i(a3,a4,a5,a6)),new G.tg(new B.n(Bn.qg,E.o0h(b5),a0),C.qD,a0,a0)],y.R),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
if(o)o=a0
else{o=b3.a.c.a.c.b.b
n=new D.e(o)
n=new D.e(o).i(a3,a4,a5,a6)+(n.i(", ","\u060c ","\u3001",", ")+n.q7(b5))
o=n}v.push(E.nBd(u.gWi(),s,B.a([new E.qA(F.wd,q,a0,p),new E.qA(F.h0,t,o,p)],y.x),r,y.m))}if(b9)v.push(b3.cnv())
else{u=E.nBe(B.d(c0.a,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),B.aS(Az.aaw,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),a0)
t=new D.e(b3.a.c.a.c.b.b).i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
t=E.a6V(a0,!1,b3.geo(),!0,a0,c1.v(0,"title"),a0,a0,a0,a0,a0,a0,a0,t,a0,1,a0,!1,new A.iPQ(b3,b4),a0,a0,a0,a0,a0)
s=new D.e(b3.a.c.a.c.b.b).i("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
s=E.a6V(a0,!1,b3.gj1(),!0,a0,a0,a0,a0,a0,a0,a0,a0,a0,s,a0,7,3,!1,new A.iPR(b3,b4),a0,a0,a0,a0,a0)
r=new D.e(b3.a.c.a.c.b.b).i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
q=B.V(2020,1,1,0,0,0,0)
p=B.V(2040,12,31,0,0,0,0)
p=E.o0p($.ds(),c1.v(0,"due"),q,r,p,b4.grm(),c0.f)
r=B.d(new D.e(b3.a.c.a.c.b.b).i(a7,a8,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a9),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
q=C.q.F(c0.r,5,480)
q=B.a([new B.a5(!0,new E.a6R(r,!0,a0),a0),new B.a7(C.C,a0,a0,E.o0I(480,5,new A.iPS(b4,c0),new D.e(b3.a.c.a.c.b.b).i(a7,a8,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a9),5,q),a0)],x)
m=c1.v(0,"estimate")
if(m!=null)q.push(A.o0t(m))
r=B.h(q,C.k,a0,C.b,C.j,0,C.c)
q=b3.a.c.a.c.b.b
o=B.d(new D.e(q).i(b0,b1,"\u512a\u5148\u5ea6",b2),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
q=new D.e(q).i(b0,b1,"\u512a\u5148\u5ea6",b2)
n=y.W
l=B.bZ([c0.w],n)
k=B.a([],y.u)
for(j=y.aa,i=0;i<3;++i){h=F.iV[i]
g=new D.e(b3.a.c.a.c.b.b)
k.push(new E.qA(h,new B.M([g.i("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),g.i("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),g.i("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][h.a],a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),a0,j))}q=B.h(B.a([new B.a5(!0,new E.a6R(o,!0,a0),a0),E.fFU(!0,new A.iPT(b4,c0),k,l,q,n)],x),C.k,a0,C.b,C.j,0,C.c)
o=B.d(new D.e(b3.a.c.a.c.b.b).i("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
n=B.a([],x)
for(l=c0.x,i=0;i<3;++i){f=F.bO[i]
k=new D.e(b3.a.c.a.c.b.b)
n.push(new E.a6P(new B.M([k.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][f.a],a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),l.k(0,f),new A.iPU(b4,f),a0))}o=B.h(B.a([new B.a5(!0,new E.a6R(o,!0,a0),a0),Ag.hJ(n,I.at,C.x,8,8)],x),C.v,a0,C.b,C.j,0,C.c)
n=c0.y
l=b3.a.c.a.c.b.b
k=c0.z
l=B.a([new B.cT(B.J(a0,a0,n,E.w0(!0,!1,a0,1,a0,new A.iPV(b4,c0),!1,a0,!1,a0,a0,B.d(new D.e(l).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),new B.a5(!0,new B.fU(!0,E.cPU(!1,new A.iPW(b4,c0),a0,!1,n),a0),a0),a0,a0),!1,a0,a0,a0,a0,a0,!1,a0,!1,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,C.o,a0),a0),new A.cQC(B.d(new D.e(l).i("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),k,new A.iPY(b4,c0),a0)],x)
if(k){n=b3.a.c.a.c.b.b
l.push(new A.c0F(new D.e(n),new D.e(n).i("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),c0.Q,new A.iPZ(b4),a0))}u=B.a([new B.a7(C.C,a0,a0,u,a0),t,s,new H.a4(new A.iQ_(b3,c0,c1,b4),a0),p,r,q,o,E.Uk(l,a0)],x)
if(b8){b4=b4.a
b8=b3.cnu(b4,!b6)
e=b3.a.c.a.c.a.f.$0()
d=b3.a.c.a.c.pA(b4.a,e)
t=b3.a.c.a.c
s=B.d(new D.e(t.b.b).i("Created by","\u0623\u0646\u0634\u0623\u0647\u0627","\u4f5c\u6210\u8005","Erstellt von"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
t=B.d(t.bS(b4.as),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
r=b3.a.c.a.c.b.b
q=B.d(new D.e(r).i("Created","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0625\u0646\u0634\u0627\u0621","\u4f5c\u6210\u65e5\u6642","Erstellt"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
r=B.d(new D.e(r).hU(b4.at,e),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
p=b3.a.c.a.c.b.b
o=B.d(new D.e(p).i("Last edited","\u0622\u062e\u0631 \u062a\u0639\u062f\u064a\u0644","\u6700\u7d42\u66f4\u65b0","Zuletzt bearbeitet"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
b4=B.d(new D.e(p).hU(b4.ax,e),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
p=b3.a.c.a.c.b.b
n=B.d(new D.e(p).i("Time tracked","\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Zeit"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
C.d.D(u,B.a([b8,new E.bJE(B.a([new B.a3_(s,t),new B.a3_(q,r),new B.a3_(o,b4),new B.a3_(n,B.d(d===0?new D.e(p).i("None yet","\u0644\u0627 \u0634\u064a\u0621 \u0628\u0639\u062f","\u307e\u3060\u3042\u308a\u307e\u305b\u3093","Noch keine"):new D.e(p).aP(d),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0))],y.b),a0)],x))}C.d.D(v,u)}return G.q1(!1,A.axR(B.h(v,C.k,a0,C.b,C.j,24,C.c),c2,!1,640,!0,b7),new A.iQ0(b3),y.X)},
$S:z+8}
A.iQ0.prototype={
$2(d,e){if(!d)this.a.ci()},
$S:90}
A.iPP.prototype={
$0(){return this.a.di(this.b.a.d)},
$S:0}
A.iPQ.prototype={
$1(d){return this.b.pu(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iPR.prototype={
$1(d){return this.b.pp(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iQ_.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gS()
w=(x==null?C.y:x).Z(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new D.e(x.a.c.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=y.s
s=B.a([],t)
for(r=0;r<3;++r)s.push(F.bi[r].a)
q=m.c
p=m.d
o=y.N
s=E.nB_(x.a.c.a.c.gkT(),q.v(0,"project"),l,v,new A.iPl(p,u),s,!0,u.d,o)
v=x.a.c.a.c.b.b
n=new D.e(v).i("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new D.e(v).i("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=B.a([],t)
for(r=0;r<5;++r)t.push(F.bb[r].a)
return G.bh(I.L,B.a([new B.u(k,l,s,l),new B.u(k,l,E.nB_(x.a.c.a.c.gj2(),q.v(0,"assignee"),v,n,new A.iPm(p,u),t,!0,u.e,o),l)],y.p),I.at,C.x,I.L,24,16,l)},
$S:z+5}
A.iPl.prototype={
$1(d){var x=this.a
x.c=this.b.pc(d)
x.V()
return null},
$S:1}
A.iPm.prototype={
$1(d){var x=this.a
x.c=this.b.p8(d)
x.V()
return null},
$S:1}
A.iPS.prototype={
$1(d){var x
if(d!=null){x=this.a
x.c=this.b.p9(C.i.a3(d))
x.V()}},
$S:96}
A.iPT.prototype={
$1(d){var x=this.a
x.c=this.b.pb(d.gai(d))
x.V()
return null},
$S:z+10}
A.iPU.prototype={
$1(d){return this.a.nw(this.b)},
$S:3}
A.iPV.prototype={
$0(){var x=this.a,w=this.b
x.c=w.nq(!w.y)
x.V()
return null},
$S:0}
A.iPW.prototype={
$1(d){var x=this.a
x.c=this.b.nq(d===!0)
x.V()
return null},
$S:25}
A.iPY.prototype={
$1(d){var x=this.a
x.c=this.b.nE(d)
x.V()
return null},
$S:3}
A.iPZ.prototype={
$1(d){var x=this.a
x.c=x.c.pd(d)
x.V()
return null},
$S:2}
A.ip1.prototype={
$0(){return this.bol()},
bol(){var x=0,w=B.ah(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new R.eB(C.q.cu(o,60),C.q.a5(o,60),0)
o=new A.ip4(q,p)
u=v.b
t=y.aP
x=B.X(u,C.a2,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.a9(E.nMY(o,u,B.a([new B.aK(new A.ioR(q,p),null)],y.p),s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.a9(E.bvH(new A.ioS(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.f.$1(r.a*60+r.b)
return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.ip4.prototype={
$1(d){return new Ah.fj(new A.ioY(this.a,this.b),null)},
$S:7}
A.ioY.prototype={
$2(d,e){var x=this.a
return E.o0N(this.b.d,1,new A.ioX(x,e),null,x.a)},
$S:z+11}
A.ioX.prototype={
$1(d){return this.b.$1(new A.ioW(this.a,d))},
$S:z+12}
A.ioW.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ioR.prototype={
$1(d){var x=null
return E.z3(!1,B.d(this.b.c.i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ioM(this.a,d))},
$S:z+13}
A.ioM.prototype={
$0(){var x=this.a.a
B.ay(this.b,!1).aI(x)
return null},
$S:0}
A.ioS.prototype={
$1(d){var x=null,w=this.b,v=w.c
return new E.DT(B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.c.$1(d),B.a([E.a6O(B.d(v.i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.ioK(d)),E.z3(!1,B.d(v.i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ioL(this.a,d))],y.p),x,x)},
$S:z+1}
A.ioK.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.ioL.prototype={
$0(){var x=this.a.a
B.ay(this.b,!1).aI(x)
return null},
$S:0}
A.mfi.prototype={
$2(d,e){var x,w,v=this,u=null,t=v.b,s=v.a,r=t[C.q.F(s.gdZ().b,0,t.length-1)],q=v.c,p=v.d,o=v.e,n=v.f,m=p.jS(r.d),l=p.a,k=l===F.ab,j=k?"\u060c ":" \xb7 ",i=v.r,h=i.bS(r.e)
i=i.a.f.$0()
k=k?"\u060c ":" \xb7 "
x=y.p
w=B.h(B.a([new H.a4(new A.meC(s,q,t,p,o,n),u),B.d(m+j+(h+k+p.hU(r.f,i)),u,u,u,u,u,u,u,u,u,n.b.f,u,u,u,u,u)],x),C.k,u,C.b,C.f,10,C.c)
t=q?u:U.dV(u,u,u,u,u,u,u,u,u,u,u,new B.aE(new B.D(o+48,1/0),y.as),u,u,u,u,u,u,u,u,u,A7.aJ,u,u)
l=B.d(D.az(r.c,l),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=v.w
o=B.X(q,C.a2,y.w).w
q=B.S(q,C.z)
q=q==null?u:q.gS()
return new E.DT(l,new B.r(new B.B(0,1/0,0,Math.max(160,o.a.b-80-(q==null?C.y:q).Z(184))),G.a3(w,C.m,u,C.t,u,u,u,u,u,u,!1,C.w),u),B.a([E.k1(B.d(p.i("Remove file","\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0644\u0641","\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664","Datei entfernen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!0,u,new A.mfF(s,d,r)),E.z3(!1,B.d(p.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b","Schlie\xdfen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!1,u,new A.mg_(d))],x),t,u)},
$S:z+15}
A.mfF.prototype={
$0(){B.ay(this.b,!1).aI(null)
this.a.a.k0(this.c)},
$S:0}
A.mg_.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.meC.prototype={
$2(d,e){var x,w,v=this,u=null,t="Attachments",s="\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a",r=v.a,q=v.c,p=v.d,o=v.e
if(v.b)r=Ak.nj(!1,u,C.m,r.gdZ(),u,0,new A.me1(r,q),q.length,u,new A.me2(e,o,v.f,p),!1,B9.h9,u,p.i(t,s,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),u,C.G,1)
else{x=r.gdZ()
w=q.length
p=E.o0l(x,Math.min(e.b,o)*3/4,new A.me3(r,q),w,p.i(t,s,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"))
r=p}return r},
$S:9}
A.me1.prototype={
$2(d,e){return this.a.b8k(this.b[e])},
$S:53}
A.me2.prototype={
$3(d,e,f){var x=this,w=null,v=x.a.b,u=x.c,t=B.a([new B.u(w,Math.min(v,x.b)*3/4,E.pt(w,w,new B.fm(B.b0(u.d.a.h9(A_.as)-4),w,C.ar,e,w),!0,w,w,Bf.b2,!1,w,w),w)],y.p),s=f.b,r=f.a
if(s*48<=v)t.push(E.nB6(f.f,r,s))
else t.push(B.d(x.d.qt(r+1,s),w,w,w,w,w,w,w,w,w,u.b.f,C.a1,w,w,w,w))
return B.h(t,C.h,w,C.b,C.f,8,C.c)},
$S:z+16}
A.me3.prototype={
$2(d,e){return this.a.b8k(this.b[e])},
$S:53}
A.ks2.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aP(C.i.a3(d))},
$S:4}
A.lFT.prototype={
$1(d){var x=this.a.f.gbe()
return x==null?null:x.j0()},
$S:100}
A.lFS.prototype={
$1(d){return A.nJQ(new A.lFJ(this.a))},
$S:108}
A.lFJ.prototype={
$1(d){var x=this.a
return new B.bf(new A.lFu(x),null,x.a.c,null)},
$S:130}
A.lFu.prototype={
$2(d,e){return new H.a4(new A.lFf(this.a),null)},
$S:z+17}
A.lFf.prototype={
$2(d,e){var x=e.b>=840,w=x&&this.a.a.c.y===F.dD,v=x&&!w,u=this.a,t=u.a.c.ax
t=t==null?null:t.c.a
return Q.wn(new A.lEg(u,v),new A.lEi(),new A.lEj(u),new A.lEk(u,v,x,w),462,new A.lEl(u),t,v,y.N)},
$S:z+18}
A.lEl.prototype={
$1(d){if(d==null)this.a.a.c.cY(null)},
$S:65}
A.lEk.prototype={
$1(d){var x=this,w=x.a
return w.gej().tl(A.p26(w,x.d,x.c),x.b)},
$S:7}
A.lEi.prototype={
$1(d){return E.nB7(d,null,y.H)},
$S:z+7}
A.lEg.prototype={
$2(d,e){var x=this.a
return x.gej().t9(new H.a4(new A.lDO(e,x),null),this.b)},
$S:91}
A.lDO.prototype={
$2(d,e){var x
if(e.b<96)x=C.ai
else{x=this.a
x=new A.c3q(this.b,x,new H.aB(x,y.O))}return x},
$S:9}
A.lEj.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.b8z(C.ay,v,B.d(new D.e(t.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.Q===M.eb&&t.gj6().length!==0
x=B.aS(Bi.vl,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.axR(A.p8y(Bb.pf(E.o0s(v,x,B.d(new D.e(u).i("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,!1,1040,!1,s)},
$S:z+20}
A.lyr.prototype={
$0(){return A.ohk(this.a)},
$S:0}
A.lA5.prototype={
$1(d){return d.lv()},
$S:z+0}
A.lxX.prototype={
$0(){return A.lqo(this.a)},
$S:8}
A.lCq.prototype={
$1(d){var x=this.a.a.c
new A.lB5(d).$1(x.c)
x.V()
return null},
$S:1}
A.lB5.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lCr.prototype={
$1(d){var x,w=null,v=this.a,u=A.p18(v,this.b),t=v.a.c,s=t.e,r=B.aS(s?A8.ee:Au.tP,w,w,w,w,w,w,w,w,w,w,w,w,w)
t=t.b.b
x=[u,E.k1(B.d(s?new D.e(t).i("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(t).i("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),r,!1,w,new A.lB4(v))]
return Ae.tT(C.d.gai(x),w,w,8,C.d.gb4(x),4)},
$S:z+22}
A.lB4.prototype={
$0(){return this.a.a.c.px()},
$S:0}
A.lCs.prototype={
$1(d){return A.lAv(this.a,d.gai(d))},
$S:z+23}
A.lCt.prototype={
$1(d){var x=this.a.a.c
new A.lB3().$1(x.c)
x.V()
return null},
$S:3}
A.lB3.prototype={
$1(d){return d.a=F.fy},
$S:z+0}
A.lCv.prototype={
$1(d){var x=this.a.a.c
new A.lB2(this.b).$1(x.c)
x.V()
return null},
$S:3}
A.lB2.prototype={
$1(d){return d.d=d.d.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lCw.prototype={
$1(d){var x=this.a.a.c
new A.lB1(this.b).$1(x.c)
x.V()
return null},
$S:3}
A.lB1.prototype={
$1(d){return d.e=d.e.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lCx.prototype={
$1(d){var x=this.a.a.c
new A.lB0(this.b).$1(x.c)
x.V()
return null},
$S:3}
A.lB0.prototype={
$1(d){return d.f=d.f.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lCy.prototype={
$0(){return this.a},
$S:z+24}
A.lCz.prototype={
$2(d,e){var x,w,v,u,t,s=this,r=null,q=e.b,p=s.a
q=q-2*p>1040?q-p-1040:p
x=B.aM(s.c,y.l)
w=s.d
v=w.length
if(v===0)x.push(s.e)
else x.push(E.a6T(B.d(new D.e(s.f.a.c.b.b).mm(v),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r))
v=y.p
x=B.a([new An.lB(B.h(x,C.k,r,C.b,C.j,16,C.c),r)],v)
u=s.r&&w.length!==0
t=s.f
if(u)x.push(new An.lB(A.p2g(t),r))
else x.push(Bq.Ka(new A.lB_(w,t),w.length,r))
return AR.tv(0,r,C.m,r,C.t,r,I.ho,r,r,r,!1,r,C.w,!1,B.a([new G.BG(new B.ak(p,8,q,48+s.b.r.d),new Bk.N5(x,r),r)],v))},
$S:z+25}
A.lB_.prototype={
$2(d,e){var x=this.a,w=x[e]
return new A.bu3(e===0,e===x.length-1,A.p0E(this.b,w),new H.aB("task-well-row-"+w.a,y.O))},
$S:z+26}
A.lnX.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).i("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.r)
for(x=J.Q(e),w=this.b;x.B();)t.push(w[x.gG()])
return E.nB4(new A.lnT(v),t,u)},
$S:z+27}
A.lnT.prototype={
$2(d,e){return E.z4(!1,A9.o9,null,e.e,new D.e(this.a.a.c.b.b).i("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),null)},
$S:z+28}
A.loQ.prototype={
$2(d,e){var x=null
return B.aa(x,x,!1,x,new A.cnH(e,d,x),Aa.ye,!1)},
$S:521}
A.loR.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.ml(v.a):x.d3(v)},
$S:0}
A.loS.prototype={
$0(){var x=this.a,w=this.b
return A.bsR(x,w,new A.loA(x,w,this.c))},
$S:0}
A.loA.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c.y)},
$S:0}
A.loU.prototype={
$0(){return A.oh8(this.a,this.b)},
$S:0}
A.lnO.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.lne.prototype={
$1(d){return d.y},
$S:z+2}
A.lnf.prototype={
$0(){var x=this.a,w=this.b
return A.bsR(x,w,new A.ln5(x,w,this.c))},
$S:0}
A.ln5.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c)},
$S:0}
A.lng.prototype={
$0(){return A.en1(this.a,this.b)},
$S:0}
A.lnh.prototype={
$0(){return A.oh8(this.a,this.b)},
$S:0}
A.lpM.prototype={
$2(d,e){var x=this.a
return E.Up(E.z4(!1,A9.o9,null,e.e,x,null),x)},
$S:z+30}
A.lzP.prototype={
$0(){var x=null,w=this.a,v=w.a.c.pg(this.b),u=w.gej(),t=w.c
t.toString
u=$.aF.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.eBW(u,B.d(new D.e(t).i("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lzD(w,v))},
$S:0}
A.lzD.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pt(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.lzw.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=F.bi[w]
t.push(new E.PF(new B.M(D.az(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.Rs(new A.bpb(v.a,u),u),u,u,u,new A.lz4(d,v),!1,u,!1,!0,1,u,u,u))}return E.Uk(t,u)},
$S:z+31}
A.lz4.prototype={
$0(){B.ay(this.a,!1).aI(this.b.a)
return null},
$S:0}
A.lzd.prototype={
$0(){return this.a.a.c.p5(this.b,this.c)},
$S:0}
A.lDD.prototype={
$2(d,e){var x=this.a,w=x.a.c.gfD(),v=x.a.c,u=v.e
u=B.a([E.o0o(v.gfD().gip(),w,x.gkb(),u,y.G)],y.p)
if(x.a.c.gfD().git()>1){w=x.a.c
v=new D.e(w.b.b).i("Pages","\u0627\u0644\u0635\u0641\u062d\u0627\u062a","\u30da\u30fc\u30b8","Seiten")
u.push(B.O(E.nB8(new A.lDi(x),w.gfD().r+1,x.a.c.gfD().git(),v),null,null))}return B.h(u,C.k,null,C.b,C.j,16,C.c)},
$S:58}
A.lDi.prototype={
$1(d){return this.a.a.c.gfD().or(d-1)},
$S:2}
A.lwT.prototype={
$1(d){var x=null,w=this.a,v=w.giJ(),u=this.b.a
if(v===0)w=new D.e(u.c.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{v=u.c.b.b
w=new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(v).cR(w.giJ())+")"}return E.k1(B.d(w,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),V.Gq,!1,x,d)},
$S:45}
A.lwj.prototype={
$2(d,e){return this.a.$1(e.e)},
$S:z+32}
A.lwk.prototype={
$2(d,e){var x=this.a
return new B.r(new B.B(0,1/0,0,C.i.F(B.X(d,C.a2,y.w).w.a.b-240,240,1/0)),new B.bf(new A.lwa(x),null,x.a.c,null),null)},
$S:175}
A.lwa.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c,u=A.ogG(w,v.c,v.ghP(),!0)
w=A.ogR(w)
return G.a3(B.h(B.a([u,new B.a7(C.C,x,x,E.a6O(B.d(new D.e(v.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,w),x)],y.p),C.k,x,C.b,C.f,16,C.c),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+33}
A.ltJ.prototype={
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
r=B.a([],y.P)
for(q=y.bB,p=0;p<3;++p){o=F.h5[p]
n=new D.e(x.a.c.b.b)
r.push(new E.z5(o,new B.M([n.i("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.i("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),q))}q=e.c
s=E.fG5(r,u,new A.lsr(q),s,y.A)
u=new D.e(x.a.c.b.b).i("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.F)
for(m=y.q,p=0;p<3;++p){o=M.hm[p]
l=new D.e(x.a.c.b.b)
n.push(new E.z5(o,new B.M([l.i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.i("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),m))}u=E.fG5(n,u,new A.lss(q),r,y.cL)
r=new D.e(x.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(F.bi[p].a)
l=x.a.c
k=y.N
m=E.fE5(d,d,l.gkT(),r,new A.lst(q),m,d,t.d,k)
r=e.d
l=l.b.b
if(r){l=new D.e(l).i(a0,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",a1)
n=B.a([],n)
for(p=0;p<5;++p)n.push(F.bb[p].a)
n=E.fE5(d,d,x.a.c.gj2(),l,new A.lsu(q),n,d,t.e,k)}else{j=new D.e(l).i(a0,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",a1)
l=new D.e(l).i("Anyone","\u0623\u064a \u0634\u062e\u0635","\u5168\u54e1","Alle")
i=B.a([],n)
for(p=0;p<5;++p)i.push(F.bb[p].a)
h=x.a.c
n=B.a([],n)
for(p=0;p<5;++p){g=F.bb[p].a
if(t.e.k(0,g))n.push(g)}n=E.nBf(h.gj2(),l,j,new A.lsv(q),i,n,k)}x=x.a
if(r){x=x.c.b.b
t=E.fE5(d,d,new D.e(x).gkY(),new D.e(x).i(a2,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",a2),new A.lsw(q),F.bO,d,t.f,y.n)
x=t}else{x=x.c.b.b
r=new D.e(x).i(a2,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",a2)
l=new D.e(x).i("Any label","\u0623\u064a \u0648\u0633\u0645","\u3059\u3079\u3066\u306e\u30e9\u30d9\u30eb","Alle Labels")
k=B.a([],y.B)
for(p=0;p<3;++p){f=F.bO[p]
if(t.f.k(0,f))k.push(f)}x=E.nBf(new D.e(x).gkY(),l,r,new A.lsy(q),F.bO,k,y.n)}t=y.p
return G.bh(I.L,B.a([new B.u(v,d,s,d),new B.u(v,d,u,d),new B.u(v,d,m,d),new B.u(v,d,B.h(B.a([n,x],t),C.k,d,C.b,C.j,16,C.c),d)],t),I.at,C.x,I.L,16,24,d)},
$S:z+5}
A.lsr.prototype={
$1(d){return this.a.$1(new A.lqO(d))},
$S:z+34}
A.lqO.prototype={
$1(d){return d.a=this.a},
$S:z+0}
A.lss.prototype={
$1(d){return this.a.$1(new A.lqN(d))},
$S:z+35}
A.lqN.prototype={
$1(d){return d.b=this.a},
$S:z+0}
A.lst.prototype={
$1(d){return this.a.$1(new A.lqM(d))},
$S:17}
A.lqM.prototype={
$1(d){return d.d=this.a},
$S:z+0}
A.lsu.prototype={
$1(d){return this.a.$1(new A.lqL(d))},
$S:17}
A.lqL.prototype={
$1(d){return d.e=this.a},
$S:z+0}
A.lsv.prototype={
$1(d){return this.a.$1(new A.lqK(d))},
$S:59}
A.lqK.prototype={
$1(d){return d.e=J.n9(this.a)},
$S:z+0}
A.lsw.prototype={
$1(d){return this.a.$1(new A.lqJ(d))},
$S:z+36}
A.lqJ.prototype={
$1(d){return d.f=this.a},
$S:z+0}
A.lsy.prototype={
$1(d){return this.a.$1(new A.lqI(d))},
$S:z+56}
A.lqI.prototype={
$1(d){return d.f=J.n9(this.a)},
$S:z+0}
A.ly5.prototype={
$0(){return A.luk(this.a)},
$S:8}
A.lvw.prototype={
$1(d){return new Ah.fj(new A.lv3(this.a,this.b),null)},
$S:z+38}
A.lv3.prototype={
$2(d,e){var x=this.b
return A.ogG(this.a,x,new A.luW(e,x),!1)},
$S:162}
A.luW.prototype={
$1(d){return this.a.$1(new A.luv(d,this.b))},
$S:z+39}
A.luv.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.lvO.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b
return B.a([E.a6O(B.d(new D.e(v).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lv4(w,d)),E.z3(!1,B.d(new D.e(v).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lv5(w,this.b,d))],y.p)},
$S:192}
A.lv4.prototype={
$0(){A.ohk(this.a)
this.b.$0()},
$S:0}
A.lv5.prototype={
$0(){var x=this.a.a.c
new A.luE(this.b).$1(x.c)
x.V()
this.c.$0()},
$S:0}
A.luE.prototype={
$1(d){return d.kc(0,this.a)},
$S:z+0}
A.msf.prototype={
$2(d,e){var x=null
return G.a3(new B.r(new B.B(0,1/0,e.d,1/0),B.O(this.a,x,x),x),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+40}
A.mAa.prototype={
$1(d){var x=null
return G.a3(this.a.$1(d),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+41}
A.mA9.prototype={
$1(d){return this.a.aI(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mAb.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mzG(d,u.e))
if(r==null)r=C.ay
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=G.a3(u.c.$1(d),C.m,t,C.t,t,t,t,t,t,t,!1,C.w)
w=B.a([],y.p)
v=J.cz(r)
if(v.gag(r)>1)C.d.D(w,v.kc(r,v.gag(r)-1))
w.push(E.a6O(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.mzH(d)))
if(v.gfd(r))w.push(v.gb4(r))
return new E.DT(s,x,w,t,t)},
$S:z+1}
A.mzG.prototype={
$1(d){B.ay(this.a,!1).aI(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mzH.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.lS6.prototype={
$0(){return new H.a4(new A.lRO(this.a,this.b,this.c),null)},
$S:z+6}
A.lRO.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=e.b,m=n>=760,l=y.p,k=B.a([],l),j=this.a,i=this.b
if(m)k.push(G.C(B.a([G.R(j,1),new B.u(280,o,A.ohL(i),o)],l),C.h,o,C.b,C.j,32,o,o))
else C.d.D(k,B.a([j,A.ohL(i)],l))
switch(this.c.a){case 0:n=i.c
n.toString
n=E.cQ(n)
x=(n==null?$.cN():n).b
n=i.a.c
w=n.jl(n.at)
n=i.a.c
v=n.b.e
u=A2.vz(n)
n=i.c
n.toString
n=B.S(n,C.z)
n=n==null?o:n.gS()
t=(n==null?C.y:n).Z(1)
n=i.a.c.b.b
j=new D.e(n).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(n).gnu()
r=E.o0w(o,j,o,u.b,o,new D.e(n).q1(w,v),160*C.i.F(t,1,1.6),u.a,s)
s=i.a.c.b.b
q=B.h(B.a([B.d(new D.e(s).i("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),o,o,o,o,o,o,o,o,o,x.w,o,o,o,o,o),B.d(new D.e(s).aP(v),o,o,o,o,o,o,o,o,o,x.d,o,o,o,o,o),B.d(new D.e(i.a.c.b.b).pw(w,v),o,o,o,o,o,o,o,o,o,x.f,o,o,o,o,o)],l),C.v,o,C.b,C.j,4,C.c)
s=B.a([],l)
if(t>1.4)C.d.D(s,B.a([B.O(r,o,o),q],l))
else s.push(G.C(B.a([r,G.R(q,1)],l),C.h,o,C.b,C.j,24,o,o))
if(w>0)s.push(A.p3E(i,i.a.c.at))
n=A.lN1(i)
s.push(E.z3(!1,B.d(new D.e(i.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),X.e4,!1,o,n))
s=B.h(s,C.k,o,C.b,C.j,12,C.c)
i=A.p2S(i,m)
n=m?G.C(B.a([G.R(s,2),G.R(i,3)],l),C.v,o,C.b,C.j,24,o,o):B.h(B.a([s,i],l),C.k,o,C.b,C.j,24,C.c)
break
case 1:n=m?(n-24)/2:o
p=A.oZf(i)
if(n==null){n=B.a([new Y.fY(A.ofg(i),150,8,o),A.oeU(i)],l)
if(p!=null)n.push(p)
n.push(A.oek(i,220))}else{j=B.aM(A.ofg(i),y.l)
if(p!=null)j.push(p)
n=B.a([new Y.fY(j,150,8,o),new Y.fY(B.a([A.oeU(i),A.oek(i,Math.max(220,n*7/12-42))],l),300,24,o)],l)}n=B.h(n,C.k,o,C.b,C.j,24,C.c)
break
default:n=o}k.push(n)
return B.h(k,C.k,o,C.b,C.j,24,C.c)},
$S:16}
A.lM5.prototype={
$0(){return this.a.a.c.k7(-1)},
$S:0}
A.lM6.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.cQ(p)
x=(p==null?$.cN():p).b.r
p=this.b
w=B.b6(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gS()
t=Bh.kG(r,w,v,u==null?C.y:u)
q=q.a.c
s=new D.e(q.b.b).pD(q.at,!0)
return B.d(t<=e.b?p:C.A.kj(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:102}
A.lLE.prototype={
$0(){return this.a.a.c.k7(1)},
$S:0}
A.lKZ.prototype={
$1(d){var x=this.a.a.c
x.dy.a1(0,this.b,d)
x.V()
return null},
$S:121}
A.lKY.prototype={
$1(d){return d.a[0].j(0,this.a)},
$S:95}
A.lSd.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aP(C.i.a3(d*60))},
$S:4}
A.lNd.prototype={
$0(){return A.lMg(this.a)},
$S:8}
A.lMC.prototype={
$1(d){return new A.aWL(this.a.a.c,this.b)},
$S:z+43}
A.lMB.prototype={
$1(d){var x=null
return B.a([E.z3(!1,B.d(new D.e(this.b.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),X.e4,!1,x,new A.lMs(this.a,d))],y.p)},
$S:197}
A.lMs.prototype={
$0(){var x=this.a.gbe()
x=x==null?null:x.a.c.oZ(x.gc9())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lNn.prototype={
$0(){return A.lQX(this.a)},
$S:8}
A.lRt.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.DT(B.d(new D.e(w).i("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,B.a([E.a6O(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lRn(d)),E.z3(!1,B.d(new D.e(w).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lR5(d))],y.p),x,x)},
$S:z+1}
A.lRn.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.lR5.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.lKQ.prototype={
$0(){return this.boC()},
boC(){var x=0,w=B.ah(y.H),v=this,u,t,s,r,q,p,o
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
return B.a9(A.mzA(new A.lKI(p,u,r),new A.lKJ(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.lKJ.prototype={
$1(d){var x=this,w=x.f
return new A.aY3(x.b,x.c,x.d,x.e,new A.lKw(x.a,w),null,w.l("aY3<0>"))},
$S(){return this.f.l("aY3<0>(c)")}}
A.lKw.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lKI.prototype={
$1(d){var x=null
return B.a([E.z3(!1,B.d(new D.e(this.b.a.c.b.b).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lKi(this.a,d))],y.p)},
$S(){return this.c.l("U<b>(~([0?]))")}}
A.lKi.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lPY.prototype={
$1(d){var x=this.a
new A.lNV(x,d).$0()
x.V()
return null},
$S:z+44}
A.lNV.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lPZ.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).i("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).tp(d)},
$S:4}
A.lQ_.prototype={
$1(d){var x=this.a
new A.lNU(x,d).$0()
x.V()
return null},
$S:10}
A.lNU.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lQ1.prototype={
$1(d){return d.c},
$S:z+45}
A.lQ2.prototype={
$1(d){var x=this.a
new A.lNS(x,d).$0()
x.V()
return null},
$S:z+46}
A.lNS.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lQ3.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).i("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).i(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:314}
A.lQ4.prototype={
$1(d){var x=this.a
new A.lNR(x,d).$0()
x.V()
return null},
$S:3}
A.lNR.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lQ5.prototype={
$1(d){var x=this.a
new A.lNQ(x,d).$0()
x.V()
return null},
$S:10}
A.lNQ.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.lQ6.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=G.C(B.a([G.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),G.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.X(u,C.a2,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:48}
A.jRr.prototype={
$1(d){var x=this.a
x.n(new A.jRi(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jRi.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iXm.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc9(),p=q.f?q.ju(r):C.dH,o=r.i("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qe(q.a,q.b),m=B.V(2020,1,1,0,0,0,0),l=B.V(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.o0q($.ds(),p.v(0,"start"),m,o,l,q.gqb(),n),E.Uk(B.a([new A.c0F(r,r.i("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iWS(t),u)],k),u)],k)
x=p.v(0,"end")
if(x!=null)k.push(A.o0t(x))
o=r.i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.C)
for(m=y.Y,w=0;w<3;++w){v=F.bi[w]
n.push(new E.z5(v.a,new B.M(D.az(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.fG5(n,o,new A.iWT(t),q,y.N))
s=r.i("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.i("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.a6V(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,u,s,u,5,2,!1,new A.iWU(t),u,u,u,u,u))
return B.h(k,C.k,u,C.b,C.f,16,C.c)},
$S:58}
A.iWS.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWn(x,d).$0()
w.V()
return null},
$S:2}
A.iWn.prototype={
$0(){return this.a.gc9().c=this.b},
$S:0}
A.iWT.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWm(x,d).$0()
w.V()
return null},
$S:1}
A.iWm.prototype={
$0(){return this.a.gc9().d=this.b},
$S:0}
A.iWU.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWl(x,d).$0()
w.V()
return null},
$S:1}
A.iWl.prototype={
$0(){return this.a.gc9().e=this.b},
$S:0}
A.m89.prototype={
$0(){return new H.a4(new A.m75(this.a),null)},
$S:z+6}
A.m75.prototype={
$2(b1,b2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=null,b0=B.S(b1,C.z)
b0=b0==null?a9:b0.gS()
x=(b0==null?C.y:b0).Z(1)
b0=this.a
w=b0.a.c.gnQ()
v=w.length===0?a9:B.fJ(E.o0D(new A.m5W(b0),w,b0.a.c.gqy(),new A.m5Y(b0),y.G),M.hD,a9,a9)
u=new D.e(b0.a.c.b.b).i("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
t=y.p
s=B.a([],t)
if(w.length===0)s.push(new H.cm(E.w0(!0,!1,a9,1,a9,a9,!1,a9,a9,a9,a9,B.d(new D.e(b0.a.c.b.b).i("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9,a9,a9),M.hD))
r=b0.a.c.b.b
q=B.d(new D.e(r).i("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
r=w.length===0?a9:new D.e(r).oK(new B.aX(w,new A.m5Z(),B.aN(w).l("aX<1>")).gag(0),w.length)
r=r==null?a9:B.d(r,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
s.push(E.w0(!0,!1,K.ftt,1,a9,new A.m6_(b0),!1,a9,a9,a9,r,q,a9,a9,a9))
p=new A.Xr(u,s,v,B3.kG)
o=b0.a.c.gop()
v=new D.e(b0.a.c.b.b).i("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
s=B.a([],t)
if(o.length===0)s.push(E.w0(!0,!1,a9,1,a9,a9,!1,a9,a9,a9,a9,B.d(new D.e(b0.a.c.b.b).i("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9,a9,a9))
for(u=H.a0(o,0,y._),r=J.Q(u.a),u=u.b,q=new H.a1(r,u),n=y.w,m=y.O;q.B();){l=q.c
l=l>=0?new B.v(u+l,r.gG()):B.N(B.a_())
k=l.b
j=k.a
i=j[4]
h=b0.a.c.b.b
g=D.az(j[3],h)
h=new D.e(h).oc(k)
f=b0.c
f.toString
f=B.X(f,C.z,n)
f=f==null?a9:f.w
f=f==null?a9:f.gS()
if((f==null?C.y:f).Z(1)>=1.5)f="\n"
else f=b0.a.c.b.b===F.ab?"\u060c ":" \xb7 "
s.push(new E.PF(new B.M(g,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9,new B.M(h+f+b0.a.c.bR(j[4]),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new A.Rs(new A.bpb(i,a9),new H.aB("today-blocks-lead-"+l.a,m)),a9,a9,a9,a9,!1,a9,!1,!0,2,a9,a9,a9))}s.push(E.w0(!0,!1,K.ftE,1,a9,new A.m60(b0),!1,a9,a9,a9,a9,B.d(new D.e(b0.a.c.b.b).i("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9,a9,a9))
e=new A.Xr(v,s,a9,A4.nN)
d=b0.a.c.gn8()
v=new D.e(b0.a.c.b.b).i("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
u=B.a([],t)
if(d.length===0)u.push(E.w0(!0,!1,a9,1,a9,a9,!1,a9,a9,a9,a9,B.d(new D.e(b0.a.c.b.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9,a9,a9))
for(s=d.length,a0=0;a0<d.length;d.length===s||(0,B.F)(d),++a0){a1=d[a0]
r=b0.a.c.b.b
q=D.az(a1.b,r)
r=new D.e(r).gcv()[B.b9(a1.f)-1]
l=b0.c
l.toString
l=B.X(l,C.z,n)
l=l==null?a9:l.w
l=l==null?a9:l.gS()
if((l==null?C.y:l).Z(1)>=1.5)l="\n"
else l=b0.a.c.b.b===F.ab?"\u060c ":" \xb7 "
u.push(new E.PF(new B.M(q,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9,new B.M(r+l+b0.a.c.bR(a1.d),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new A.Rs(Ao.CB,new H.aB("today-later-lead-"+a1.a,m)),a9,a9,a9,new A.m61(b0,a1),!1,a9,!1,!0,2,a9,a9,a9))}a2=new A.Xr(v,u,a9,A4.nP)
v=new D.e(b0.a.c.b.b).i("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
u=B.a([],t)
for(a0=0;a0<5;++a0){a3=F.bb[a0]
s=a3.a
r=b0.a.c
q=r.b.b
n=a3.b
l=D.az(n,q)
q=D.az(n,q)
a4=r.jx(s)
A:{if(a4!=null){r=b0.a.c.b.b
r=D.az(a4.b,r)
break A}r=new D.e(b0.a.c.b.b).i("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}u.push(new E.PF(new B.M(q,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9,new B.M(r,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.a5(!0,new E.a_N(2,l,36,a9,new H.aB("today-team-lead-"+s,m)),a9),a9,a9,a9,a9,!1,a9,!1,!0,1,a9,a9,a9))}a5=new A.Xr(v,u,a9,A4.l8)
v=b0.c
v.toString
v=B.S(v,C.z)
v=v==null?a9:v.gS()
v=(v==null?C.y:v).Z(1)
u=b0.a.c.hZ(F.ec)
a6=N.i_(new A.m62(b0,v>=1.6),b0.a.c.a.f.$0(),u,y.k)
u=new A.m7y()
a7=new H.cm(A.p5v(b0),b0.w)
a8=new H.cm(A.p5R(b0),b0.y)
v=b0.a.c.b.b
s=$.ds()
r=new D.e(v).gcv()[B.b9(s)-1]
q=v===F.ab?"\u060c ":" \xb7 "
s=new D.e(v).fO(s)
v=b0.c
v.toString
v=E.cQ(v)
if(v==null)v=$.cN()
v=B.d((r+q+s).toUpperCase(),a9,a9,a9,a9,a9,a9,a9,a9,a9,v.b.w,a9,a9,a9,a9,a9)
s=new D.e(b0.a.c.b.b).i("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=b0.c
q.toString
q=E.cQ(q)
v=B.a([B.h(B.a([v,B.J(a9,a9,a9,B.d(s,a9,a9,a9,a9,a9,a9,a9,a9,a9,(q==null?$.cN():q).b.b,a9,a9,a9,a9,a9),!1,a9,a9,a9,a9,a9,!1,a9,!1,a9,a9,!0,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,C.o,a9)],t),C.v,a9,C.b,C.j,4,C.c)],t)
if(b2.b>=590*x)C.d.D(v,B.a([Z.ms(a9,B.a([new Z.fM(a9,a9,B.a([a7,C.ai,a8],t))],y.T),A3.oN,T.dO,T.he),A.p4L(b0,p,a5,w.length!==0),G.C(B.a([G.R(u.$1(B.a([e,a2],t)),1),G.R(a6,1)],t),C.v,a9,C.b,C.j,24,a9,a9)],t))
else C.d.D(v,B.a([a7,a8,B.fJ(p,b0.x,a9,a9),e,a5,a6,a2],t))
return u.$1(v)},
$S:9}
A.m5Y.prototype={
$1(d){return D.az(d.b,this.a.a.c.b.b)},
$S:z+47}
A.m5W.prototype={
$2(d,e){return A.p58(this.a,e)},
$S:z+48}
A.m5Z.prototype={
$1(d){return d.y},
$S:z+2}
A.m6_.prototype={
$0(){return this.a.bq(F.d_)},
$S:0}
A.m60.prototype={
$0(){return this.a.bq(F.fq)},
$S:0}
A.m61.prototype={
$0(){return this.a.d3(this.b)},
$S:0}
A.m62.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=this.a,l=new D.e(m.a.c.b.b).i("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),k=B.a([],y.p)
if(J.fi(m.a.c.as.a[0]))k.push(E.w0(!0,!1,n,1,n,n,!1,n,n,n,n,B.d(new D.e(m.a.c.b.b).i("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,n,n))
else{x=B.a([],y.K)
for(w=J.Q(m.a.c.as.a[0]),v=this.b,u=e.b;w.B();){t=w.gG()
s=m.a.c
r=s.b.b
q=t.a
s=new D.e(r).ln(t,s.bS(q[3]))
if(v)r=n
else{r=m.a.c.b.b
p=q[0]
u.toString
p=new B.M(new D.e(r).mQ(p,u),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=p}p=m.a
if(v){p=p.c.b.b
o=D.az(q[4],p)
q=q[0]
u.toString
q=o+"\n"+new D.e(p).mQ(q,u)}else{p=p.c.b.b
p=D.az(q[4],p)
q=p}x.push(new E.a6X(new B.M(s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new B.M(q,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),r))}k.push(new B.n(I.b1,new E.bK0(x,Bm.l6),n))}return new A.Xr(l,k,n,n)},
$S:z+49}
A.m7y.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:63}
A.lZi.prototype={
$3$level(d,e,f){var x=f?T.he:T.nq
return Z.ms(null,B.a([new Z.fM(null,null,B.a([d,C.ai,e],y.p))],y.T),A3.oN,T.dO,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:187}
A.m0r.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.m15.prototype={
$0(){var x=0,w=B.ah(y.H),v=this,u,t,s,r
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.a9(E.bvH(new A.m1H(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oq(u)
t.as=s.gfv()
t.V()}return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.m1H.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a,l=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),k=o.b,j=B.a([E.a6O(B.d(new D.e(k.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,new A.m1t(d))],y.p),i=k.a.c.b.b,h=new D.e(i).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
i=B.d(new D.e(i).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
x=o.c
w=C.i.F(x,1,1.6)
x=x>1.4?3:5
v=B.a([],y.c)
for(u=o.d,t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.F)(u),++r){q=u[r]
p=k.a.c
v.push(new S.c0(D.az(q.b,p.b.b),n,n,n,n,B.a([p.bR(q.d)],s),n,!0,q.a))}return new E.DT(l,B.J(n,n,n,new A.cPW(v,new A.m1u(d),h,i,!0,52*w*x,n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),j,n,n)},
$S:z+1}
A.m1t.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.m1u.prototype={
$1(d){var x=B.fQ(d.x)
B.ay(this.a,!1).aI(x)
return null},
$S:z+50}
A.m_V.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ae:d.dJ(s.a)
x=new D.e(t).oC(s)
u=new D.e(u.a.c.b.b).pj(x)
t=w.e
t=w.d?t.cx:t.ch
return new B.ht(B.J(v,v,v,AQ.cL(C.C,B.d(x,M.jz,v,v,v,v,v,v,v,v,w.c.b.vK(t,Ay.a7,44,1.1),v,C.U,v,v,v),Ac.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:98}
A.m0s.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=D.az(x.c.b,v)}else v=new D.e(v.c.b.b).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,M.jy,w,w,w,w,w,w,w,w,x.d.d.u(e),w,w,w,w,w)},
$S:337}
A.m0t.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.a.c,s=e.b
s.toString
x=t.qq(s)
A:{if(x!=null){t=x.b
s=x.a
w=C.i.F(t/s,0,1)
u=u.a.c.b.b
s=new B.n(AY.dE,B.h(B.a([E.o0B(new D.e(u).i("Time against estimate","\u0627\u0644\u0648\u0642\u062a \u0645\u0642\u0627\u0628\u0644 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u306b\u5bfe\u3059\u308b\u6642\u9593","Zeit gegen\xfcber Sch\xe4tzung"),w),B.d(new D.e(u).pG(t,s),v,v,v,v,v,v,v,v,v,this.b.f,v,v,v,v,v)],y.p),C.k,v,C.b,C.j,6,C.c),v)
u=s
break A}u=C.ai
break A}return u},
$S:118}
A.m0u.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:89}
A.m0v.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.z3(!1,B.d(new D.e(r).i("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),As.Gr,!1,Af.i1,s.goV())
s=u.b.length===0
x=s?t:u.c
w=E.k1(B.d(new D.e(r).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.Go,!1,Af.im,x)
if(u.d)v=Ae.tT(q,t,t,8,w,4)
else{s=s?t:u.c
v=E.z3(!1,B.d(new D.e(r).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.Gn,!1,t,s)}s=e.d<1/0?C.aa:C.R
return B.h(B.a([new G.at(1,s,u.e,t),v],y.p),C.k,t,C.cF,C.f,12,C.c)},
$S:16}
A.m3F.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Open tasks",l="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",k="Offene Aufgaben",j="Hours this week",i="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",h="Stunden diese Woche",g=B.S(d,C.z)
g=g==null?n:g.gS()
x=(g==null?C.y:g).Z(1)
w=e.b/x
g=this.a
v=g.a.c
u=new D.e(v.b.b).cR(v.gjg().length)
t=new D.e(g.a.c.b.b).aP(this.b)
v=g.a.c.b.b
s=B.d(new D.e(v).i(m,l,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=B.d(u,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
q=A.o0y(A5.vr,Am.ws,s,new A.m3u(g),new D.e(v).i(m,l,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",k)+", "+u,r)
r=B.d(new D.e(v).i(j,i,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",h),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
s=B.d(t,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
p=A.o0y(A6.vp,Am.wt,r,new A.m3v(g),new D.e(v).i(j,i,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",h)+", "+t,s)
o=new A.dJ8(new D.e(v),this.c,w<260,n)
v=y.p
s=B.a([],v)
if(x>=1.5&&w<300)s.push(B.h(B.a([q,p],v),C.k,n,C.b,C.j,4,C.c))
else s.push(new AL.eh(G.C(B.a([G.R(q,1),G.R(p,1)],v),C.k,n,C.b,C.j,4,n,n),n))
if(e.d<1/0)s.push(G.R(o,1))
else s.push(new B.u(n,136*C.i.F(x,1,1.5),o,n))
return B.h(s,C.k,n,C.b,C.j,12,C.c)},
$S:16}
A.m3u.prototype={
$0(){return this.a.bq(F.d_)},
$S:0}
A.m3v.prototype={
$0(){return this.a.bq(F.fq)},
$S:0}
A.lZE.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.lZD.prototype={
$2(d,e){var x=null
return B.aa(x,x,!1,x,new A.cnH(e,d,x),Aa.ye,!1)},
$S:521}
A.jYf.prototype={
$1(d){return d.a===this.a.c},
$S:114}
A.jrX.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.iEt.prototype={
$2(d,e){var x,w=this,v=null,u=w.b,t=Ad.e_(u.go,-1,C.N,1),s=w.a.c
if(s<=0)s=Bp.or
else{x=e.d
x=new B.fm(C.nU,v,C.ar,new B.u(14,C.i.F(x*s,14,x),B.h(B.a([G.R(new B.aC(w.c,!0,v,v),1),new B.u(v,3,new B.aC(w.d,!0,v,v),v)],y.p),C.k,v,C.b,C.j,0,C.c),v),v)
s=x}return new B.aj(new B.am(u.d,v,t,C.nU,v,v,v,C.V),C.S,new B.a7(Av.bf,v,v,s,v),v)},
$S:246}
A.mob.prototype={
$1(d){return new E.a6Y(d,null)},
$S:z+53}
A.mnU.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.DT(B.d(new D.e(w).i("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(w).i("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.a([E.a6O(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.mn0(d)),E.k1(B.d(new D.e(w).i("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.mn1(d)),E.z3(!1,B.d(new D.e(w).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.mn2(d))],y.p),x,x)},
$S:z+1}
A.mn0.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.mn1.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.mn2.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.moB.prototype={
$0(){return this.a.bq(this.b)},
$S:0}
A.mmv.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Add entry",g="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",f="\u8a18\u9332\u3092\u8ffd\u52a0",e="Eintrag hinzuf\xfcgen",d="maya",a0="Fieldwork Studio",a1=this.a,a2=a1.a.c
if(!a2.f){x=B.aS(AB.aCq,i,i,i,i,i,i,i,i,i,i,i,i,i)
a2=a2.b.b
w=B.d(new D.e(a2).i("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return A.axR(E.bJX(E.z3(!1,B.d(new D.e(a2).i("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i,new A.mlw(a1)),x,i,L.dJe,w),i,!1,1040,!0,i)}a2=B.a([],y.D)
for(x=H.a0(B.a([new B.v(a1.w,P.aG),new B.v(a1.x,P.bt),new B.v(a1.y,P.bt),new B.v(a1.z,P.aG)],y.U),0,y.a6),w=J.Q(x.a),x=x.b,v=new H.a1(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gG()):B.N(B.a_())
t=u.a
s=u.b
u=a1.a.c.b.b
a2.push(new E.a7_(s.a,new D.e(u).gkx()[t].a,new B.M(new D.e(u).gkx()[t].b,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),s.b))}x=a1.a.c
w=x.cy
v=B.a([],y.e)
for(r=0;r<4;++r){u=F.bJ[r].a
q=Ar.rJ[u]
p=new D.e(a1.a.c.b.b)
v.push(new E.a_P(new B.c4(q,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.M([p.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)))}u=a1.a.c
q=u.r
p=u.ax
o=u.b.b
n=new D.e(o).i(h,g,f,e)
m=new D.e(o).i(h,g,f,e)
n=E.Up(E.z4(!0,X.e4,i,A.lN1(a1),m,i),n)
m=A.lN1(a1)
m=E.z3(!1,B.d(new D.e(o).i(h,g,f,e),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),X.e4,!1,i,m)
u=u.bS(d)
o=B.d(a1.a.c.bS(d),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
l=a1.a.c
k=l.b.b
j=B.d(new D.e(k).i(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
o=E.Uk(B.a([E.w0(!0,!1,new B.a5(!0,new E.a_N(2,u,36,i,i),i),1,i,new A.mlx(a1),!1,new D.e(k).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")+", "+l.bS(d),!1,i,j,o,i,i,i)],y.p),i)
switch(a1.a.c.r.a){case 0:u=A.p67(a1)
break
case 1:u=A.p2x(a1)
break
case 2:u=A.p3u(a1)
break
case 3:u=A.p3g(a1)
break
default:u=i}return E.o0O(new E.b8N(v,q.a,new A.mly(a1),new N.jG(u,i),i,!1,K.fw4,n,m,o,p==null,i),x.gqe(),w,a2)},
$S:142}
A.mlw.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fh(F.bl)
return null},
$S:0}
A.mly.prototype={
$1(d){return this.a.bq(F.bJ[d])},
$S:2}
A.mlx.prototype={
$0(){return this.a.bq(F.mJ)},
$S:0}
A.l_K.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfC().b,u=new A.l_L(w),t=new A.l_M(v),s=t.$1(C.ag),r=t.$1(C.J),q=x
switch(v.a.a){case 0:break
case 1:q=C.ag
break
case 2:q=C.J
break}return E.o0g(q,new A.l_H(w,v),r,!1,x,new B.m8(v.b.b,x,x),K.dWE,x,new A.l_I(u),new A.l_J(u),M.hU,s,"Stint")},
$S:z+54}
A.l_L.prototype={
$1(d){var x=this.a
return new A.cq1(x.gfC(),x.e)},
$S:7}
A.l_M.prototype={
$1(d){var x=this.a,w=E.oxo(x.r,x.f,d)
if(x.c){x=w.b
return E.Fg(w.ax,w.fx,w.R8,w.w,w.p1,w.y2,w.as,w.p3,w.bc,w.p4,w.ck,w.c0,w.a,w.y1,w.x2,Ap.ik,w.go,w.ah,w.x1,w.cD,w.to,w.Q,w.r,w.y,w.ch,w.U,w.dx,w.f,w.k1,w.fr,w.c3,w.xr,w.cy,w.at,w.z,w.c6,w.fy,w.L,w.bh,w.aF,w.c7,w.e,w.k4,w.cN,w.bE,w.aJ,w.cn,w.bn,w.cx,w.d,w.cA,w.rx,w.k3,w.RG,w.bf,w.ry,w.b8,w.b3,w.bm,w.cK,w.p2,w.k2,w.x,w.ay,w.CW,x,w.am,w.id,w.db,w.Y,w.ok,w.aC,w.dy,w.bN)}return w},
$S:z+55}
A.l_I.prototype={
$1(d){return B.a([A.nJQ(this.a)],y.f)},
$S:159}
A.l_J.prototype={
$1(d){return A.nJQ(this.a)},
$S:108}
A.l_H.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.X(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.y}else q=new B.c6(q)
q=r.pe(!0,q)
r=this.a
x=B.aA(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a1(0,new B.cI(C.cV,!u,!1,!1,u,C.aP),new A.l_F(r))}e.toString
return new N.hE(s,B.hI(Bu.E9(new B7.hv(x,e,t),new A.l_G(r)),q),t)},
$S:z+37}
A.l_G.prototype={
$0(){var x=this.a.e.gbe()
return x==null?null:x.ii()},
$S:0}
A.l_F.prototype={
$0(){var x=this.a.e.gbe()
return x==null?null:x.ht()},
$S:0}
A.mAZ.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:134}
A.jrY.prototype={
$1(d){return d.gff()===this.a.gff()},
$S:329};(function installTearOffs(){var x=a._instance_0u,w=a.installInstanceTearOff,v=a._instance_1u
var u
x(u=A.c3J.prototype,"giC","ci",4)
w(u,"gkB",0,0,null,["$1","$0"],["di","kC"],9,0,0)
v(u,"gcnx","cny",14)
v(u=A.buB.prototype,"gkb","d3",51)
x(u,"gir","ht",3)
x(u,"giy","ek",4)
x(u,"glf","ii",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.i,[A.cQ8,A.cQC,A.cPW,A.cQ0,A.c0F,A.bu3,A.Rs,A.bpb,A.c9P,A.Xr,A.dJ8,A.dux,A.ehl])
x(B.dc,[A.fEK,A.iOF,A.iOG,A.iLW,A.iOc,A.iPQ,A.iPR,A.iPl,A.iPm,A.iPS,A.iPT,A.iPU,A.iPW,A.iPY,A.iPZ,A.ip4,A.ioX,A.ioR,A.ioS,A.me2,A.ks2,A.lFT,A.lFS,A.lFJ,A.lEl,A.lEk,A.lEi,A.lEj,A.lA5,A.lCq,A.lB5,A.lCr,A.lCs,A.lCt,A.lB3,A.lCv,A.lB2,A.lCw,A.lB1,A.lCx,A.lB0,A.lnO,A.lne,A.lzw,A.lDi,A.lwT,A.lsr,A.lqO,A.lss,A.lqN,A.lst,A.lqM,A.lsu,A.lqL,A.lsv,A.lqK,A.lsw,A.lqJ,A.lsy,A.lqI,A.lvw,A.luW,A.lvO,A.luE,A.mAa,A.mA9,A.mAb,A.mzG,A.lKZ,A.lKY,A.lSd,A.lMC,A.lMB,A.lRt,A.lKJ,A.lKw,A.lKI,A.lPY,A.lPZ,A.lQ_,A.lQ1,A.lQ2,A.lQ3,A.lQ4,A.lQ5,A.jRr,A.iWS,A.iWT,A.iWU,A.m5Y,A.m5Z,A.m7y,A.lZi,A.m0r,A.m1H,A.m1u,A.m_V,A.m0s,A.jYf,A.mob,A.mnU,A.mly,A.l_L,A.l_M,A.l_I,A.l_J,A.mAZ,A.jrY])
x(B.dW,[A.fGp,A.iNl,A.iNm,A.iLL,A.iO6,A.iPP,A.iPV,A.ip1,A.ioW,A.ioM,A.ioK,A.ioL,A.mfF,A.mg_,A.lyr,A.lxX,A.lB4,A.lCy,A.loR,A.loS,A.loA,A.loU,A.lnf,A.ln5,A.lng,A.lnh,A.lzP,A.lzD,A.lz4,A.lzd,A.ly5,A.luv,A.lv4,A.lv5,A.mzH,A.lS6,A.lM5,A.lLE,A.lNd,A.lMs,A.lNn,A.lRn,A.lR5,A.lKQ,A.lKi,A.lNV,A.lNU,A.lNS,A.lNR,A.lNQ,A.jRi,A.iWn,A.iWm,A.iWl,A.m89,A.m6_,A.m60,A.m61,A.m15,A.m1t,A.m3u,A.m3v,A.lZE,A.mn0,A.mn1,A.mn2,A.moB,A.mlw,A.mlx,A.l_G,A.l_F])
w(A.b8M,B.aI)
x(B.hW,[A.dzA,A.cnH])
x(B.k,[A.c3q,A.aZF,A.aY3,A.aWL,A.bUG,A.cq1])
x(B.m,[A.c3J,A.es8,A.ccR,A.c3Y,A.buB,A.ehg])
x(B.dX,[A.iMB,A.iMC,A.iLX,A.iUp,A.iTL,A.iQ0,A.iQ_,A.ioY,A.mfi,A.meC,A.me1,A.me3,A.lFu,A.lFf,A.lEg,A.lDO,A.lCz,A.lB_,A.lnX,A.lnT,A.loQ,A.lpM,A.lDD,A.lwj,A.lwk,A.lwa,A.ltJ,A.lv3,A.msf,A.lRO,A.lM6,A.lQ6,A.iXm,A.m75,A.m5W,A.m62,A.m0t,A.m0u,A.m0v,A.m3F,A.lZD,A.jrX,A.iEt,A.mmv,A.l_K,A.l_H])
w(A.dJ9,B.e1)
w(A.ehh,E.M8)})()
B.cF(b.typeUniverse,JSON.parse('{"cQ8":{"i":[],"b":[]},"cQC":{"i":[],"b":[]},"cPW":{"i":[],"b":[]},"b8M":{"aI":[],"aO":[],"b":[]},"cQ0":{"i":[],"b":[]},"dzA":{"Y":[]},"c3q":{"k":[],"b":[]},"aZF":{"k":[],"b":[]},"bu3":{"i":[],"b":[]},"aY3":{"k":[],"b":[]},"aWL":{"k":[],"b":[]},"c3Y":{"m":["aWL"]},"Xr":{"i":[],"b":[]},"buB":{"m":["cq1"]},"bUG":{"k":[],"b":[]},"cq1":{"k":[],"b":[]},"c3J":{"m":["c3q"]},"c0F":{"i":[],"b":[]},"es8":{"m":["aZF"]},"ccR":{"m":["aY3<1>"]},"Rs":{"i":[],"b":[]},"bpb":{"i":[],"b":[]},"c9P":{"i":[],"b":[]},"cnH":{"Y":[]},"dJ8":{"i":[],"b":[]},"dux":{"i":[],"b":[]},"ehl":{"i":[],"b":[]},"ehg":{"m":["bUG"]},"dJ9":{"e1":["M8"],"e1.T":"M8"},"ehh":{"M8":[]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eY"),k:x("aZ"),I:x("e8"),J:x("o<fN>"),V:x("o<cj>"),Z:x("o<f>"),R:x("o<fy>"),i:x("o<M6>"),a:x("o<Ui>"),e:x("o<a_P>"),u:x("o<qA<er>>"),d:x("o<qA<ep>>"),x:x("o<qA<v2>>"),o:x("o<qA<xI>>"),C:x("o<z5<l>>"),F:x("o<z5<e2>>"),P:x("o<z5<e0>>"),g:x("o<a_T>"),K:x("o<a6X>"),D:x("o<a7_>"),B:x("o<dA>"),v:x("o<eA>"),c:x("o<c0>"),r:x("o<cY>"),Q:x("o<eo>"),U:x("o<+(dR<m<k>>,jF)>"),b:x("o<+term,value(b,b)>"),f:x("o<da<@>>"),s:x("o<l>"),T:x("o<fM>"),p:x("o<b>"),j:x("o<t>"),L:x("o<bj?>"),aa:x("qA<er>"),ao:x("qA<ep>"),bI:x("qA<v2>"),aZ:x("qA<xI>"),Y:x("z5<l>"),q:x("z5<e2>"),bB:x("z5<e0>"),n:x("dA"),bs:x("aq<fr>"),z:x("aq<m<k>>"),c1:x("aq<c3Y>"),t:x("aq<buB>"),w:x("eZ"),W:x("er"),E:x("cY"),aP:x("eB"),a6:x("+(dR<m<k>>,jF)"),_:x("+date,end,id,note,project,start(aZ,x,l,+(l,l,l,l),l,x)"),cl:x("hd"),aV:x("ef"),N:x("l"),bG:x("hl<M8>"),G:x("by"),b9:x("ep"),cL:x("e2"),A:x("e0"),m:x("v2"),aG:x("xI"),aF:x("lX<l>"),O:x("aB<l>"),cb:x("aB<l?>"),l:x("b"),as:x("aE<D?>"),aX:x("aE<aH?>"),y:x("y"),bk:x("t"),S:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
K.dJ6=new E.b8R(null,56,12,null)
K.dJq=new E.Ma(null,!0,null,null,null,null,C.G,null,!0,null)
K.bkf=new A.dJ9()
K.dWE=x([K.bkf],B.L("o<e1<@>>"))
K.ftt=new A.Rs(A5.vr,B4.p5)
K.ftE=new A.Rs(A6.vp,null)
K.ftH=new A.c9P(!0,8,AZ.l7)
K.fw4=new A.ehl(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pIk","oCK",()=>{var w,v,u,t,s=B.a([],B.L("o<p0>"))
for(w=$.nPT(),v=w.length,u=0;u<w.length;w.length===v||(0,B.F)(w),++u){t=w[u]
s.push(N.wB(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["JEj6pEWwJoRbcekH5HR1wRfIiYs="]=a.current})($__dart_deferred_initializers__);