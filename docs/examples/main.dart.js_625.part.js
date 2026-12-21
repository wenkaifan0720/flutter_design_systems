((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,R,H,S,T,Ag,Ah,Ai,Aj,V,U,Z,Ak,Al,A3,Am,D,An,Ao,Ap,L,M,Aq,A4,Ar,A5,F,As,At,A_,W,Au,P,A6,Av,X,Aw,Ax,Ay,Q,Az,A7,A8,AA,AB,AC,AD,AE,A9,Aa,AF,Ab,N,AG,AH,AI,AJ,Ac,Ad,Ae,AK,AL,A0,AM,AN,AO,AP,AQ,AR,A={
eHv(d,e,f){return new A.cxZ(d,f,e,null)},
cxZ:function cxZ(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
eHw:function eHw(d){this.a=d},
cyO:function cyO(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.r=f
_.w=g
_.x=h
_.y=i
_.a=j},
of7(d){var x,w,v,u,t,s=null,r=P.wG(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aP(q)
w=new D.e(d.a.c.b.b).n4(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aP(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=N.e_
break A}t=N.f3
break A}r=A.nw0(u,v?s:new D.e(d.a.c.b.b).i("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).i("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aP(o)
u=new D.e(d.a.c.b.b).n4(o)
return B.a([r,A.nw0(s,s,new D.e(d.a.c.b.b).qA(n),w,s,x,u)],y.eZ)},
oZq(d){var x,w,v,u=null,t=d.a.c.glz().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).i("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pS(x.gq8(),t)
x=A.nw0(u,u,new D.e(d.a.c.b.b).i("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
oeN(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=P.wE(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).i(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).i(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glt()
s=P.wF(s)
return B.h(B.a([E.bya(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),new E.by_(t.c,t.a,t.b,p,0,60,r,s,x)],y.p),C.k,x,C.b,C.j,12,C.c)},
oeu(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).i(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glz().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).i("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.ce(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.ca():m).b.f,w,w,w,w,w))}else{o=new D.e(n.c.b.b).i("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.ce(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.ca():m).b.f,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).i(v,u,t,s)
n=P.wC(n)
x=d.a.c
C.d.D(p,B.a([o,new E.by8(n,m,new A.ksd(d),new D.e(x.b.b).glt(),P.wD(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.bya(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),p],q),C.k,w,C.b,C.j,12,C.c)},
p2s(d){var x=null
return AO.w5(B.J(x,x,x,B.ug(C.m,x,d.e,C.e7,B.va(),new A.lG8(d),x,x,C.jn,!1,x,C.jx),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lG9(d),y.H)},
lqj(d){var x=0,w=B.ah(y.H)
var $async$lqj=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=2
return B.a9(d.bO(),$async$lqj)
case 2:if(f&&d.c!=null)d.a.c.po()
return B.af(null,w)}})
return B.ag($async$lqj,w)},
p1l(d){return new A.lxS(d)},
p1T(d){return new A.lyH(d)},
lAq(d,e){var x=0,w=B.ah(y.H),v,u
var $async$lAq=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:x=e===F.dD&&d.a.c.ax!=null?3:4
break
case 3:x=5
return B.a9(d.bO(),$async$lAq)
case 5:if(!g||d.c==null){x=1
break}d.a.c.cY(null)
case 4:u=d.a.c
u.y=e
u.V()
case 1:return B.af(v,w)}})
return B.ag($async$lAq,w)},
oht(d,e,f){var x,w,v,u,t=null,s="New task",r="\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629",q="Neue Aufgabe",p=d.a.c.gj6(),o=d.a.c,n=J.hq(o.as.a[6])&&o.c.gnB()
o=d.a.c
x=B.a([B.bO(0,A.p0K(d,f,e,p,n),0,0,0)],y.p)
if(!d.a.c.e){w=d.c
w.toString
w=B.X(w,C.a2,y.w).w.a.a
if(w>=1024)w=32
else w=w>=600?24:16
v=d.a.c.b.b
u=new D.e(v).i(s,r,"\u65b0\u3057\u3044\u30bf\u30b9\u30af",q)
v=B.d(new D.e(v).i(s,r,"\u65b0\u3057\u3044\u30bf\u30b9\u30af",q),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x.push(new B.dg(t,t,w,16,t,t,new E.bxY(A.p1l(d),A3.e4,u,v,t,t),t))}return E.nRm(new B.ac(C.M,t,C.a_,C.m,x,t),o.ge0())},
p0K(d,e,a0,a1,a2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g=d.a.c,f=g.c
g=d.cxd(new D.e(g.b.b).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),!0)
x=d.a.c.b.b
w=new D.e(x).i("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
v=new D.e(x).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
v=E.nRs(new D.e(x).i("Clear","\u0645\u0633\u062d","\u30af\u30ea\u30a2","Leeren"),d.f,w,h,new A.lpm(d),v)
w=A.p13(d,e)
x=d.a.c
u=x.e
x=x.b.b
t=y.p
x=B.a([w,E.kv(B.d(u?new D.e(x).i("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(x).i("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,new A.lpn(d))],t)
if(e){w=new D.e(d.a.c.b.b).i("View","\u0637\u0631\u064a\u0642\u0629 \u0627\u0644\u0639\u0631\u0636","\u8868\u793a","Ansicht")
u=B.a([],y.bU)
for(s=y.P,r=0;r<2;++r){q=M.jk[r]
p=new D.e(d.a.c.b.b)
u.push(new E.ET(q,new B.M([p.i("List","\u0642\u0627\u0626\u0645\u0629","\u30ea\u30b9\u30c8","Liste"),p.i("Table","\u062c\u062f\u0648\u0644","\u8868","Tabelle")][q.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),s))}s=d.a.c.y
x.push(E.eKw(A.p1T(d),u,w,s,y.aP))}x=B.a([v,G.bh(K.L,x,K.at,C.x,K.L,8,12,h)],t)
w=d.a.c
if(w.e){v=y.N
w=new D.e(w.b.b).oQ(U.fB(w.d,v).a.a)
u=d.c
u.toString
u=E.ce(u)
w=B.J(h,h,h,B.d(w,h,h,h,h,h,h,h,h,h,(u==null?$.ca():u).b.e,h,h,h,h,h),!1,h,h,h,h,h,!1,h,!1,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,!0,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,C.o,h)
u=d.a.c
s=u.b.b
u=E.eHP(B.d(new D.e(s).i("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,u.goP())
s=new D.e(s).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
p=B.a([],y.o)
for(o=A.ogu(d,U.fB(d.a.c.d,v)),n=y.am,r=0;r<3;++r){m=o[r].a
l=m[1]
k=m[2]
j=d.a.c
i=B.mz(v)
i.D(0,j.d)
m=new U.lX(i,n).gag(0)===0?h:m[3]
p.push(new E.L8(m,h,new B.c4(l,h,h,h,h,h,h,h,h,h,h,h,h,h),k,h))}x.push(G.bh(K.L,B.a([w,u,E.nvT(p,s)],t),K.ax,C.x,K.L,12,12,h))}if(f.giJ()>0){w=B.a([],t)
v=f.a
if(v!==F.fy)w.push(A.lqs(d,new D.e(d.a.c.b.b).tz(v),new A.lpo(d)))
for(v=f.d,v=v.gaM(v);v.B();){u=v.gG()
w.push(A.lqs(d,d.a.c.bR(u),new A.lpp(d,u)))}for(v=f.e,v=v.gaM(v);v.B();){u=v.gG()
w.push(A.lqs(d,d.a.c.bS(u),new A.lpq(d,u)))}for(v=f.f,v=v.gaM(v);v.B();){u=v.gG()
t=new D.e(d.a.c.b.b)
w.push(A.lqs(d,[t.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),t.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),t.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][u.a],new A.lpr(d,u)))}x.push(A9.hJ(w,K.at,C.x,8,8))}x.push(d.aFs(new A.lps(a1,a2,d,a0)))
if(!d.a.c.e)x.push(B1.b2O)
return A.b0O(B.h(x,C.k,I.fm3,C.b,C.j,12,C.c),h,g)},
lqs(d,e,f){var x=null,w=B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.nR4(B.aS(V.ee,x,x,x,x,x,x,x,x,x,x,x,x,x),w,new A.lqt(f),!0)},
ogO(d){return new A.lyo(d)},
ohh(d){var x
d.f.fP(K.dv)
x=d.a.c
new A.lA2().$1(x.c)
x.V()},
p1W(d,e){var x,w,v,u=null,t=e.a,s=y.N,r=B.bZ([t],s),q=d.a.c,p=e.b,o=B.d(D.az(p,q.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=q.bR(e.d)
x=d.a.c.b.b
w=x===F.ab?"\u060c ":" \xb7 "
x=B.d(q+w+new D.e(x).fO(e.f),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=d.a.c
if(q.e)q=U.fB(q.d,s).a.k(0,t)
else{q=q.ax
q=(q==null?u:q.c.a)===t}v=E.C7(u,24,new A.lAf(d,e),q,!1,u,x,o,u,u)
o=d.c
o.toString
o=E.ce(o)
q=o==null?$.ca():o
o=d.a.c
if(o.e)o=v
else{o=o.b.b
x=y._
x=new E.byg(v,B.a([new E.Oh(B.d(e.y?new D.e(o).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.lAg(d,r,e),B.aS(V.de,u,u,u,u,u,u,u,u,u,u,u,u,u),!1)],x),B.a([new E.Oh(B.d(new D.e(d.a.c.b.b).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.lAh(d,r),B.aS(Ab.nB,u,u,u,u,u,u,u,u,u,u,u,u,u),!0)],x),new H.aB(t,y.O))
o=x}o=B.a([G.R(o,1)],y.p)
x=d.a.c
if(x.e){t=U.fB(x.d,s).a.k(0,t)
o.push(new B.n(C.bF,E.nvV(new A.lAi(d,e),D.az(p,d.a.c.b.b),t),u))}else{s=x.b.b
p=new D.e(s).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
o.push(A.p0L(d,r,p+(s===F.ab?"\u060c ":" \xb7 ")+t))}return new B.aC(q.a.c,!0,G.C(o,C.h,u,C.b,C.j,0,u,u),u)},
bsX(d,e,f){var x=0,w=B.ah(y.H),v,u,t
var $async$bsX=B.ai(function(g,h){if(g===1)return B.ae(h,w)
for(;;)switch(x){case 0:u=d.a.c.ax
t=e.k(0,u==null?null:u.c.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.a9(d.bO(),$async$bsX)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.af(v,w)}})
return B.ag($async$bsX,w)},
oh5(d,e){return A.bsX(d,e,new A.lzM(d,e))},
ogu(d,e){var x,w,v,u=e.gfd(e)&&J.mI(d.a.c.as.a[6],new A.lq_(e)).cM(0,new A.lq0()),t=d.a
if(u){x=t.c
w=new D.e(x.b.b).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=t.c
w=new D.e(x.b.b).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}t.toString
w=w.b.b
return B.a([new B.bq5([!1,V.de,x,new A.lq1(d,e,u)]),new B.bq5([!1,B_.vm,new D.e(w).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.lq2(d,e)]),new B.bq5([!0,Ab.nB,new D.e(w).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.lq3(d,e)])],y.q)},
emZ(d,e){var x=0,w=B.ah(y.H),v,u,t,s,r,q,p
var $async$emZ=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:p=d.c
p.toString
v=d.a.c.b.b
u=new D.e(v).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
v=new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen")
t=B.a([],y.d)
for(s=y.Z,r=0;r<3;++r){q=F.bi[r]
t.push(new E.Sq(new B.M(D.az(q.b,d.a.c.b.b),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),q.a,s))}x=2
return B.a9(E.owY(t,v,p,u,y.N),$async$emZ)
case 2:q=g
x=q!=null&&d.c!=null?3:4
break
case 3:x=5
return B.a9(A.bsX(d,e,new A.lzp(d,e,q)),$async$emZ)
case 5:case 4:return B.af(null,w)}})
return B.ag($async$emZ,w)},
p0L(d,e,f){var x,w,v,u,t,s,r=null,q=B.a([],y.V)
for(x=A.ogu(d,e),w=0;w<3;++w){v=x[w].a
u=v[2]
t=v[1]
s=v[0]
q.push(new E.Dm(new B.M(u,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),v[3],new B.c4(t,r,r,r,r,r,r,r,r,r,r,r,r,r),s))}return E.nRd(!0,new A.lpt(f),q,f)},
p13(d,e){var x=d.a.c,w=new A.lwP(x.c,d)
if(!e)return w.$1(A.p1I(d))
return E.nRk(new A.lwB(w),new A.lwC(d),new D.e(x.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),520)},
ogB(d,e,f,g){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Assignee",k="Zust\xe4ndig",j="Labels",i=new D.e(d.a.c.b.b).i("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status"),h=B.a([],y.dM)
for(x=y.m,w=0;w<3;++w){v=F.h5[w]
u=new D.e(d.a.c.b.b)
h.push(new E.qV(v,new B.M([u.i("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),u.i("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),u.i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][v.a],m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),x))}i=E.b0Q(m,h,i,new A.lu0(f),e.a,y.A)
h=new D.e(d.a.c.b.b).i("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
x=B.a([],y.gg)
for(u=y.e,w=0;w<3;++w){v=M.hm[w]
t=new D.e(d.a.c.b.b)
x.push(new E.qV(v,new B.M([t.i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),t.i("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),t.i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][v.a],m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),u))}u=y.p
h=B.a([i,E.b0Q(m,x,h,new A.lu1(f),e.b,y.gF)],u)
x=new D.e(d.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
i=y.s
t=B.a([],i)
for(w=0;w<3;++w)t.push(F.bi[w].a)
s=d.a.c
r=y.N
t=E.eHW(m,m,s.gkT(),x,new A.lu2(f),t,m,e.d,r)
x=s.b.b
if(g){x=new D.e(x).i(l,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",k)
i=B.a([],i)
for(w=0;w<5;++w)i.push(F.bb[w].a)
i=E.eHW(m,m,d.a.c.gj2(),x,new A.lu3(f),i,m,e.e,r)}else{s=new D.e(x).i(l,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",k)
x=new D.e(x).i("Anyone","\u0623\u064a \u0634\u062e\u0635","\u5168\u54e1","Alle")
q=B.a([],i)
for(w=0;w<5;++w)q.push(F.bb[w].a)
p=d.a.c
i=B.a([],i)
for(w=0;w<5;++w){o=F.bb[w].a
if(e.e.k(0,o))i.push(o)}i=E.nw3(p.gj2(),x,s,new A.lu4(f),q,i,r)}x=d.a
if(g){x=x.c.b.b
x=E.eHW(m,m,new D.e(x).gkY(),new D.e(x).i(j,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",j),new A.lu5(f),F.bO,m,e.f,y.n)}else{x=x.c.b.b
s=new D.e(x).i(j,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",j)
r=new D.e(x).i("Any label","\u0623\u064a \u0648\u0633\u0645","\u3059\u3079\u3066\u306e\u30e9\u30d9\u30eb","Alle Labels")
q=B.a([],y.B)
for(w=0;w<3;++w){n=F.bO[w]
if(e.f.k(0,n))q.push(n)}x=E.nw3(new D.e(x).gkY(),r,s,new A.lu6(f),F.bO,q,y.n)}return B.h(B.a([new X.fY(h,180,16,m),new X.fY(B.a([t,B.h(B.a([i,x],u),C.k,m,C.b,C.j,16,C.c)],u),180,16,m)],u),C.k,m,C.b,C.j,16,C.c)},
lvT(d){var x=0,w=B.ah(y.H),v,u
var $async$lvT=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:v=d.a.c.c.mS()
u=d.c
u.toString
x=2
return B.a9(A.nJE(u,new A.lxs(d,v),y.H),$async$lvT)
case 2:return B.af(null,w)}})
return B.ag($async$lvT,w)},
p1I(d){return new A.lyf(d)},
p07(d){var x,w,v,u,t=null,s=d.gj6(),r=d.c.a===F.qN?50:t,q=B.a([],y.f)
for(x=0;x<5;++x){w=M.xF[x]
v=L.acC(d,w)
u=w==="title"?3:2
q.push(new A.emH(d,u,w,"",t,v,w==="estimate"))}s=B.aM(s,y.G)
s=new A.emS(d,"",t,q,t,!0,new A.lla(),s,r,AI.ep,B.al(y.aU),$.a6())
s.JZ()
return s},
nJE(d,e,f){if(B.X(d,C.a2,y.w).w.a.a<600)return E.nom(e,d,f)
return E.cw0(new A.mAq(e),d,f)},
p4l(d){var x=d.a.c,w=x.w
x=d.a0G(new D.e(x.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"))
return A.b0O(d.aFs(new A.lX2(w,d)),null,x)},
oi4(d){var x=null,w=d.a.c.b.b,v=w===F.ab,u=E.cyo(B.aS(v?A1.n9:Z.o8,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lVC(d),new D.e(w).i("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),t=G.R(new B.n(C.cJ,new H.a4(new A.lVD(d),x),x),1)
return G.C(B.a([u,t,E.cyo(B.aS(v?Z.o8:A1.n9,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lVE(d),new D.e(w).i("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,0,x,x)},
p43(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.at,a2=a0.mM(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gS()
x=(a0==null?C.y:a0).Z(1)>=1.6
if(a2.length===0)return E.ahP(C.ay,d,d,O.EG,B.d(new D.e(a3.a.c.b.b).i("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.q2(a1,a4)
w=B.a([],y.bB)
for(v=a3.a.c.nH(a1),u=v.length,t=y.p,s=0;s<v.length;v.length===u||(0,B.F)(v),++s){r=v[s]
q=new D.e(a3.a.c.b.b).nG(r)
p=a3.a.c
p=new D.e(p.b.b).aP(p.hx(a1)[B.b9(r)-1])
o=B.a([],t)
for(n=C.d.gaM(a2),m=new B.mm(n,new A.lVu(r));m.B();){l=n.gG()
k=a3.a.c.b.b
j=l.a
i=D.az(j[3],k)
k=new D.e(k).fQ(j[5])
h=new D.e(a3.a.c.b.b).fQ(j[1])
g=a3.a.c
f=g.b.b===F.ab?"\u060c ":" \xb7 "
g=g.bR(j[4])
e=x?"\n"+new D.e(a3.a.c.b.b).aP(j[1]-j[5]):""
j=x?d:new B.M(new D.e(a3.a.c.b.b).aP(j[1]-j[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.Gw(new B.M(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.M(k+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d,24,j,d,d,!1,d,I.ex2,d))}w.push(new E.Oc(new B.M(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.M(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,r,d))}return E.nQY(w,a0,B6.dI,!0,new A.lVv(a3,a1),y.k)},
lVI(d){var x=0,w=B.ah(y.H),v,u
var $async$lVI=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=d.c
u.toString
x=2
return B.a9(A.nJE(u,new A.lVK(d),y.y),$async$lVI)
case 2:v=f
u=d.c
if(u!=null&&v===!0)E.eBJ(u,new D.e(d.a.c.b.b).i("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)
return B.af(null,w)}})
return B.ag($async$lVI,w)},
oi6(d){return new A.lVX(d)},
p4g(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0="Fieldwork Studio",a1="Erscheinungsbild",a2="System",a3="Standard",a4="Weekly target",a5="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a6="Wochenziel",a7=a9.a.c.b,a8=a9.c
a8.toString
x=E.ce(a8)
if(x==null)x=$.ca()
a8=a9.a.c.b.b
w=D.az(C.d.gai(F.bb).b,a8)
a8=a9.a0G(new D.e(a9.a.c.b.b).i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"))
v=x.a
u=x.b
t=v.ax
s=y.p
v=E.bxL(B.h(B.a([B.d(new D.e(a9.a.c.b.b).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto").toUpperCase(),d,d,d,d,d,d,d,d,d,u.r.u(t),d,d,d,d,d),B.d(w,d,d,d,d,d,d,d,d,d,u.b.u(t),d,d,d,d,d),B.d(new D.e(a9.a.c.b.b).i(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),d,d,d,d,d,d,d,d,d,u.d.u(t),d,d,d,d,d)],s),C.v,d,C.b,C.j,6,C.c),v.at,d,!0,d,C.bs,d)
t=a9.a.c.b.b
u=B.d(new D.e(t).i("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
r=B.d("Stint",d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
u=B.h(B.a([v,E.Lb(B.a([E.C7(d,24,d,!1,d,d,B.d(new D.e(t).i("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r,d,d)],s),u,d),new B.a7(C.C,d,d,E.kv(B.d(new D.e(a9.a.c.b.b).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),AP.Gs,!0,d,new A.lWw(a9)),d)],s),C.k,d,C.b,C.j,16,C.c)
r=a9.a.c.b.b
t=E.bya(B.d(new D.e(r).i("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
v=new D.e(r).i("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de",a1)
r=new D.e(r).i("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de",a1)
q=a7.a
p=B.a([],y.c)
for(o=y.F,n=0;n<3;++n){m=M.iT[n]
l=new D.e(a9.a.c.b.b)
p.push(new E.ET(m,new B.M([l.i(a2,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",a2),l.i("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),l.i("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][m.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o))}v=E.b0M(E.eKw(new A.lWx(a7),p,r,q,y.h),!0,d,d,v,!1)
r=a9.a.c.b.b
q=new D.e(r).i("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
p=a7.d
if(p==null)p=0
o=y.Q
r=B.a([new E.qV(0,B.d(new D.e(r).i(a2,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",a2),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o)],y.aw)
l=y.i
k=B.bZ([1,1.5,2],l)
j=a7.d
if(j!=null)k.E(0,j)
k=B.aM(k,k.$ti.c)
C.d.nU(k)
j=k.length
n=0
for(;n<k.length;k.length===j||(0,B.F)(k),++n){i=k[n]
h=new D.e(a9.a.c.b.b)
g=h.cR(C.i.a3(i*100))
f=g+"%"
r.push(new E.qV(i,new B.M(h.i(f,g+"\u066a",f,g+"\xa0%"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o))}r=E.b0Q(d,r,q,new A.lWy(a7),p,l)
q=new D.e(a9.a.c.b.b).i("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
p=a7.b
o=B.a([],y.b_)
for(l=y.Y,n=0;n<4;++n){e=F.ic[n]
o.push(new E.qV(e,new B.M(e.c,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),l))}q=E.b0Q(d,o,q,new A.lWz(a7),p,y.aT)
p=a9.a
o=p.c.b.b
l=new D.e(o).i("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte")
p=p.d
k=y.u
k=B.a([new E.qV(R.xX,B.d(new D.e(o).i(a3,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a3),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k),new E.qV(Y.oj,B.d(new D.e(o).i("Comfortable","\u0645\u0631\u064a\u062d\u0629","\u3086\u3063\u305f\u308a","Komfortabel"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k),new E.qV(R.ik,B.d(new D.e(o).i("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k)],y.au)
o=a9.a
p=E.b0Q(d,k,l,o.e,p,y.bL)
o=o.c.b.b
l=new D.e(o).i(a4,a5,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a6)
k=a7.e
return A.b0O(new A.bl3(!0,u,B.h(B.a([t,v,r,q,p,E.b0M(E.nRp(new A.lWB(a9),5,60,5,new A.lWC(a7),new D.e(o).i(a4,a5,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a6),k/60),!0,d,d,l,!1)],s),C.k,d,C.b,C.j,16,C.c),d),d,a8)},
nHe(d,e){var x=e.a===C.J?0.17:0.05
x=B.A(e.r,e.w,x)
x.toString
return x},
p6h(d){var x,w=d.c
w.toString
x=E.ce(w)
if(x==null)x=$.ca()
w=d.cxe(new D.e(d.a.c.b.b).i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),!0)
return A.b0O(d.aFs(new A.m8j(d,x)),null,w)},
p5a(d,e){var x,w,v,u,t,s=d.c
s.toString
x=E.ce(s)
if(x==null)x=$.ca()
s=d.a.c
w=D.az(e.b,s.b.b)
v=s.bR(e.d)
s=d.a.c.as.a[7]
s=s==null?null:s.b
u=s===e.a
s=d.c
s.toString
s=B.S(s,C.z)
s=s==null?null:s.gS()
t=(s==null?C.y:s).Z(1)>=1.6
return new H.a4(new A.lZV(new A.lZW(u,t,d),e,w,v,u,d,t,x.a),null)},
p5H(a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1="action-first",a2=a3.c
a2.toString
x=E.ce(a2)
if(x==null)x=$.ca()
w=x.b
a2=a3.a.c
v=a2.as.a[7]
u=a2.jx("maya")
a2=v==null
t=!a2&&u!=null
s=x.a
r=t?s.ax:s.d
q=t?s.z:s.c
p=B.hX(a3.a.c.as.a[0])
s=!t
o=!1
if(s)if(p!=null){o=p.a
o=o[3]==="maya"&&o[1]===F.lw}n=o?p:a0
o=a3.a.c.gjg()
m=B.aN(o).l("aX<1>")
l=B.aM(new B.aX(o,new A.m2X(v),m),m.l("ba.E"))
o=a3.a
if(t){m=o.c
k=new D.e(m.b.b).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln")}else{m=o.c
k=new D.e(m.b.b).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")}j=new A.m32(a3,k,l,x,w)
i=new A.m3_(n,a3,v,w,r)
h=B.b8(new E.nJ(E.h4(a0,r,a0,a0,a0,a0,t?r:q,C.F,r,a0,a0,a0,C.F,a0,a0,C.n,0),a0,a0,Aw.nO),12,a0)
m=m.b
if(t){o.toString
o=new D.e(m.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")}else{o.toString
o=new D.e(m.b).i("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")}m=y.p
g=G.C(B.a([h,G.R(B.d(o.toUpperCase(),Ax.mv,a0,a0,a0,a0,a0,a0,a0,a0,w.r.u(r),a0,a0,a0,a0,a0),1)],m),C.h,a0,C.b,C.j,8,a0,a0)
o=a3.a
if(a2)f=i.$1(o.c.a.f.$0())
else{a2=o.c.hZ(C.eW)
f=L.i_(new A.m2Y(i),a3.a.c.a.f.$0(),a2,y.k)}a2=new A.m30(a3,x,w)
o=t?"action-last":a1
e=a2.$4$primary(o,k,l.length===0?a0:j,s)
o=a3.a.c
d=a2.$4$primary(a1,new D.e(o.b.b).i("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),o.goV(),!0)
if(t){a2=a3.a.c.b.b
a2=D.az(u.b,a2)}else{a2=a3.a
if(n==null)a2=new D.e(a2.c.b.b).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
else{a2=a2.c.b.b
a2=D.az(n.a[4],a2)}}a2=B.a([g,f,B.d(a2,M.jy,a0,a0,a0,a0,a0,a0,a0,a0,w.c.u(r),a0,a0,a0,a0,a0)],m)
if(t){o=a3.a.c.bR(u.d)
o=B.lI(o," ","\xa0")
j=a3.a.c.b.b
i=j===F.ab?"\u060c ":" \xb7 "
a2.push(B.d(o+i+new D.e(j).oR(v.a),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))}else if(n!=null){o=a3.a.c
j=o.b.b
i=new D.e(j).i("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt")
j=j===F.ab?"\u060c ":" \xb7 "
a2.push(B.d(i+j+o.bS(n.a[3]),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))}if(s&&l.length===0)a2.push(B.d(new D.e(a3.a.c.b.b).i("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))
if(t){o=a3.a.c.hZ(F.ec)
a2.push(L.i_(new A.m2Z(a3,r,w),a3.a.c.a.f.$0(),o,y.k))}a2=B.a([A.oii(a3,"timer-well",E.bxL(B.h(a2,C.k,a0,C.b,C.j,6,C.c),q,a0,!0,a0,a0,a0))],m)
if(s)a2.push(e)
else a2.push(Av.tT(d,a0,a0,a0,e,8))
return B.h(a2,C.k,M.ja,C.cF,C.j,16,C.c)},
oii(d,e,f){var x,w=d.c
w.toString
w=E.ce(w)
x=(w==null?$.ca():w).w.a
return new B.n(new B.ak(0,0,x.a,x.b),f,new H.aB("today-"+e,y.O))},
oig(d,e,f,g,h,i){var x,w=null,v=d.c
v.toString
v=E.ce(v)
x=(v==null?$.ca():v).a
return A.oii(d,e,Q.bF(w,!1,new A.m_6(i,x,A.nHe(d,x),h),w,w,!0,w,!0,w,w,!1,w,!0,C.r,!1,w,w,w,g,w,N.ad,!1,w,f,w,w,w,w))},
p5W(d,e){var x,w,v,u,t,s=d.c
s.toString
x=E.ce(s)
if(x==null)x=$.ca()
w=x.b
v=d.a.c.hx(e)
u=C.d.bZ(v,new A.m43())
s=B.a([],y.ey)
for(t=0;t<7;++t)s.push(B.V(B.ar(e),B.au(e),B.aG(e)+t,0,0,0,0))
return new H.a4(new A.m44(s,d,v,u,x.a.d,w,new A.m45(d,w),e),null)},
obP(d,e){var x=B.S(d,C.z)
x=x==null?null:x.gS()
return e>=780*C.i.F((x==null?C.y:x).Z(1),1,1.4)},
nmq(d){var x=0,w=B.ah(y.l),v
var $async$nmq=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9(E.or6(),$async$nmq)
case 3:v=new A.bUu(d,null)
x=1
break
case 1:return B.af(v,w)}})
return B.ag($async$nmq,w)},
c3i:function c3i(d,e,f){this.c=d
this.d=e
this.a=f},
c3B:function c3B(){var _=this
_.e=_.d=$
_.c=_.a=null},
iMV:function iMV(d){this.a=d},
iMW:function iMW(d){this.a=d},
iOY:function iOY(d){this.a=d},
iOZ:function iOZ(d){this.a=d},
iNF:function iNF(d,e){this.a=d
this.b=e},
iNG:function iNG(d,e,f){this.a=d
this.b=e
this.c=f},
iMh:function iMh(d,e){this.a=d
this.b=e},
iMi:function iMi(d,e,f){this.a=d
this.b=e
this.c=f},
iLC:function iLC(d,e){this.a=d
this.b=e},
iOl:function iOl(d,e,f){this.a=d
this.b=e
this.c=f},
iNZ:function iNZ(d,e){this.a=d
this.b=e},
iUh:function iUh(d,e){this.a=d
this.b=e},
iTV:function iTV(d,e,f){this.a=d
this.b=e
this.c=f},
iS_:function iS_(d){this.a=d},
iRO:function iRO(d,e){this.a=d
this.b=e},
iRP:function iRP(d){this.a=d},
iRQ:function iRQ(d,e){this.a=d
this.b=e},
iRR:function iRR(d,e){this.a=d
this.b=e},
iRZ:function iRZ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iPB:function iPB(d,e){this.a=d
this.b=e},
iPC:function iPC(d,e){this.a=d
this.b=e},
iRS:function iRS(d,e){this.a=d
this.b=e},
iRU:function iRU(d,e){this.a=d
this.b=e},
iRV:function iRV(d,e){this.a=d
this.b=e},
iRW:function iRW(d,e){this.a=d
this.b=e},
iRX:function iRX(d,e){this.a=d
this.b=e},
iRY:function iRY(d,e){this.a=d
this.b=e},
dx_:function dx_(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
cnJ:function cnJ(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
lSn:function lSn(d,e){this.a=d
this.b=e},
lSm:function lSm(d,e){this.a=d
this.b=e},
lSl:function lSl(d,e){this.a=d
this.b=e},
lSj:function lSj(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lSh:function lSh(d){this.a=d},
lSi:function lSi(d,e,f){this.a=d
this.b=e
this.c=f},
lSg:function lSg(d,e,f){this.a=d
this.b=e
this.c=f},
lSk:function lSk(d,e){this.a=d
this.b=e},
aZQ:function aZQ(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
esj:function esj(){this.d=$
this.c=this.a=null},
mft:function mft(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
mfM:function mfM(d,e,f){this.a=d
this.b=e
this.c=f},
mg6:function mg6(d){this.a=d},
meX:function meX(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
mef:function mef(d,e){this.a=d
this.b=e},
meg:function meg(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
mei:function mei(d,e){this.a=d
this.b=e},
ksd:function ksd(d){this.a=d},
lG9:function lG9(d){this.a=d},
lG8:function lG8(d){this.a=d},
lFF:function lFF(d){this.a=d},
lFq:function lFq(d){this.a=d},
lFb:function lFb(d){this.a=d},
lF2:function lF2(d){this.a=d},
lF1:function lF1(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lF_:function lF_(){},
lEY:function lEY(d,e){this.a=d
this.b=e},
lF0:function lF0(d){this.a=d},
lDK:function lDK(d){this.a=d},
lDL:function lDL(d,e){this.a=d
this.b=e},
lDG:function lDG(d){this.a=d},
lxS:function lxS(d){this.a=d},
lyH:function lyH(d){this.a=d},
lpm:function lpm(d){this.a=d},
lpl:function lpl(d){this.a=d},
lpn:function lpn(d){this.a=d},
lpo:function lpo(d){this.a=d},
lpk:function lpk(){},
lpp:function lpp(d,e){this.a=d
this.b=e},
lpj:function lpj(d){this.a=d},
lpq:function lpq(d,e){this.a=d
this.b=e},
lpi:function lpi(d){this.a=d},
lpr:function lpr(d,e){this.a=d
this.b=e},
lph:function lph(d){this.a=d},
lps:function lps(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lqt:function lqt(d){this.a=d},
lyo:function lyo(d){this.a=d},
lA2:function lA2(){},
lAf:function lAf(d,e){this.a=d
this.b=e},
lAg:function lAg(d,e,f){this.a=d
this.b=e
this.c=f},
lAe:function lAe(d,e,f){this.a=d
this.b=e
this.c=f},
lAh:function lAh(d,e){this.a=d
this.b=e},
lAi:function lAi(d,e){this.a=d
this.b=e},
lzM:function lzM(d,e){this.a=d
this.b=e},
lzA:function lzA(d,e){this.a=d
this.b=e},
lq_:function lq_(d){this.a=d},
lq0:function lq0(){},
lq1:function lq1(d,e,f){this.a=d
this.b=e
this.c=f},
lpS:function lpS(d,e,f){this.a=d
this.b=e
this.c=f},
lq2:function lq2(d,e){this.a=d
this.b=e},
lq3:function lq3(d,e){this.a=d
this.b=e},
lzp:function lzp(d,e,f){this.a=d
this.b=e
this.c=f},
lpt:function lpt(d){this.a=d},
lwP:function lwP(d,e){this.a=d
this.b=e},
lwB:function lwB(d){this.a=d},
lwC:function lwC(d){this.a=d},
lw3:function lw3(d){this.a=d},
lu0:function lu0(d){this.a=d},
lrS:function lrS(d){this.a=d},
lu1:function lu1(d){this.a=d},
lrQ:function lrQ(d){this.a=d},
lu2:function lu2(d){this.a=d},
lrP:function lrP(d){this.a=d},
lu3:function lu3(d){this.a=d},
lrO:function lrO(d){this.a=d},
lu4:function lu4(d){this.a=d},
lrN:function lrN(d){this.a=d},
lu5:function lu5(d){this.a=d},
lrM:function lrM(d){this.a=d},
lu6:function lu6(d){this.a=d},
lrL:function lrL(d){this.a=d},
lyf:function lyf(d){this.a=d},
lxs:function lxs(d,e){this.a=d
this.b=e},
lxm:function lxm(d){this.a=d},
lxl:function lxl(d,e){this.a=d
this.b=e},
lx7:function lx7(d,e){this.a=d
this.b=e},
lx3:function lx3(d,e){this.a=d
this.b=e},
lx8:function lx8(d,e,f){this.a=d
this.b=e
this.c=f},
lx2:function lx2(d){this.a=d},
lx9:function lx9(d,e){this.a=d
this.b=e},
emS:function emS(d,e,f,g,h,i,j,k,l,m,n,o){var _=this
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
lla:function lla(){},
emH:function emH(d,e,f,g,h,i,j){var _=this
_.Q=d
_.f=e
_.a=f
_.b=g
_.c=h
_.d=i
_.e=j},
mAq:function mAq(d){this.a=d},
lX2:function lX2(d,e){this.a=d
this.b=e},
lWW:function lWW(d,e){this.a=d
this.b=e},
lWT:function lWT(d){this.a=d},
lVC:function lVC(d){this.a=d},
lVD:function lVD(d){this.a=d},
lVB:function lVB(){},
lVE:function lVE(d){this.a=d},
lVv:function lVv(d,e){this.a=d
this.b=e},
lVu:function lVu(d){this.a=d},
lVX:function lVX(d){this.a=d},
lVK:function lVK(d){this.a=d},
lVJ:function lVJ(d){this.a=d},
lWw:function lWw(d){this.a=d},
lWx:function lWx(d){this.a=d},
lWe:function lWe(d,e){this.a=d
this.b=e},
lWy:function lWy(d){this.a=d},
lWd:function lWd(d,e){this.a=d
this.b=e},
lWz:function lWz(d){this.a=d},
lWc:function lWc(d,e){this.a=d
this.b=e},
lWB:function lWB(d){this.a=d},
lWC:function lWC(d){this.a=d},
lWb:function lWb(d,e){this.a=d
this.b=e},
c3M:function c3M(d,e){this.c=d
this.a=e},
dyo:function dyo(){this.d=$
this.c=this.a=null},
iYF:function iYF(d){this.a=d},
iYc:function iYc(d){this.a=d},
iXG:function iXG(d,e){this.a=d
this.b=e},
iYd:function iYd(d){this.a=d},
iXE:function iXE(d,e){this.a=d
this.b=e},
iYf:function iYf(d){this.a=d},
iXD:function iXD(d,e){this.a=d
this.b=e},
iYg:function iYg(d,e,f){this.a=d
this.b=e
this.c=f},
m8j:function m8j(d,e){this.a=d
this.b=e},
m7k:function m7k(d,e){this.a=d
this.b=e},
m5h:function m5h(d){this.a=d},
m5g:function m5g(d){this.a=d},
m5i:function m5i(){},
m5j:function m5j(d){this.a=d},
m5k:function m5k(d,e){this.a=d
this.b=e},
m5l:function m5l(d){this.a=d},
m7H:function m7H(){},
lZW:function lZW(d,e,f){this.a=d
this.b=e
this.c=f},
lZV:function lZV(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
lZU:function lZU(d,e){this.a=d
this.b=e},
lZT:function lZT(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
m2X:function m2X(d){this.a=d},
m32:function m32(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m3a:function m3a(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m39:function m39(d){this.a=d},
m38:function m38(d){this.a=d},
m35:function m35(d,e){this.a=d
this.b=e},
m33:function m33(d,e,f){this.a=d
this.b=e
this.c=f},
m36:function m36(d){this.a=d},
m37:function m37(d){this.a=d},
m34:function m34(d,e){this.a=d
this.b=e},
m3_:function m3_(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m2Y:function m2Y(d){this.a=d},
m30:function m30(d,e,f){this.a=d
this.b=e
this.c=f},
m31:function m31(d,e){this.a=d
this.b=e},
m2Z:function m2Z(d,e,f){this.a=d
this.b=e
this.c=f},
m_6:function m_6(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m43:function m43(){},
m45:function m45(d,e){this.a=d
this.b=e},
m46:function m46(d,e){this.a=d
this.b=e},
m44:function m44(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
m42:function m42(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
c__:function c__(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
clP:function clP(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
bsk:function bsk(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=$
_.w=!1
_.x=f
_.y=g
_.z=h
_.Q=i
_.c=_.a=null},
l2Z:function l2Z(){},
l2U:function l2U(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
l2S:function l2S(d){this.a=d},
l2T:function l2T(d){this.a=d},
l2Y:function l2Y(d){this.a=d},
l2V:function l2V(d){this.a=d},
l2W:function l2W(d){this.a=d},
l2X:function l2X(d){this.a=d},
l31:function l31(d){this.a=d},
l30:function l30(d){this.a=d},
l3_:function l3_(d,e){this.a=d
this.b=e},
l2R:function l2R(d){this.a=d},
l2O:function l2O(d){this.a=d},
l2Q:function l2Q(){},
l2P:function l2P(d){this.a=d},
l32:function l32(d){this.a=d},
bl3:function bl3(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
iqb:function iqb(d){this.a=d},
bUu:function bUu(d,e){this.c=d
this.a=e},
dbF:function dbF(d){var _=this
_.d=$
_.e=d
_.f=!1
_.c=_.a=null},
hPI:function hPI(d){this.a=d},
hPU:function hPU(d,e){this.a=d
this.b=e},
hPn:function hPn(d,e){this.a=d
this.b=e},
hPf:function hPf(d,e,f){this.a=d
this.b=e
this.c=f},
hPm:function hPm(d,e){this.a=d
this.b=e},
hP2:function hP2(d){this.a=d},
hP3:function hP3(d){this.a=d},
drU:function drU(){},
iy4:function iy4(d){this.a=d},
eh7:function eh7(d){this.a=d},
cuh:function cuh(){},
b0O(d,e,f){return new E.Sp(d,f,e,null)},
nw0(d,e,f,g,h,i,j){return new E.Sr(g,i,j,d,h,!0,e,null,null,f,null)}},I,E,O,A1,G,K,AS,A2,AT,AU,AV,Af,AW,AX,AY,AZ,B_,B0,B1,B2,B3,B4,Y,B5,B6
J=c[1]
B=c[0]
C=c[2]
R=c[915]
H=c[354]
S=c[301]
T=c[371]
Ag=c[389]
Ah=c[350]
Ai=c[364]
Aj=c[902]
V=c[565]
U=c[353]
Z=c[943]
Ak=c[725]
Al=c[941]
A3=c[400]
Am=c[341]
D=c[237]
An=c[186]
Ao=c[334]
Ap=c[387]
L=c[233]
M=c[899]
Aq=c[275]
A4=c[192]
Ar=c[218]
A5=c[315]
F=c[896]
As=c[490]
At=c[304]
A_=c[337]
W=c[437]
Au=c[478]
P=c[217]
A6=c[906]
Av=c[180]
X=c[209]
Aw=c[934]
Ax=c[935]
Ay=c[949]
Q=c[330]
Az=c[911]
A7=c[314]
A8=c[365]
AA=c[214]
AB=c[933]
AC=c[908]
AD=c[910]
AE=c[422]
A9=c[305]
Aa=c[254]
AF=c[504]
Ab=c[814]
N=c[357]
AG=c[342]
AH=c[224]
AI=c[484]
AJ=c[318]
Ac=c[900]
Ad=c[901]
Ae=c[313]
AK=c[643]
AL=c[219]
A0=c[223]
AM=c[592]
AN=c[269]
AO=c[230]
AP=c[932]
AQ=c[321]
AR=c[921]
A=a.updateHolder(c[32],A)
I=c[940]
E=c[58]
O=c[487]
A1=c[942]
G=c[351]
K=c[369]
AS=c[947]
A2=c[951]
AT=c[946]
AU=c[938]
AV=c[939]
Af=c[474]
AW=c[295]
AX=c[574]
AY=c[950]
AZ=c[948]
B_=c[954]
B0=c[945]
B1=c[953]
B2=c[155]
B3=c[732]
B4=c[944]
Y=c[952]
B5=c[132]
B6=c[586]
A.cxZ.prototype={
h(d){var x,w,v=E.ce(d)
if(v==null)v=$.ca()
x=y.L
v=E.zJ(new S.w(B.a([null,v.dx],x),C.n),C.E2)
w=E.ce(d)
return new B.u(v.a,null,new E.aWb(this.e,!1,this.d,B.a([null,(w==null?$.ca():w).dx],x),new A.eHw(this),null),null)}}
A.cyO.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.ce(d)
if(h==null)h=$.ca()
x=B.X(d,C.a2,y.w).w.a.a
w=j.r
v=w.length===0
u=!v&&x<600&&j.d
t=H.z9(B.J(i,i,i,j.c,!0,i,i,i,i,i,!1,i,!0,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,C.o,i),d,u,!1,!1,!1)
s=B.a([],y.p)
s.push(G.R(t,1))
r=B.h(s,C.k,i,C.b,C.j,0,C.c)
if(v)return new B.aC(h.a.b,!0,r,i)
v=E.ce(d)
v=E.rJ((v==null?$.ca():v).ay.d)
s=E.ce(d)
s=E.rJ((s==null?$.ca():s).ay.d)
if(x<600)q=N.bn
else q=x<1024?N.cB:N.bP
p=B.a([],y.T)
for(o=w.length,n=0;n<w.length;w.length===o||(0,B.F)(w),++n){m=w[n]
l=m.c
k=E.nm(l)
if(k==null)k=""
p.push(new Q.dZ(k,m.a,l,!0,m))}return new B.aC(h.a.b,!0,AQ.uU(r,E.ovy(),p,!1,q,i,i,E.nRr(j.y,i),new Q.co(v.a,s.b),j.x,j.w,j.d),i)}}
A.c3i.prototype={
p(){return new A.c3B()}}
A.c3B.prototype={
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
cme(){var x=this,w=null,v=x.a
if(v.c.a.c.oM(v.d).length===0)return E.ahP(C.ay,w,w,O.EG,B.d(new D.e(x.a.c.a.c.b.b).i("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new L.rd(v.c.a.c,v.d,new A.iMV(x),new A.iMW(x),M.lO,w)},
b8c(){return new AH.rk(new A.iOY(this),new A.iOZ(this),null)},
ci(){var x=0,w=B.ah(y.H),v=this
var $async$ci=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.a.c.bO(),$async$ci)
case 2:if(e&&v.c!=null)v.a.c.a.c.cY(null)
return B.af(null,w)}})
return B.ag($async$ci,w)},
di(d){return this.cRQ(d)},
kC(){return this.di(null)},
cRQ(d){var x=0,w=B.ah(y.H),v,u=this,t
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
cmf(d,e){var x,w,v,u,t=this,s=null,r=B.a([],y.p),q=d.r
if(q==null){q=t.c
q.toString
q=E.ce(q)
if(q==null)q=$.ca()
x=t.c
x.toString
x=E.ce(x)
x=(x==null?$.ca():x).gio()
w=t.c
w.toString
w=E.ce(w)
if(w==null)w=$.ca()
w=E.h4(s,x,s,s,s,s,q.a.c,C.F,w.a.d,s,s,s,C.F,s,s,C.n,0)
q=d.c
x=D.m3(q.a[0])===F.dX?Ac.eO:Ad.f8
v=t.c
v.toString
v=E.ce(v)
r.push(new AJ.kK(1.3333333333333333,new E.j0(w,B.O(B.aS(x,s,s,(v==null?$.ca():v).a.e,s,s,s,s,s,s,s,20,s,s),s,s),C.D,s),s))}else{x=d.c
r.push(E.nRc(1.3333333333333333,q,D.az(x,t.a.c.a.c.b.b)))
q=x}x=d.w
w=x<1
if(w)r.push(O.akh)
v=t.a.c.a.c.b.b
q=B.d(D.az(q,v),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
if(w)x=new D.e(v).pC(x)
else{x=new D.e(v).jS(d.d)
v=t.a.c.a.c
u=v.b.b===F.ab?"\u060c ":" \xb7 "
v=x+u+v.bS(d.e)
x=v}x=B.d(x,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
v=w?E.cyo(Aj.nb,new A.iNF(t,d),new D.e(t.a.c.a.c.b.b).i("Cancel upload","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0641\u0639","\u30a2\u30c3\u30d7\u30ed\u30fc\u30c9\u3092\u4e2d\u6b62","Hochladen abbrechen")):s
u=w?s:new A.iNG(t,e,d)
return E.C7(new B.a5(!0,new B.u(56,s,new B.ac(C.H,s,C.a_,C.m,r,s),s),s),56,u,!1,!w,s,x,q,v,s)},
cmd(d,e){var x,w,v,u,t,s=this,r=null,q=s.a.c.a.c.p_(d.a),p=B.a([],y.J)
for(x=q.length,w=0;w<q.length;q.length===x||(0,B.F)(q),++w){v=q[w]
if(!(v.w<1))p.push(v)}x=y.p
u=B.a([new L.qw(new A.iMh(s,d),new A.iMi(s,e,d),r)],x)
if(q.length!==0){x=B.a([],x)
for(t=q.length,w=0;w<q.length;q.length===t||(0,B.F)(q),++w)x.push(s.cmf(q[w],p))
u.push(E.Lb(x,r,r))}return B.h(u,C.k,r,C.b,C.j,12,C.c)},
cmi(d,e){var x=this.c
x.toString
return E.cw0(new A.iOl(this,d,e),x,y.H)},
cmh(d){var x,w,v=this,u=v.a.c.a.c.jW(d.a)
if(u==null||v.c==null)return
x=v.a.c.gej()
w=v.c
w.toString
x=$.aF.CW$.x.v(0,x.c)
if(x==null)x=w
w=v.a.c.a.c.b.b
E.eBJ(x,new D.e(w).pl(D.az(d.c,w)),new D.e(v.a.c.a.c.b.b).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.iNZ(v,u))},
h(d){return new B.bf(new A.iUh(this,d),null,this.a.c.a.c,null)}}
A.dx_.prototype={
h(d){var x=this.d.i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),w=this.c,v=w.c,u=B.V(2020,1,1,0,0,0,0),t=B.V(2040,12,31,0,0,0,0)
return E.nR8($.ds(),this.e,u,x,t,w.grm(),v.f)}}
A.cnJ.prototype={
h(d){var x,w=this,v=null,u=B.d(w.c,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),t=B.S(d,C.z)
t=t==null?v:t.gS()
t=(t==null?C.y:t).Z(1)>=1.6?B.d(w.e.fQ(w.d),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v):v
x=B.S(d,C.z)
x=x==null?v:x.gS()
x=(x==null?C.y:x).Z(1)>=1.6?v:w.e.fQ(w.d)
return E.C7(v,24,new A.lSn(w,d),!1,v,v,t,u,v,x)}}
A.aZQ.prototype={
p(){return new A.esj()},
k0(d){return this.f.$1(d)}}
A.esj.prototype={
gdZ(){var x=this.d
return x===$?this.d=Ae.mP(this.a.e):x},
m(){var x=this.gdZ(),w=x.c
w.k1$=$.a6()
w.id$=0
x.cL()
this.R()},
b8b(d){var x,w,v,u,t,s=null,r=this.c
r.toString
x=E.ce(r)
if(x==null)x=$.ca()
r=this.a.c.b.b
w=d.c
v=D.az(w,r)
w=D.m3(w.a[0])===F.dX?Ac.eO:Ad.f8
w=B.aS(w,s,s,x.a.e,s,s,s,s,s,s,s,40,s,s)
u=L.v8(d)
t=r===F.ab?"\u060c ":" \xb7 "
return B.J(s,s,s,new AL.rO(d,B.O(B.h(B.a([w,B.d(u+t+new D.e(r).i("No preview","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0639\u0627\u064a\u0646\u0629","\u30d7\u30ec\u30d3\u30e5\u30fc\u306a\u3057","Keine Vorschau"),s,s,s,s,s,s,s,s,s,x.b.f,s,s,s,s,s)],y.p),C.h,s,C.b,C.f,8,C.c),s,s),W.i4,s),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,d.r!=null,s,s,s,s,s,v,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)},
h(d){var x,w,v,u=this,t=u.a,s=t.c,r=s.b.b,q=t.d
t=y.w
x=B.X(d,C.a2,t).w.a.a<600
w=x?A0.n8(d,360,96,720):Math.max(A0.n8(d,360,96,720),Math.min(480,B.X(d,C.a2,t).w.a.a-96))
v=E.ce(d)
if(v==null)v=$.ca()
t=u.gdZ()
return new P.tU(t,u.a.d.length,new B.bf(new A.mft(u,q,new D.e(r),x,w,v,s,d),null,t,null),null)}}
A.emS.prototype={
gmg(){return this.RG}}
A.emH.prototype={
gda(){return L.acB(new D.e(this.Q.b.b),this.a)}}
A.c3M.prototype={
p(){return new A.dyo()}}
A.dyo.prototype={
gc9(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.at
w=$.ds()
v=L.uH(x.j(0,B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0))?w:u.a.c.at)
u.d!==$&&B.aL()
u.d=v
t=v}return t},
m(){var x=this.gc9()
x.k1$=$.a6()
x.id$=0
this.R()},
h(d){return new B.bf(new A.iYF(this),null,this.gc9(),null)}}
A.c__.prototype={
h(d){var x=B.bU([1,new AA.xc(this.e)],y.S,y.eA)
return A7.ms(null,B.a([new A7.fM(null,null,B.a([this.c,C.ai,this.d],y.p))],y.fI),x,A8.dO,A8.he)}}
A.clP.prototype={
p(){var x=null,w=y.z
return new A.bsk(new B.aq(x,y.r),new G.cA(K.bx,$.a6()),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w))}}
A.bsk.prototype={
gej(){var x=this.d
return x===$?this.d=An.Ae(new A.l2Z()):x},
grK(){var x,w=this,v=w.r
if(v===$){x=A.p07(w.a.c)
w.r!==$&&B.aL()
w.r=x
v=x}return v},
m(){var x=this.f
x.k1$=$.a6()
x.id$=0
this.grK().m()
this.R()},
cyR(d,e,f,g){var x=this.c
x.toString
return E.cw0(new A.l2U(d,null,f,e,!0),x,y.y)},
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
return B.a9(E.cw0(new A.l2Y(r),p,y.y),$async$bO)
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
bq(d){return this.bpf(d)},
bpf(d){var x=0,w=B.ah(y.H),v,u=this,t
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
d3(d){return this.cNy(d)},
cNy(d){var x=0,w=B.ah(y.H),v=this,u,t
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
ht(){var x=this,w=x.a.c,v=!1
if(w.f)if(!x.w)if(w.r===F.d_){w=w.ax
w=(w==null?null:w.ghW())===!0&&x.a.c.jE()}else w=v
else w=v
else w=v
if(w){Ar.wV()
w=x.gej()
v=x.c
v.toString
w=$.aF.CW$.x.v(0,w.c)
if(w==null)w=v
E.eBJ(w,new D.e(x.a.c.b.b).i("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
ek(){var x=0,w=B.ah(y.H),v=this,u
var $async$ek=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.bq(F.bl),$async$ek)
case 2:if(v.c!=null&&v.a.c.r===F.bl){u=v.a.c
u.fh(F.bl)
u.cy=0
u.V()}return B.af(null,w)}})
return B.ag($async$ek,w)},
ii(){var x=0,w=B.ah(y.H),v,u=this,t,s
var $async$ii=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:s=u.a.c
if(!s.f||u.w||s.cy!=null){x=1
break}s=u.c
s.toString
x=3
return B.a9(E.cw0(new A.l31(u),s,y.g),$async$ii)
case 3:t=e
if(u.c!=null)if(t!=null)t.b.$0()
case 1:return B.af(v,w)}})
return B.ag($async$ii,w)},
aAh(d,e,f){var x,w,v,u,t,s=this,r=null,q="Commands",p=B.d(d,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),o=B.a([],y.p)
if(e){x=s.a.c
o.push(A.eHv(AU.vs,x.ge0(),new D.e(x.b.b).i("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")))}if(f)o.push(A.eHv(AV.Cw,s.giy(),new D.e(s.a.c.b.b).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")))
x=f?s.Q:r
w=s.c
w.toString
w=B.X(w,C.a2,y.w).w
v=s.c
v.toString
v=B.S(v,C.z)
v=v==null?r:v.gS()
v=(v==null?C.y:v).Z(1)
u=s.glf()
t=s.a
o.push(new H.cm(w.a.a/v>=240?new B.n(C.bF,E.eHP(B.d(new D.e(t.c.b.b).i(q,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,u),r):A.eHv(Af.km,u,new D.e(t.c.b.b).i(q,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")),x))
return E.eHu(o,r,p)},
a0G(d){return this.aAh(d,!1,!1)},
cxd(d,e){return this.aAh(d,e,!1)},
cxe(d,e){return this.aAh(d,!1,e)},
h(d){return new B.bf(new A.l2R(this),null,this.a.c,null)},
aFs(d){var x,w,v,u=null,t=this.a.c
switch(t.Q.a){case 1:t=d.$0()
break
case 0:t=B.J(u,u,u,I.cew,!1,u,u,u,u,u,!1,u,!1,u,u,u,u,u,u,u,u,u,u,u,u,u,new D.e(t.b.b).i("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen"),u,u,!0,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.o,u)
break
case 2:x=t.b.b
w=B.d(new D.e(x).i("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=B.d(new D.e(x).i("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=this.c
v.toString
w=E.ahP(B.a([E.L7(!1,B.d(Q.T(v).gi2(),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,t.ge0())],y.p),u,x,O.aki,w)
t=w
break
default:t=u}return t},
aIq(d){var x,w,v,u,t,s=this,r="Hours logged",q="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",p="Erfasste Stunden",o=B.a([],y.s)
for(x=0;x<7;++x){w=s.a.c.b.b
v=B.V(B.ar(d),B.au(d),B.aG(d)+x,0,0,0,0)
o.push(w===F.ab?F.ch[B.b9(v)-1]:new D.e(w).gcv()[B.b9(v)-1])}w=new D.e(s.a.c.b.b).i(r,q,"\u8a18\u9332\u3057\u305f\u6642\u9593",p)
v=B.a([],y.eQ)
for(u=s.a.c.hx(d),t=0;t<7;++t)v.push(u[t]/60)
u=s.c
u.toString
u=E.ce(u)
w=B.a([new E.Do(w,v,(u==null?$.ca():u).a.d)],y.dD)
v=new D.e(s.a.c.b.b).i(r,q,"\u8a18\u9332\u3057\u305f\u6642\u9593",p)
u=s.c
u.toString
u=B.S(u,C.z)
u=u==null?null:u.gS()
return E.nR0(132+56*C.i.F((u==null?C.y:u).Z(1)-1,0,1),o,v,w,new Ah.ry("","",null,new A.l32(s)))}}
A.bl3.prototype={
h(d){return new H.a4(new A.iqb(this),null)}}
A.bUu.prototype={
p(){return new A.dbF(new B.aq(null,y.K))}}
A.dbF.prototype={
gmg(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pf()
w=L.v_(x,v.a.c,$.oCV())
w.dt()
v.d!==$&&B.aL()
v.d=w
u=w}return u},
m(){this.gmg().m()
this.R()},
h(d){return new B.bf(new A.hPI(this),null,this.gmg().b,null)}}
A.drU.prototype={
mw(d){return C.d.cg(M.hU,new A.iy4(d))},
i7(d){var x=d.gff()==="en"?O.akp:new A.eh7(new D.e(B5.bUI(d.gff())))
return new B.hl(x,y.e2)},
mn(d){return!1}}
A.eh7.prototype={
a4f(d){var x=this.a,w=d===1,v=w?"1 row":""+d+" rows",u=x.cR(d),t=""+d
w=w?"1 Zeile":t+" Zeilen"
return x.i(v,"\u0639\u062f\u062f \u0627\u0644\u0635\u0641\u0648\u0641: "+u,t+"\u884c",w)},
gTG(){return this.a.i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")},
gEq(){return this.a.i("Pages","\u0627\u0644\u0635\u0641\u062d\u0627\u062a","\u30da\u30fc\u30b8","Seiten")},
gBa(){return this.a.i("Select every row on this page","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0635\u0641\u0648\u0641 \u0647\u0630\u0647 \u0627\u0644\u0635\u0641\u062d\u0629","\u3053\u306e\u30da\u30fc\u30b8\u306e\u884c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Zeilen dieser Seite ausw\xe4hlen")}}
A.cuh.prototype={
m(){this.RG.a4(this.gFG())
this.cL()}}
var z=a.updateTypes(["~(f5)","y(by)","Of(c)","b4<~>()","Sm(c)","l(by)","a4()","~()","ahL<~>(b(c))","eH(c,B)","~(er)","b4<~>([l?])","Sm(c,b?)","c3(c,b,hs)","Aa<~>(fL)","a4(c,b?)","kq<l>(c,B)","de(c,f,y,w)","Sp(c)","~(fN)","ahK(c,+comment,opensDay,position(+at,id,person,status,task,text(aZ,l,l,e7?,l,+(l,l,l,l)),y,jg))","b4<~>(ep)","ahJ(c,~(),y)","ew(c,b?)","~(e0)","~(e2)","~(W<dA>)","~(U<dA>)","~(~(f5))","bb(c,cA,~()?)","b0K(c,y)","~(eY)","~(ef)","l(t,fp)","b(c,by)","hE(c,b?)","dY(c,B)","Gw(c,W<Z>,b?)","~(c0)","bf(c,ei)","nJ(c,b?)","Dn(c,c0,W<Z>)","nJ(c,W<Z>,b?)","b(l,l,l,wa)","b4<~>(by)","aZQ(c)","a4g(b)","ko<a8?>(c,b?)","~(Gv)","l(t,l,fp)","ahH(c,b?)","IE(dF)","~(rz)","b0N(c,ib<aZ>)"])
A.eHw.prototype={
$4(d,e,f,g){var x=null,w=g.gaq()
if(w==null)w=24
return B.O(B.bu(this.a.c,new B.bc(w,x,x,x,x,e,x,x,x)),x,x)},
$S:z+17}
A.iMV.prototype={
$2(d,e){var x=null,w=this.a.c
w.toString
w=E.ce(w)
return B.d(e,x,x,x,x,x,x,x,x,x,(w==null?$.ca():w).b.f,C.a1,x,x,x,x)},
$S:62}
A.iMW.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.az(t[5],u)
x=t[2]
w=x==="maya"?N.ck:N.fc
x=v.bS(x)
v=t[0]
return E.oG4(null,e.c,x,w,t[3],u,v)},
$S:z+20}
A.iOY.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mh(x.d,d)},
$S:1}
A.iOZ.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return G.C(B.a([G.R(E.Oi(x,!1,e,x,!0,x,x,x,x,x,new D.e(t).i(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,x,x,new D.e(t).i(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.cyo(Al.qq,f,new D.e(t).i("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cw,x,C.b,C.j,12,x,x)},
$S:z+29}
A.iNF.prototype={
$0(){return this.a.a.c.a.c.jW(this.b.a)},
$S:0}
A.iNG.prototype={
$0(){var x=this.b
return this.a.cmi(x,C.d.dU(x,this.c))},
$S:0}
A.iMh.prototype={
$1(d){return this.a.a.c.a.c.mf(this.b.a,d)},
$S:97}
A.iMi.prototype={
$2(d,e){var x=this.a,w=x.a.c.a.c.b.b,v=new D.e(w).i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),u=!this.b?new D.e(w).i("Drop files here, or add them from your device.","\u0623\u0641\u0644\u062a \u0627\u0644\u0645\u0644\u0641\u0627\u062a \u0647\u0646\u0627 \u0623\u0648 \u0623\u0636\u0641\u0647\u0627 \u0645\u0646 \u062c\u0647\u0627\u0632\u0643.","\u3053\u3053\u306b\u30d5\u30a1\u30a4\u30eb\u3092\u30c9\u30ed\u30c3\u30d7\u3059\u308b\u304b\u3001\u30c7\u30d0\u30a4\u30b9\u304b\u3089\u8ffd\u52a0\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Dateien hier ablegen oder vom Ger\xe4t hinzuf\xfcgen."):new D.e(w).i("Proofs and photos from the site.","\u0646\u0645\u0627\u0630\u062c \u0648\u0635\u0648\u0631 \u0645\u0646 \u0627\u0644\u0645\u0648\u0642\u0639.","\u6821\u6b63\u5237\u308a\u3084\u73fe\u5730\u306e\u5199\u771f\u306a\u3069\u3002","Korrekturen und Fotos vom Ort.")
return E.nRa(new D.e(w).i("Add files","\u0625\u0636\u0627\u0641\u0629 \u0645\u0644\u0641\u0627\u062a","\u30d5\u30a1\u30a4\u30eb\u3092\u8ffd\u52a0","Dateien hinzuf\xfcgen"),e,O.dXX,u,v,new A.iLC(x,this.c),null)},
$S:z+30}
A.iLC.prototype={
$0(){return this.a.a.c.a.c.nC(this.b.a)},
$S:0}
A.iOl.prototype={
$1(d){var x=this.a
return new A.aZQ(x.a.c.a.c,this.b,this.c,x.gcmg(),null)},
$S:z+45}
A.iNZ.prototype={
$0(){var x=this.a.a.c.a.c,w=x.a
w.ps(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.iUh.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.ax
if(v==null||v.c.a!==w.d)return C.ai
return new B.bf(new A.iTV(x,v,this.b),null,v,null)},
$S:11}
A.iTV.prototype={
$2(c1,c2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null,d="Comments",a0="\u0627\u0644\u062a\u0639\u0644\u064a\u0642\u0627\u062a",a1="Kommentare",a2="Estimate (minutes)",a3="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a4="Sch\xe4tzung (Minuten)",a5="Priority",a6="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a7="Priorit\xe4t",a8="Erledigt",a9="Reminder",b0="Erinnerung",b1=this.a,b2=this.b,b3=b1.a.c.a.c.pB(b2.c.a),b4=b2.b,b5=!b4,b6=b5&&b1.a.c.a.c.x===F.h0,b7=B.X(this.c,C.a2,y.w).w.a.a>=600,b8=b2.c,b9=b2.d?b2.ju(new D.e(b1.a.c.a.c.b.b)):C.dH,c0=b1.a
if(b4){b4=c0.c
x=new D.e(b4.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe")
w=x
x=b4
b4=w}else{b4=c0.c
x=new D.e(b4.a.c.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
w=x
x=b4
b4=w}b4=B.d(b4,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
c0.toString
c0=x.a.c.b.b
b4=E.eHu(C.ay,A.eHv(B.aS(c0===F.ab?A1.n9:Z.o8,e,e,e,e,e,e,e,e,e,e,e,e,e),b1.giC(),new D.e(c0).i("Back","\u0631\u062c\u0648\u0639","\u623b\u308b","Zur\xfcck")),b4)
if(b6)c0=b7?e:b1.b8c()
else{c0=b2.ghW()?b1.a.c.gir():e
c0=E.L7(!1,B.d(new D.e(b1.a.c.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),e,e,c0)}x=y.p
v=B.a([],x)
if(b5&&b7){u=b1.a.c.a.c
t=u.b.b
s=new D.e(t).i("Breadcrumb","\u0645\u0633\u0627\u0631 \u0627\u0644\u062a\u0646\u0642\u0644","\u30d1\u30f3\u304f\u305a\u30ea\u30b9\u30c8","Navigationspfad")
r=b2.a
v.push(E.nR1(B.a([new E.Sl(B.d(new D.e(t).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),b1.gkB()),new E.Sl(B.d(u.bR(r.d),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),new A.iRO(b1,b2)),new E.Sl(B.d(D.az(r.b,b1.a.c.a.c.b.b),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),e)],y.a),s))}if(b5){u=b1.a.c.a.c
t=u.x
u=u.b.b
s=B.d(new D.e(u).i("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
if(b3===0)u=B.d(new D.e(u).i(d,a0,"\u30b3\u30e1\u30f3\u30c8",a1),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
else{r=B.b6(e,e,e,e,e,e,e,e,e,e,new D.e(u).i(d,a0,"\u30b3\u30e1\u30f3\u30c8",a1))
u=new D.e(u)
q=u.i(", ","\u060c ","\u3001",", ")
u=u.q7(b3)
u=B.h3(B.b6(B.a([r,B2.Sj(new B.n(B3.qg,E.nR_(e,b3,e),e),q+u)],y.R),e,e,e,e,e,e,e,e,e,e),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)}v.push(E.nw1(new A.iRP(b1),t.a,B.a([s,u],x)))}if(b6){b2=B.a([b1.cme()],x)
if(b7)b2.push(b1.b8c())
C.d.D(v,b2)}else{u=E.nw2(B.d(b8.a,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),O.akj)
t=new D.e(b1.a.c.a.c.b.b).i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
t=E.Oi(e,!1,b1.geo(),e,!0,b9.v(0,"title"),e,e,e,e,e,e,e,e,t,1,e,!1,new A.iRQ(b1,b2),e,e,e,e,e,e,e)
s=new D.e(b1.a.c.a.c.b.b).i("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
s=E.Oi(e,!1,b1.gj1(),e,!0,e,e,e,e,e,e,e,e,e,s,5,3,!1,new A.iRR(b1,b2),e,e,e,e,e,e,e)
r=b1.a.c.a.c.b.b
q=b9.v(0,"due")
p=new D.e(b1.a.c.a.c.b.b).i(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4)
o=b9.v(0,"estimate")
n=b1.a.c.a.c.b.b
p=E.b0M(new B.a7(C.C,e,e,E.nRv(480,5,new A.iRS(b2,b8),new D.e(n).i(a2,a3,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a4),b8.r),e),!0,o,e,p,!1)
o=new D.e(n).i(a5,a6,"\u512a\u5148\u5ea6",a7)
n=new D.e(n).i(a5,a6,"\u512a\u5148\u5ea6",a7)
m=B.a([],y.hc)
for(l=y.X,k=0;k<3;++k){j=F.iV[k]
i=new D.e(b1.a.c.a.c.b.b)
m.push(new E.ET(j,new B.M([i.i("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),i.i("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),i.i("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][j.a],e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),l))}o=E.b0M(E.eKw(new A.iRU(b2,b8),m,n,b8.w,y.W),!0,e,e,o,!1)
n=new D.e(b1.a.c.a.c.b.b).i("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
m=B.a([],x)
for(l=b8.x,k=0;k<3;++k){h=F.bO[k]
i=new D.e(b1.a.c.a.c.b.b)
m.push(new E.bxP(new B.M([i.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),i.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),i.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][h.a],e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),l.k(0,h),new A.iRV(b2,h),e,e))}n=E.b0M(A9.hJ(m,K.at,C.x,8,8),!0,e,e,n,!1)
m=b1.a.c.a.c.b.b
l=b8.z
m=B.a([E.C7(e,24,e,!1,e,e,e,B.d(new D.e(m).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a8),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),E.nvV(new A.iRW(b2,b8),new D.e(m).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a8),b8.y),e),E.C7(e,24,e,!1,e,e,e,B.d(new D.e(m).i(a9,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",b0),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),E.nRx(new A.iRX(b2,b8),new D.e(m).i(a9,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",b0),l),e)],x)
if(l){l=b1.a.c.a.c.b.b
m.push(new A.cnJ(new D.e(l).i("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b8.Q,new D.e(l),new A.iRY(b2,b8),e))}u=B.a([new B.a7(C.C,e,e,u,e),t,s,new H.a4(new A.iRZ(b1,b8,b9,b2),e),new A.dx_(b2,new D.e(r),q,e),p,o,n,E.Lb(m,e,e)],x)
if(b5){b2=b2.a
b5=b1.cmd(b2,!b7)
g=b1.a.c.a.c.a.f.$0()
f=b1.a.c.a.c.pA(b2.a,g)
t=b1.a.c.a.c
s=B.d(new D.e(t.b.b).i("Created by","\u0623\u0646\u0634\u0623\u0647\u0627","\u4f5c\u6210\u8005","Erstellt von"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
t=B.d(t.bS(b2.as),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
r=b1.a.c.a.c.b.b
q=B.d(new D.e(r).i("Created","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0625\u0646\u0634\u0627\u0621","\u4f5c\u6210\u65e5\u6642","Erstellt"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
r=B.d(new D.e(r).hU(b2.at,g),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
p=b1.a.c.a.c.b.b
o=B.d(new D.e(p).i("Last edited","\u0622\u062e\u0631 \u062a\u0639\u062f\u064a\u0644","\u6700\u7d42\u66f4\u65b0","Zuletzt bearbeitet"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
b2=B.d(new D.e(p).hU(b2.ax,g),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
p=b1.a.c.a.c.b.b
n=B.d(new D.e(p).i("Time tracked","\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Zeit"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e)
C.d.D(u,B.a([b5,new E.bxU(B.a([new E.La(s,t),new E.La(q,r),new E.La(o,b2),new E.La(n,B.d(f===0?new D.e(p).i("None yet","\u0644\u0627 \u0634\u064a\u0621 \u0628\u0639\u062f","\u307e\u3060\u3042\u308a\u307e\u305b\u3093","Noch keine"):new D.e(p).aP(f),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e))],y.bn),e)],x))}C.d.D(v,u)}return G.q1(!1,A.b0O(B.h(v,C.k,e,C.b,C.j,16,C.c),c0,b4),new A.iS_(b1),y.cK)},
$S:z+47}
A.iS_.prototype={
$2(d,e){if(!d)this.a.ci()},
$S:90}
A.iRO.prototype={
$0(){return this.a.di(this.b.a.d)},
$S:0}
A.iRP.prototype={
$1(d){return this.a.a.c.a.c.qX(B4.lI[d])},
$S:2}
A.iRQ.prototype={
$1(d){return this.b.pu(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iRR.prototype={
$1(d){return this.b.pp(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iRZ.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=B.X(d,C.a2,y.w).w,j=e.b
if(j>=600){x=B.S(d,C.z)
x=x==null?l:x.gS()
w=(x==null?C.y:x).Z(1)<1.5}else w=!1
if(!(k.a.a<600))j=C.i.F(w?(j-16)/2:j,0,320)
k=m.a
x=new D.e(k.a.c.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
v=y.s
u=B.a([],v)
for(t=0;t<3;++t)u.push(F.bi[t].a)
s=m.b
r=m.c
q=m.d
p=y.N
u=E.nvW(k.a.c.a.c.gkT(),l,r.v(0,"project"),l,x,new A.iPB(q,s),u,s.d,p)
x=k.a.c.a.c.b.b
o=new D.e(x).i("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=new D.e(x).i("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
x=new D.e(x).i("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder")
v=B.a([],v)
for(t=0;t<5;++t)v.push(F.bb[t].a)
return G.bh(K.L,B.a([new B.u(j,l,u,l),new B.u(j,l,E.nvW(k.a.c.a.c.gj2(),x,r.v(0,"assignee"),n,o,new A.iPC(q,s),v,s.e,p),l)],y.p),K.at,C.x,K.L,16,16,l)},
$S:z+9}
A.iPB.prototype={
$1(d){var x=this.a
x.c=this.b.pc(d)
x.V()
return null},
$S:1}
A.iPC.prototype={
$1(d){var x=this.a
x.c=this.b.p8(d)
x.V()
return null},
$S:1}
A.iRS.prototype={
$1(d){var x=this.a
x.c=this.b.p9(d)
x.V()
return null},
$S:2}
A.iRU.prototype={
$1(d){var x=this.a
x.c=this.b.pb(d)
x.V()
return null},
$S:z+10}
A.iRV.prototype={
$1(d){return this.a.nw(this.b)},
$S:3}
A.iRW.prototype={
$1(d){var x=this.a
x.c=this.b.nq(d)
x.V()
return null},
$S:25}
A.iRX.prototype={
$1(d){var x=this.a
x.c=this.b.nE(d)
x.V()
return null},
$S:3}
A.iRY.prototype={
$1(d){var x=this.a
x.c=this.b.pd(d)
x.V()
return null},
$S:2}
A.lSn.prototype={
$0(){return this.boE()},
boE(){var x=0,w=B.ah(y.H),v=this,u,t,s,r
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.d
t.a=new E.Ok(C.q.cu(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.a9(E.nom(new A.lSm(t,s),r,y.j),$async$$0)
case 2:u=e
if(r.e!=null&&u!=null)s.f.$1(u.a*60+u.b)
return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.lSm.prototype={
$1(d){var x=null,w=this.b
return E.cyS(new Aa.fj(new A.lSl(this.a,w),x),x,x,B.d(w.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
$S:z+2}
A.lSl.prototype={
$2(d,e){var x,w,v,u,t=null,s=y.p,r=B.a([],s)
for(x=[!0,!1],w=this.a,v=this.b,u=0;u<2;++u)r.push(new B.aK(new A.lSj(w,v,x[u],e),t))
return B.h(B.a([G.bh(K.L,r,K.at,C.x,K.L,8,16,t),E.L7(!1,B.d(Q.T(d).gmi(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,t,new A.lSk(w,d))],s),C.k,t,C.b,C.j,16,C.c)},
$S:295}
A.lSj.prototype={
$1(d){var x,w,v,u=this,t=null,s=Q.T(d),r=u.c,q=r?s.geI():s.geO(),p=B.d(q,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),o=r?24:60,n=y.S,m=J.l6(o,n)
for(x=0;x<o;++x)m[x]=x
w=u.a
v=w.a
v=r?v.a:v.b
return B.h(B.a([new E.b0J(p,!0,t,t),E.nRA(m,new A.lSh(u.b),new A.lSi(w,u.d,r),q,v,100,n)],y.p),C.v,t,C.b,C.f,0,C.c)},
$S:174}
A.lSh.prototype={
$1(d){var x=this.a.e
return C.A.e2(x.cR(d),2,x.cR(0))},
$S:21}
A.lSi.prototype={
$1(d){return this.b.$1(new A.lSg(this.a,this.c,d))},
$S:2}
A.lSg.prototype={
$0(){var x=this,w=x.b,v=w?x.c:x.a.a.a
w=w?x.a.a.b:x.c
return x.a.a=new E.Ok(v,w)},
$S:0}
A.lSk.prototype={
$0(){var x=this.a.a
B.ay(this.b,!1).aI(x)
return null},
$S:0}
A.mft.prototype={
$2(d,e){var x,w,v=this,u=null,t=v.b,s=v.a,r=t[C.q.F(s.gdZ().b,0,t.length-1)],q=v.c,p=E.kv(B.d(q.i("Remove file","\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0644\u0641","\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664","Datei entfernen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!0,u,new A.mfM(s,d,r)),o=E.L7(!1,B.d(q.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b","Schlie\xdfen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.mg6(d)),n=v.d,m=v.e,l=v.f,k=q.jS(r.d),j=q.a,i=j===F.ab,h=i?"\u060c ":" \xb7 ",g=v.r,f=g.bS(r.e)
g=g.a.f.$0()
i=i?"\u060c ":" \xb7 "
x=y.p
l=B.a([new H.a4(new A.meX(s,n,t,q,m,l),u),B.d(k+h+(f+i+q.hU(r.f,g)),u,u,u,u,u,u,u,u,u,l.b.f,u,u,u,u,u)],x)
if(n)l.push(new B.n(AM.e2,G.C(B.a([G.R(p,1),G.R(o,1)],x),C.h,u,C.b,C.j,8,u,u),u))
w=B.h(l,C.k,u,C.b,C.f,10,C.c)
t=S.dV(u,u,u,u,u,u,u,u,u,u,u,new B.aE(new B.D(n?1/0:m+48,1/0),y.g0),u,u,u,u,u,u,u,u,u,T.aJ,u,u)
j=B.d(D.az(r.c,j),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
s=v.w
q=B.X(s,C.a2,y.w).w
s=B.S(s,C.z)
s=s==null?u:s.gS()
s=Math.max(160,q.a.b-80-(s==null?C.y:s).Z(184))
q=G.a3(w,C.m,u,C.t,u,u,u,u,u,u,!1,C.w)
n=n?C.ay:B.a([p,o],x)
return E.eIL(n,new B.r(new B.B(0,1/0,0,s),q,u),t,j)},
$S:z+12}
A.mfM.prototype={
$0(){B.ay(this.b,!1).aI(null)
this.a.a.k0(this.c)},
$S:0}
A.mg6.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.meX.prototype={
$2(d,e){var x=this,w=null,v="Attachments",u="\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a",t=x.a,s=x.c,r=x.d,q=x.e
return x.b?Ae.nj(!1,w,C.m,t.gdZ(),w,0,new A.mef(t,s),s.length,w,new A.meg(e,q,r,x.f),!1,AK.h9,w,r.i(v,u,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),w,C.G,1):B.O(new B.r(new B.B(0,Math.min(e.b,q)*3/4*4/3,0,1/0),E.nR2(1.3333333333333333,t.gdZ(),new A.mei(t,s),s.length,r.i(v,u,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge")),w),w,w)},
$S:9}
A.mef.prototype={
$2(d,e){return this.a.b8b(this.b[e])},
$S:53}
A.meg.prototype={
$3(d,e,f){var x=this,w=null,v=x.a.b,u=B.a([new B.u(w,Math.min(v,x.b)*3/4,e,w)],y.p),t=f.b,s=f.a
if(t*48<=v)u.push(E.nvY(f.f,s,t))
else u.push(B.d(x.c.qt(s+1,t),w,w,w,w,w,w,w,w,w,x.d.b.f,C.a1,w,w,w,w))
return B.h(u,C.h,w,C.b,C.f,8,C.c)},
$S:z+13}
A.mei.prototype={
$2(d,e){return this.a.b8b(this.b[e])},
$S:53}
A.ksd.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aP(C.i.a3(d))},
$S:4}
A.lG9.prototype={
$1(d){var x=this.a.e.gbe()
return x==null?null:x.j0()},
$S:100}
A.lG8.prototype={
$1(d){return Am.Ab(new A.lFF(this.a),C.ae,null,C.ae,y.H)},
$S:z+14}
A.lFF.prototype={
$3(d,e,f){var x=this.a
return new B.bf(new A.lFq(x),null,x.a.c,null)},
$S:256}
A.lFq.prototype={
$2(d,e){return new H.a4(new A.lFb(this.a),null)},
$S:z+15}
A.lFb.prototype={
$2(d,e){var x=e.b>=840,w=x&&this.a.a.c.y===F.dD,v=x&&!w,u=this.a,t=u.a.c.ax
t=t==null?null:t.c.a
return P.wn(new A.lEY(u,v),new A.lF_(),new A.lF0(u),new A.lF1(u,v,x,w),484,new A.lF2(u),t,v,y.N)},
$S:z+16}
A.lF2.prototype={
$1(d){if(d==null)this.a.a.c.cY(null)},
$S:65}
A.lF1.prototype={
$1(d){var x,w,v=this,u=null,t=v.a,s=t.gej(),r=v.b
if(r){x=E.ce(d)
if(x==null)x=$.ca()
w=E.ce(d)
if(w==null)w=$.ca()
t=new B.aj(new B.am(u,u,new B.iW(C.p,C.p,new B.aw(x.a.d,w.e,C.N,-1),C.p),u,u,u,u,C.V),C.cI,A.oht(t,v.d,v.c),u)}else t=A.oht(t,v.d,v.c)
return s.tl(t,r)},
$S:7}
A.lF_.prototype={
$1(d){return E.nvZ(d,null,y.H)},
$S:z+8}
A.lEY.prototype={
$2(d,e){var x=this.a
return x.gej().t9(new A.c3i(x,e,new H.aB(e,y.O)),this.b)},
$S:91}
A.lF0.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=null,n=this.a,m=n.a.c,l=E.eHu(C.ay,o,B.d(new D.e(m.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o))
m=m.Q===M.eb&&m.gj6().length!==0
x=n.a.c.b.b
w=B.d(new D.e(x).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=y.p
m=B.a([AN.pf(E.ahP(C.ay,I.dFR,B.d(new D.e(x).i("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),O.EG,w),!1,!1,!1,m)],v)
x=n.a.c
if(x.Q===M.eb&&x.gjg().length!==0){x=B.d(new D.e(n.a.c.b.b).i("By project","\u062d\u0633\u0628 \u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u5225","Nach Projekt"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=B.a([],v)
for(w=y.dB,u=0;u<3;++u){t=F.bi[u]
s=n.a.c
r=s.b.b
q=D.az(t.b,r)
p=new D.e(r).i("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben")
s=s.gjg()
s=new D.e(r).cR(new B.aX(s,new A.lDK(t),B.aN(s).l("aX<1>")).gag(0))
r=n.c.q(w)
r=r==null?o:r.w.c
if(r==null)r=$.ca()
v.push(new E.Gw(new B.M(q,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),new B.M(p,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,24,new B.M(s,o,r.b.b,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,new A.lDL(n,t),!1,o,o,o))}m.push(E.Lb(v,x,o))}return A.b0O(B.h(m,C.k,o,C.b,C.j,24,C.c),o,l)},
$S:z+18}
A.lDK.prototype={
$1(d){return d.d===this.a.a},
$S:z+1}
A.lDL.prototype={
$0(){var x=this.a.a.c
new A.lDG(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.lDG.prototype={
$1(d){d.a=F.ID
d.d=B.bZ([this.a.a],y.N)},
$S:z+0}
A.lxS.prototype={
$0(){return A.lqj(this.a)},
$S:8}
A.lyH.prototype={
$1(d){return A.lAq(this.a,d)},
$S:z+21}
A.lpm.prototype={
$1(d){var x=this.a.a.c
new A.lpl(d).$1(x.c)
x.V()
return null},
$S:1}
A.lpl.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lpn.prototype={
$0(){return this.a.a.c.px()},
$S:0}
A.lpo.prototype={
$0(){var x=this.a.a.c
new A.lpk().$1(x.c)
x.V()
return null},
$S:0}
A.lpk.prototype={
$1(d){return d.a=F.fy},
$S:z+0}
A.lpp.prototype={
$0(){var x=this.a.a.c
new A.lpj(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.lpj.prototype={
$1(d){var x=B.aT(d.d,y.N)
x.ar(0,this.a)
return d.d=x},
$S:z+0}
A.lpq.prototype={
$0(){var x=this.a.a.c
new A.lpi(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.lpi.prototype={
$1(d){var x=B.aT(d.e,y.N)
x.ar(0,this.a)
return d.e=x},
$S:z+0}
A.lpr.prototype={
$0(){var x=this.a.a.c
new A.lph(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.lph.prototype={
$1(d){var x=B.aT(d.f,y.n)
x.ar(0,this.a)
return d.f=x},
$S:z+0}
A.lps.prototype={
$0(){var x,w,v,u,t,s=this,r=null,q=s.a,p=q.length
if(p===0){q=s.b
p=s.c
x=p.a
if(q){w=new D.e(x.c.b.b).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=w
w=x
x=v}else{w=new D.e(x.c.b.b).i("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
v=w
w=x
x=v}x=B.d(x,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=w.c
w=B.d(q?new D.e(w.b.b).i("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."):new D.e(w.b.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
u=B.a([],y.p)
if(q){q=A.ogO(p)
u.push(E.kv(B.d(new D.e(p.a.c.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,!1,r,q))}q=E.ahP(u,r,w,O.EG,x)}else{x=s.c
w=x.a
if(s.d){q=new D.e(w.c.b.b).mm(p)
p=x.c
p.toString
p=E.ce(p)
q=B.d(q,r,r,r,r,r,r,r,r,r,(p==null?$.ca():p).b.e,r,r,r,r,r)
p=x.grK()
x=B.h(B.a([q,E.nR7(p.gVm(),p,x.gkb(),x.a.c.e,y.G)],y.p),C.k,r,C.b,C.j,12,C.c)
q=x}else{p=B.d(new D.e(w.c.b.b).mm(p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=B.a([],y.p)
for(u=q.length,t=0;t<q.length;q.length===u||(0,B.F)(q),++t)w.push(A.p1W(x,q[t]))
q=E.Lb(w,p,B0.ai3)}}return q},
$S:39}
A.lqt.prototype={
$1(d){return this.a.$0()},
$S:3}
A.lyo.prototype={
$0(){return A.ohh(this.a)},
$S:0}
A.lA2.prototype={
$1(d){return d.lv()},
$S:z+0}
A.lAf.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.ml(v.a):x.d3(v)},
$S:0}
A.lAg.prototype={
$0(){var x=this.a,w=this.b
return A.bsX(x,w,new A.lAe(x,w,this.c))},
$S:0}
A.lAe.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c.y)},
$S:0}
A.lAh.prototype={
$0(){return A.oh5(this.a,this.b)},
$S:0}
A.lAi.prototype={
$1(d){return this.a.a.c.ml(this.b.a)},
$S:25}
A.lzM.prototype={
$0(){var x=this.a,w=x.a.c.pg(this.b),v=x.gej(),u=x.c
u.toString
v=$.aF.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.eBJ(v,new D.e(u).i("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.lzA(x,w))},
$S:0}
A.lzA.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pt(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.lq_.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.lq0.prototype={
$1(d){return d.y},
$S:z+1}
A.lq1.prototype={
$0(){var x=this.a,w=this.b
return A.bsX(x,w,new A.lpS(x,w,this.c))},
$S:0}
A.lpS.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c)},
$S:0}
A.lq2.prototype={
$0(){return A.emZ(this.a,this.b)},
$S:0}
A.lq3.prototype={
$0(){return A.oh5(this.a,this.b)},
$S:0}
A.lzp.prototype={
$0(){return this.a.a.c.p5(this.b,this.c)},
$S:0}
A.lpt.prototype={
$3(d,e,f){return new E.ahJ(e,Ak.o9,this.a,O.b6L,null)},
$S:z+22}
A.lwP.prototype={
$1(d){var x=null,w=this.a,v=w.giJ(),u=this.b.a
if(v===0)w=new D.e(u.c.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{v=u.c.b.b
w=new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(v).cR(w.giJ())+")"}return E.kv(B.d(w,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,d)},
$S:45}
A.lwB.prototype={
$3(d,e,f){return this.a.$1(e)},
$S:214}
A.lwC.prototype={
$2(d,e){var x=this.a
return new B.bf(new A.lw3(x),null,x.a.c,null)},
$S:636}
A.lw3.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.a.c
t=A.ogB(u,t.c,t.ghP(),!0)
x=A.ogO(u)
w=y.p
return G.a3(B.h(B.a([t,G.bh(K.L,B.a([E.kv(B.d(new D.e(u.a.c.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),v,!1,v,x)],w),K.at,C.x,K.L,0,0,v)],w),C.k,v,C.b,C.f,16,C.c),C.m,v,C.t,v,v,v,v,v,v,!1,C.w)},
$S:z+23}
A.lu0.prototype={
$1(d){return this.a.$1(new A.lrS(d))},
$S:z+24}
A.lrS.prototype={
$1(d){return d.a=this.a},
$S:z+0}
A.lu1.prototype={
$1(d){return this.a.$1(new A.lrQ(d))},
$S:z+25}
A.lrQ.prototype={
$1(d){return d.b=this.a},
$S:z+0}
A.lu2.prototype={
$1(d){return this.a.$1(new A.lrP(d))},
$S:17}
A.lrP.prototype={
$1(d){return d.d=this.a},
$S:z+0}
A.lu3.prototype={
$1(d){return this.a.$1(new A.lrO(d))},
$S:17}
A.lrO.prototype={
$1(d){return d.e=this.a},
$S:z+0}
A.lu4.prototype={
$1(d){return this.a.$1(new A.lrN(d))},
$S:59}
A.lrN.prototype={
$1(d){return d.e=J.n9(this.a)},
$S:z+0}
A.lu5.prototype={
$1(d){return this.a.$1(new A.lrM(d))},
$S:z+26}
A.lrM.prototype={
$1(d){return d.f=this.a},
$S:z+0}
A.lu6.prototype={
$1(d){return this.a.$1(new A.lrL(d))},
$S:z+27}
A.lrL.prototype={
$1(d){return d.f=J.n9(this.a)},
$S:z+0}
A.lyf.prototype={
$0(){return A.lvT(this.a)},
$S:8}
A.lxs.prototype={
$1(d){var x=null,w=this.a
return E.cyS(new Aa.fj(new A.lxl(w,this.b),x),x,new A.lxm(d),B.d(new D.e(w.a.c.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
$S:z+2}
A.lxm.prototype={
$0(){return B.ay(this.a,!1).eN()},
$S:0}
A.lxl.prototype={
$2(d,e){var x=null,w=this.a,v=this.b,u=A.ogB(w,v,new A.lx7(e,v),!1),t=w.a.c.b.b,s=y.p
return B.h(B.a([u,G.bh(K.L,B.a([E.L7(!1,B.d(new D.e(t).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.lx8(w,v,d)),E.kv(B.d(new D.e(t).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lx9(w,d))],s),K.at,C.x,K.L,8,12,x)],s),C.k,x,C.b,C.j,16,C.c)},
$S:295}
A.lx7.prototype={
$1(d){return this.a.$1(new A.lx3(d,this.b))},
$S:z+28}
A.lx3.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.lx8.prototype={
$0(){var x=this.a.a.c
new A.lx2(this.b).$1(x.c)
x.V()
B.ay(this.c,!1).aI(null)},
$S:0}
A.lx2.prototype={
$1(d){return d.kc(0,this.a)},
$S:z+0}
A.lx9.prototype={
$0(){A.ohh(this.a)
B.ay(this.b,!1).aI(null)},
$S:0}
A.lla.prototype={
$1(d){return d.a},
$S:z+5}
A.mAq.prototype={
$1(d){return new B.r(new B.B(0,480,0,B.X(d,C.a2,y.w).w.a.b*0.8),this.a.$1(d),null)},
$S:157}
A.lX2.prototype={
$0(){return new H.a4(new A.lWW(this.a,this.b),null)},
$S:z+6}
A.lWW.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=a0.b,i=A.obP(d,j),h=this.a.a,g=this.b,f=y.p,e=B.a([],f)
for(x=0;x<2;++x){w=A6.eY[x]
v=new D.e(g.a.c.b.b)
e.push(new B.M([v.i("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.i("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k))}u=E.nw1(new A.lWT(g),h,e)
e=B.a([],f)
if(i){v=G.R(u,1)
t=B.S(d,C.z)
t=t==null?k:t.gS()
e.push(G.C(B.a([v,new B.u(200+(t==null?C.y:t).Z(120),k,A.oi4(g),k)],f),C.h,k,C.b,C.j,32,k,k))}else e.push(B.h(B.a([u,A.oi4(g)],f),C.k,k,C.b,C.j,16,C.c))
switch(h){case 0:j=g.a.c
s=j.jl(j.at)
j=g.a.c
r=j.b.e
q=A0.vz(j)
j=g.c
j.toString
j=B.S(j,C.z)
j=j==null?k:j.gS()
p=(j==null?C.y:j).Z(1)
j=g.c
j.toString
j=E.ce(j)
o=(j==null?$.ca():j).b
j=g.a.c.b.b
h=new D.e(j).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
v=new D.e(j).gnu()
n=E.nRb(k,h,k,q.b,k,new D.e(j).q1(s,r),168*C.i.F(p,1,1.6),q.a,v)
v=g.a.c.b.b
m=B.h(B.a([B.d(new D.e(v).i("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),k,k,k,k,k,k,k,k,k,o.r,k,k,k,k,k),B.d(new D.e(v).aP(r),k,k,k,k,k,k,k,k,k,o.b,k,k,k,k,k),B.d(new D.e(g.a.c.b.b).pw(s,r),k,k,k,k,k,k,k,k,k,o.f,k,k,k,k,k)],f),C.v,k,C.b,C.j,4,C.c)
j=B.a([E.bxL(p>1.4?B.h(B.a([B.O(n,k,k),m],f),C.k,k,C.b,C.j,16,C.c):G.C(B.a([n,G.R(m,1)],f),C.h,k,C.b,C.j,16,k,k),k,k,!1,k,k,k)],f)
if(s>0)j.push(g.aIq(g.a.c.at))
h=A.oi6(g)
j.push(new B.a7(C.C,k,k,E.L7(!1,B.d(new D.e(g.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),A3.e4,k,h),k))
g=new A.bl3(!1,B.h(j,C.k,k,C.b,C.j,16,C.c),A.p43(g,i),k)
j=g
break
case 1:j=i?(j-32)/2:k
l=A.oZq(g)
if(j==null){j=B.a([new X.fY(A.of7(g),150,12,k),A.oeN(g)],f)
if(l!=null)j.push(l)
j.push(A.oeu(g,220))}else{h=B.aM(A.of7(g),y.l)
if(l!=null)h.push(l)
j=B.a([new X.fY(h,150,12,k),new A.bl3(!1,A.oeN(g),A.oeu(g,Math.max(220,j*7/12-31)),k)],f)}j=B.h(j,C.k,k,C.b,C.j,24,C.c)
break
default:j=k}e.push(j)
return B.h(e,C.k,k,C.b,C.j,24,C.c)},
$S:16}
A.lWT.prototype={
$1(d){var x=this.a.a.c
x.w=A6.eY[d]
x.V()
return null},
$S:2}
A.lVC.prototype={
$0(){return this.a.a.c.k7(-1)},
$S:0}
A.lVD.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.a.c,t=u.b.b
u=u.at
x=B.S(d,C.z)
x=x==null?w:x.gS()
u=new B.b5(B.a(new D.e(t).pD(u,e.b<(x==null?C.y:x).Z(320)).split(" \u2013 "),y.s),new A.lVB(),y.dv).aD(0," \u2013 ")
t=v.a.c
t=new D.e(t.b.b).qR(t.at)
v=v.c
v.toString
v=E.ce(v)
return B.d(u,w,w,w,w,w,w,t,w,w,(v==null?$.ca():v).b.c,C.a1,w,w,w,w)},
$S:102}
A.lVB.prototype={
$1(d){return B.lI(d," ","\xa0")},
$S:12}
A.lVE.prototype={
$0(){return this.a.a.c.k7(1)},
$S:0}
A.lVv.prototype={
$1(d){var x=this.a.a.c
x.dy.a1(0,this.b,d)
x.V()
return null},
$S:121}
A.lVu.prototype={
$1(d){return d.a[0].j(0,this.a)},
$S:95}
A.lVX.prototype={
$0(){return A.lVI(this.a)},
$S:8}
A.lVK.prototype={
$1(d){var x=null,w=this.a.a.c,v=w.b.b,u=B.d(new D.e(v).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cyS(new A.c3M(w,x),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),new A.lVJ(d),u)},
$S:z+2}
A.lVJ.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.lWw.prototype={
$0(){var x=0,w=B.ah(y.H),v=this,u,t
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:u=v.a
t=u.a.c.b.b
x=2
return B.a9(u.cyR(new D.e(t).i("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),new D.e(t).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),new D.e(t).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),!0),$async$$0)
case 2:if(e===!0&&u.c!=null){u=u.a.c
u.f=!1
u.fh(F.bl)}return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.lWx.prototype={
$1(d){var x=this.a
new A.lWe(x,d).$0()
x.V()
return null},
$S:z+31}
A.lWe.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lWy.prototype={
$1(d){var x=this.a
new A.lWd(x,d).$0()
x.V()
return null},
$S:10}
A.lWd.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lWz.prototype={
$1(d){var x=this.a
new A.lWc(x,d).$0()
x.V()
return null},
$S:z+32}
A.lWc.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lWB.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aP(C.i.a3(d*60))},
$S:z+33}
A.lWC.prototype={
$1(d){var x=this.a
new A.lWb(x,d).$0()
x.V()
return null},
$S:10}
A.lWb.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.iYF.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c,r=s.b.b,q=new D.e(r),p=t.gc9(),o=p.f?p.ju(q):C.dH,n=q.i("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),m=p.r?u:D.qe(p.a,p.b),l=B.V(2020,1,1,0,0,0,0),k=B.V(2040,12,31,0,0,0,0),j=y.p
j=B.a([E.nR9($.ds(),o.v(0,"start"),l,u,n,k,p.gqb(),m),E.Lb(B.a([new A.cnJ(q.i("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),p.c,q,new A.iYc(t),u)],j),u,u)],j)
x=o.v(0,"end")
if(x!=null)j.push(E.cyi(u,x,u,u,u))
n=q.i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
p=p.d
m=B.a([],y.M)
for(l=y.t,w=0;w<3;++w){v=F.bi[w]
m.push(new E.qV(v.a,new B.M(D.az(v.b,r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),l))}j.push(E.b0Q(o.v(0,"project"),m,n,new A.iYd(t),p,y.N))
r=q.i("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
p=q.i("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
j.push(E.Oi(u,!1,u,u,!0,o.v(0,"note"),u,u,u,u,p,u,u,u,r,4,2,!1,new A.iYf(t),u,u,u,u,u,u,u))
j.push(E.L7(!1,B.d(q.i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.iYg(t,s,d)))
return B.h(j,C.k,u,C.b,C.j,16,C.c)},
$S:58}
A.iYc.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iXG(x,d).$0()
w.V()
return null},
$S:2}
A.iXG.prototype={
$0(){return this.a.gc9().c=this.b},
$S:0}
A.iYd.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iXE(x,d).$0()
w.V()
return null},
$S:1}
A.iXE.prototype={
$0(){return this.a.gc9().d=this.b},
$S:0}
A.iYf.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iXD(x,d).$0()
w.V()
return null},
$S:1}
A.iXD.prototype={
$0(){return this.a.gc9().e=this.b},
$S:0}
A.iYg.prototype={
$0(){if(this.b.oZ(this.a.gc9()))B.ay(this.c,!1).aI(!0)},
$S:0}
A.m8j.prototype={
$0(){return new H.a4(new A.m7k(this.a,this.b),null)},
$S:z+6}
A.m7k.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=null,b1="\u060c ",b2=" \xb7 ",b3="Fieldwork Studio",b4=B.S(b5,C.z)
b4=b4==null?b0:b4.gS()
b4=b6.b/(b4==null?C.y:b4).Z(1)
x=b4>=540
w=this.a
v=w.a.c.gnQ()
u=$.ds()
t=B.V(B.ar(u),B.au(u),B.aG(u)+(1-B.b9(u)),0,0,0,0)
u=B.d(new D.e(w.a.c.b.b).i("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
s=y.p
r=B.a([],s)
for(q=y.O,p=this.b,o=p.a.c,n=y.x,m=0;m<5;++m){l=F.bb[m]
k=l.a
j=w.a.c
i=j.b.b
h=l.b
g=At.im(new Ao.Hs(C.H,b0,32,b0,32,Ap.eJ,new E.YM(D.az(h,i),b0,32,S.dV(b0,b0,new B.aE(o,n),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,T.aJ,b0,b0),new H.aB("today-team-lead-"+k,q)),b0),1.15,0)
i=D.az(h,i)
f=j.jx(k)
A:{if(f!=null){k=w.a.c.b.b
k=D.az(f.b,k)
break A}k=new D.e(w.a.c.b.b).i("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}r.push(new E.Gw(new B.M(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.M(k,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.a5(!0,g,b0),24,b0,b0,b0,!1,b0,b0,b0))}e=E.Lb(r,u,b0)
u=B.a([E.bya(B.d(new D.e(w.a.c.b.b).i("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0))],s)
r=v.length
o=w.a
if(r===0){r=o.c.b.b
o=B.d(new D.e(r).i("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
u.push(E.Lb(B.a([E.C7(b0,24,b0,!1,b0,b0,B.d(new D.e(r).i("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),o,b0,b0)],s),b0,b0))}else u.push(E.nRn(new A.m5g(w),v,new A.m5h(w),o.c.gqy(),y.G))
u=B.h(u,C.k,M.hD,C.b,C.j,0,C.c)
r=w.a.c.b.b
o=B.d(new D.e(r).i("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r=v.length===0?b0:new D.e(r).oK(new B.aX(v,new A.m5i(),B.aN(v).l("aX<1>")).gag(0),v.length)
r=r==null?b0:B.d(r,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
d=B.h(B.a([u,E.Lb(B.a([E.C7(AC.U9,24,new A.m5j(w),!1,b0,b0,r,o,b0,b0)],s),b0,b0)],s),C.k,b0,C.b,C.j,8,C.c)
o=w.a.c.b.b
r=new D.e(o).i("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
u=o===F.ab?b1:b2
o=B.d(r+u+new D.e(o).i(b3,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",b3),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
u=B.a([],s)
if(w.a.c.gop().length===0)u.push(E.C7(b0,24,b0,!1,b0,b0,b0,B.d(new D.e(w.a.c.b.b).i("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),b0,b0))
for(r=H.a0(w.a.c.gop(),0,y.b0),n=J.Q(r.a),r=r.b,k=new H.a1(n,r);k.B();){j=k.c
j=j>=0?new B.v(r+j,n.gG()):B.N(B.a_())
a0=j.b
i=new D.e(w.a.c.b.b).oc(a0)
h=w.a.c
g=h.b.b
a1=a0.a
a2=D.az(a1[3],g)
g=g===F.ab?b1:b2
a1=h.bR(a1[4])
u.push(new E.Gw(new B.M(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.M(a2+g+B.lI(a1," ","\xa0"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.c4(AT.ps,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,new H.aB("today-blocks-lead-"+j.a,q)),24,b0,b0,b0,!1,b0,b0,b0))}a3=E.Lb(u,o,b0)
u=B.d(new D.e(w.a.c.b.b).i("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r=B.a([],s)
if(w.a.c.gn8().length===0)r.push(E.C7(b0,24,b0,!1,b0,b0,b0,B.d(new D.e(w.a.c.b.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),b0,b0))
for(o=w.a.c.gn8(),n=o.length,m=0;m<o.length;o.length===n||(0,B.F)(o),++m){a4=o[m]
k=w.a.c
j=k.b.b
i=D.az(a4.b,j)
h=new D.e(j).gcv()[B.b9(a4.f)-1]
j=j===F.ab?b1:b2
k=k.bR(a4.d)
r.push(new E.Gw(new B.M(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.M(h+j+B.lI(k," ","\xa0"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.c4(AD.ro,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,new H.aB("today-later-lead-"+a4.a,q)),24,b0,b0,new A.m5k(w,a4),!1,b0,b0,b0))}a5=E.Lb(r,u,b0)
u=w.a.c.hZ(F.ec)
a6=L.i_(new A.m5l(w),w.a.c.a.f.$0(),u,y.k)
u=new A.m7H()
a7=new H.cm(A.p5H(w),w.x)
a8=new H.cm(A.p5W(w,t),w.z)
a9=new H.cm(d,w.y)
r=w.a.c.b.b
q=$.ds()
o=new D.e(r).gcv()[B.b9(q)-1]
n=r===F.ab?b1:b2
p=p.b
q=B.d((o+n+new D.e(r).fO(q)).toUpperCase(),b0,b0,b0,b0,b0,b0,b0,b0,b0,p.r,b0,b0,b0,b0,b0)
w=new D.e(w.a.c.b.b).i("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
w=B.a([B.h(B.a([q,B.J(b0,b0,b0,B.d(w,b0,b0,b0,b0,b0,b0,b0,b0,b0,b4<260?p.b:p.a,b0,b0,b0,b0,b0),!1,b0,b0,b0,b0,b0,!1,b0,!1,b0,b0,!0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,C.o,b0)],s),C.v,b0,C.b,C.j,4,C.c)],s)
if(x)w.push(new A.c__(a7,a8,24,b0))
else C.d.D(w,B.a([a7,a8],s))
if(x)C.d.D(w,B.a([G.C(B.a([G.R(a9,1),G.R(e,1)],s),C.v,b0,C.b,C.j,24,b0,b0),G.C(B.a([G.R(u.$1(B.a([a3,a5],s)),1),G.R(a6,1)],s),C.v,b0,C.b,C.j,24,b0,b0)],s))
else C.d.D(w,B.a([a9,a3,e,a6,a5],s))
return u.$1(w)},
$S:9}
A.m5h.prototype={
$1(d){return D.az(d.b,this.a.a.c.b.b)},
$S:z+5}
A.m5g.prototype={
$2(d,e){return A.p5a(this.a,e)},
$S:z+34}
A.m5i.prototype={
$1(d){return d.y},
$S:z+1}
A.m5j.prototype={
$0(){return this.a.bq(F.d_)},
$S:0}
A.m5k.prototype={
$0(){return this.a.d3(this.b)},
$S:0}
A.m5l.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=B.d(new D.e(o.a.c.b.b).i("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),m=B.a([],y.p)
if(J.fi(o.a.c.as.a[0]))m.push(E.C7(p,24,p,!1,p,p,p,B.d(new D.e(o.a.c.b.b).i("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p))
else{x=B.a([],y.fP)
for(w=J.Q(o.a.c.as.a[0]),v=e.b;w.B();){u=w.gG()
t=o.a.c
s=t.b.b
r=u.a
t=new D.e(s).ln(u,t.bS(r[3]))
s=o.a.c.b.b
q=r[0]
v.toString
q=new D.e(s).mQ(q,v)
s=B.lI(q," ","\xa0")
q=o.a.c.b.b
x.push(new E.St(new B.M(t,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new B.M(s,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new B.M(D.az(r[4],q),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!0))}m.push(new B.n(AS.SD,new E.byj(x,AZ.l6),p))}return E.Lb(m,n,p)},
$S:z+53}
A.m7H.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,20,C.c)},
$S:63}
A.lZW.prototype={
$1(d){var x,w=null
if(this.a){x=this.b?1/0:d/3
x=new B.r(new B.B(0,x,0,1/0),A_.cL(C.H,E.nw2(B.d(new D.e(this.c.a.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),O.bhV),W.aB),Az.l7)}else x=w
return x},
$S:1674}
A.lZV.prototype={
$2(d,e){var x,w=this,v=null,u=w.a.$1(e.b),t=w.b,s=w.c,r=w.d,q=B.a([s,r],y.s)
if(w.e)q.push(new D.e(w.f.a.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"))
x=w.f
return Q.bF(v,!1,new A.lZT(t,s,w.r,u,r,w.w,x),t.y,v,!0,v,!0,v,v,!1,new H.aB("plan-"+t.a,y.O),!0,C.r,!1,v,v,v,new A.lZU(x,t),v,N.eo,!1,v,C.d.aD(q,", "),v,v,v,v)},
$S:z+36}
A.lZU.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.lZT.prototype={
$3(d,e,f){var x,w,v,u,t=this,s=null,r=e.k(0,C.B),q=e.k(0,C.u),p=t.a,o=p.y,n=o!==r,m=B.d(t.b,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),l=t.c,k=l&&t.d!=null,j=t.e
k=k?B.h(B.a([B.d(j,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),t.d],y.p),C.v,s,C.b,C.j,4,C.c):B.d(j,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
l=l?s:t.d
j=S.dV(s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,T.aJ,s,new B.aE(B.di(s,s,s,s,o?C.ky:C.aM,s,s,s,s,s,s,s,s,s,s,s,s,!0,s,s,s,s,s,s,s,s),y.cG))
o=t.f
x=n?o.d:o.c
w=n?o.b:o.d
v=q||e.k(0,C.T)?A.nHe(t.r,o):C.F
u=r?1:0
u=E.h4(s,o.d,s,s,s,s,x,C.F,w,s,s,s,v,s,s,C.n,u)
return E.C7(new E.nJ(u,s,B.O(n?B.aS(V.de,s,s,o.b,s,s,s,s,s,s,s,17,s,s):s,s,s),new H.aB("today-plan-lead-"+p.a,y.O)),24,s,!1,s,j,k,m,l,s)},
$S:z+37}
A.m2X.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.m32.prototype={
$0(){var x=0,w=B.ah(y.H),v=this,u,t,s
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:t=v.a
s=t.c
s.toString
x=2
return B.a9(A.nJE(s,new A.m3a(v.b,t,v.c,v.d,v.e),y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oq(u)
t.as=s.gfv()
t.V()}return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.m3a.prototype={
$1(d){var x,w,v,u,t,s=this,r=null,q=s.a,p=B.d(q,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),o=s.b,n=new D.e(o.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),m=B.a([],y.hg)
for(x=s.c,w=x.length,v=0;v<x.length;x.length===w||(0,B.F)(x),++v){u=x[v]
t=o.a.c
m.push(new A5.c0(D.az(u.b,t.b.b),r,r,r,t.bR(u.d),C.ap,r,!0,u.a))}x=s.d
w=s.e
return E.cyS(A5.r5(!0,m,r,new A.m34(o,w),new A.m35(x,o),r,new A.m36(w),new A.m37(x),r,360,r,new A.m38(d),r,q),n,new A.m39(d),p)},
$S:z+2}
A.m39.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.m38.prototype={
$1(d){var x=d.x
x.toString
B.fQ(x)
B.ay(this.a,!1).aI(x)
return null},
$S:z+38}
A.m35.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=e.b,s=this.b,r=s.a.c.b.b
return new B.bf(new A.m33(this.a,e,s),B.eg(E.Oi(x,!1,e.a,x,!0,x,x,t,x,x,new D.e(r).i(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,x,1,x,!1,x,e.c,x,Af.km,new D.e(r).i(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x),C.m,x),t,x)},
$S:z+39}
A.m33.prototype={
$2(d,e){var x=null,w=this.a.a,v=w.d,u=this.b.b.gbB()?A.nHe(this.c,w):C.F
return new E.nJ(E.h4(x,v,0,x,x,x,w.c,C.F,v,x,x,x,u,x,x,C.n,0),x,e,x)},
$S:z+40}
A.m36.prototype={
$2(d,e){var x=null
return new B.n(I.cpA,B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,this.a.r,x,x,x,x,x),x)},
$S:103}
A.m37.prototype={
$3(d,e,f){var x=null,w=f.k(0,C.u),v=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.aS(Ay.tO,x,x,x,x,x,x,x,x,x,x,x,x,x),t=B.aT(f.dJ(AF.yc),y.c1)
if(w)t.E(0,C.Y)
return E.Sn(!1,u,!1,v,t,w?S.dV(x,x,new B.aE(this.a.a.z,y.x),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,T.aJ,x,x):x,x)},
$S:z+41}
A.m34.prototype={
$1(d){var x=null
return new B.n(As.aX,B.d(new D.e(this.a.a.c.b.b).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,this.b.f,x,x,x,x,x),x)},
$S:27}
A.m3_.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u==null,s=w.b,r=s.a
if(t){u=r.c.b.b
r=w.c
r=r==null?C.ae:d.dJ(r.a)
x=new D.e(u).oC(r)}else x=new D.e(r.c.b.b).aP(u.a[2])
u=s.a
u=t?new D.e(u.c.b.b).pj(x):new D.e(u.c.b.b).i("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt")+", "+x
t=t?C.U:s.c.q(y.I).w
return B.J(v,v,v,A_.cL(C.C,B.d(x,M.jz,v,v,v,v,v,v,v,v,w.d.a.vK(w.e,Ai.a7,48,1),v,t,v,v,v),W.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)},
$S:98}
A.m2Y.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:89}
A.m30.prototype={
$4$primary(d,e,f,g){var x=null,w=this.b,v=w.d
return A.oig(this.a,d,e,f,new B.r(new B.B(0,1/0,48+v.b*v.c-2*w.e,1/0),B.O(new B.n(C.hO,new B.aK(new A.m31(e,this.c),x),x),x,x),x),g)},
$S:1680}
A.m31.prototype={
$1(d){var x=null,w=d.q(y.D)
if(w==null)w=C.br
return B.d(this.a,x,x,x,x,x,x,x,x,x,this.b.e.u(w.w.b),C.a1,x,x,x,x)},
$S:36}
A.m2Z.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c,r=e.b
r.toString
x=s.qq(r)
if(x==null)return C.ai
s=x.b
r=x.a
w=C.i.F(s/r,0,1)
v=this.b
t=t.a.c.b.b
return B.h(B.a([Au.bg,E.nRl(v,new D.e(t).i("Time against estimate","\u0627\u0644\u0648\u0642\u062a \u0645\u0642\u0627\u0628\u0644 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u306b\u5bfe\u3059\u308b\u6642\u9593","Zeit gegen\xfcber Sch\xe4tzung"),w),B.d(new D.e(t).pG(s,r),u,u,u,u,u,u,u,u,u,this.c.f.u(v),u,u,u,u,u)],y.p),C.k,u,C.b,C.j,6,C.c)},
$S:446}
A.m_6.prototype={
$3(d,e,f){var x,w,v,u,t,s,r=this,q=null,p=e.k(0,C.I),o=e.k(0,C.u),n=e.k(0,C.T),m=r.a&&!o
if(p){x=r.b
w=x.c
v=w
w=x
x=v}else{x=r.b
w=m?x.r:x.c
v=w
w=x
x=v}if(p)u=w.f
else u=m?w.w:w.d
t=p?w.f:w.d
if(p)w=C.F
else w=o?r.c:w.d
if(e.k(0,C.B))s=1
else s=n&&!o?0.5:0
return new E.nJ(E.h4(q,t,q,q,q,q,x,C.F,u,q,q,q,w,q,q,C.n,s),q,r.d,q)},
$S:z+42}
A.m43.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.m45.prototype={
$4(d,e,f,g){var x=null,w=this.a,v=this.b
return A.oig(w,"stat-"+d,e+", "+f,new A.m46(w,g),new B.n(AX.FG,B.h(B.a([B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,v.r,x,x,x,x,x),A_.cL(C.C,B.d(f,x,x,x,x,x,x,x,!1,x,v.b,x,x,x,x,x),W.aB)],y.p),C.k,x,C.cF,C.j,4,C.c),x),!1)},
$S:z+43}
A.m46.prototype={
$0(){return this.a.bq(this.b)},
$S:0}
A.m44.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=null,a7="Open tasks",a8="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",a9="Offene Aufgaben",b0="Hours this week",b1="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",b2="Stunden diese Woche",b3=b6.b,b4=B.S(b5,C.z)
b4=b4==null?a6:b4.gS()
x=b3/(b4==null?C.y:b4).Z(1)<260
b4=y.p
w=B.a([],b4)
for(v=a5.a,u=y.k,t=H.a0(v,0,u),s=J.Q(t.a),t=t.b,r=new H.a1(s,t),q=y.O,p=a5.f,o=p.r,n=a5.e,m=a5.b,l=a5.c,k=a5.d;r.B();){j=r.c
j=j>=0?new B.v(t+j,s.gG()):B.N(B.a_())
i=j.a
h=j.b
j=m.a.c.b.b
g=new D.e(j).gcv()[B.b9(h)-1]
f=j===F.ab?"\u060c ":" \xb7 "
j=new D.e(j).aP(l[i])
e=l[i]
d=e===0
e=d?a6:e/k
a0=""+i
d=d?n.C(0.4):n
a1=l[i]===0?2:a6
a2=m.a
if(x){a2=a2.c.b.b
a2=(a2===F.ab?F.ch[B.b9(h)-1]:new D.e(a2).gcv()[B.b9(h)-1])[0]}else{a2=a2.c.b.b
a2=a2===F.ab?F.ch[B.b9(h)-1]:new D.e(a2).gcv()[B.b9(h)-1]}w.push(new G.bt(1,C.aa,new E.byl(g+f+j,B.h(B.a([new G.bt(1,C.aa,new B.a7(Ag.bf,a6,a6,new AW.rV(0.72,e,C.H,new B.aC(d,!0,new B.u(a6,a1,a6,a6),new H.aB("today-day-slot-"+a0,q)),a6),a6),a6),new B.de(C.H,a6,a6,new B.M(a2,a6,o.u(n),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,new H.aB("today-day-label-"+a0,q)),a6)],b4),C.k,a6,C.b,C.j,4,C.c),a6),a6))}a3=G.C(w,C.h,a6,C.b,C.j,0,a6,a6)
w=B.a([new D.e(m.a.c.b.b).i("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")],y.s)
for(v=H.a0(v,0,u),u=J.Q(v.a),v=v.b,t=new H.a1(u,v);t.B();){s=t.c
s=s>=0?new B.v(v+s,u.gG()):B.N(B.a_())
r=m.a.c.b.b
w.push(new D.e(r).gcv()[B.b9(s.b)-1]+" "+new D.e(r).aP(l[s.a]))}w=C.d.aD(w,", ")
a4=B.J(a6,a6,a6,E.bxL(new H.a4(new A.m42(k,m,p,a3),a6),a6,M.jb,!1,a6,AY.ayo,a6),!1,a6,a6,a6,a6,a6,!0,a6,!1,a6,a6,a6,a6,a6,a6,a6,!0,a6,a6,a6,a6,a6,w,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6)
w=B.a([],b4)
v=B.S(b5,C.z)
v=v==null?a6:v.gS()
v=(v==null?C.y:v).Z(1)
u=a5.r
t=a5.w
s=m.a
if(b3/v<210){b3=s.c
v=b3.b.b
b3=u.$4("tasks",new D.e(v).i(a7,a8,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",a9),new D.e(v).cR(b3.gjg().length),F.d_)
m=m.a.c
v=m.b.b
w.push(B.h(B.a([b3,u.$4("hours",new D.e(v).i(b0,b1,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",b2),new D.e(v).aP(m.jl(t)),F.fq)],b4),C.k,a6,C.b,C.j,8,C.c))}else{b3=s.c
b4=b3.b.b
b3=u.$4("tasks",new D.e(b4).i(a7,a8,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",a9),new D.e(b4).cR(b3.gjg().length),F.d_)
m=m.a.c
b4=m.b.b
w.push(new A.c__(b3,u.$4("hours",new D.e(b4).i(b0,b1,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",b2),new D.e(b4).aP(m.jl(t)),F.fq),8,a6))}if(b6.d<1/0)w.push(G.R(a4,1))
else w.push(a4)
return B.h(w,C.k,a6,C.b,C.j,14,C.c)},
$S:16}
A.m42.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=u.a
if(v===0)v=new D.e(t.c.b.b).i("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst")
else{t=t.c.b.b
v=new D.e(t).i("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden").toUpperCase()+"\xa0\xb7\xa0"+new D.e(t).aP(0)+"\u2060\u2013\u2060"+new D.e(u.a.c.b.b).aP(v)}v=B.a([B.d(v,w,w,w,w,w,w,w,w,w,x.c.r,w,w,w,w,w)],y.p)
if(e.d<1/0)v.push(G.R(x.d,1))
else{u=B.S(d,C.z)
u=u==null?w:u.gS()
v.push(new B.u(w,62+(u==null?C.y:u).Z(24),x.d,w))}return B.h(v,C.k,w,C.b,C.j,4,C.c)},
$S:16}
A.l2Z.prototype={
$1(d){return new E.a4g(d,null)},
$S:z+46}
A.l2U.prototype={
$1(d){var x=this,w=null,v=B.d(x.a,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return E.eIL(B.a([E.bxV(!1,!1,B.d(x.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),new A.l2S(d)),E.bxV(!0,x.e,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),new A.l2T(d))],y.p),w,w,v)},
$S:z+4}
A.l2S.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.l2T.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.l2Y.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).i("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).i("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.eIL(B.a([E.bxV(!1,!1,B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.l2V(d)),E.bxV(!1,!0,B.d(new D.e(w).i("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.l2W(d)),E.bxV(!0,!1,B.d(new D.e(w).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.l2X(d))],y.p),u,x,v)},
$S:z+4}
A.l2V.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.l2W.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.l2X.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.l31.prototype={
$1(d){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new D.e(p).i("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),n=new D.e(p).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
p=new D.e(p).i("No matching commands","\u0644\u0627 \u062a\u0648\u062c\u062f \u0623\u0648\u0627\u0645\u0631 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30b3\u30de\u30f3\u30c9\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Befehle")
x=B.a([],y.E)
for(w=0;w<4;++w){v=F.bJ[w]
u=new D.e(q.a.c.b.b)
t=v.a
x.push(new E.Gv([u.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),u.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),u.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),u.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],new A.l3_(q,v),new B.c4(A2.Uz[t],r,r,r,r,r,r,r,r,r,r,r,r,r),r))}u=new D.e(q.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
t=B.aS(AR.rq,r,r,r,r,r,r,r,r,r,r,r,r,r)
x.push(new E.Gv(u,A.oi6(q),t,r))
x.push(new E.Gv(new D.e(q.a.c.b.b).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.giy(),B.aS(AB.oI,r,r,r,r,r,r,r,r,r,r,r,r,r),r))
u=q.a.c
if(u.ax!=null){u=new D.e(u.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
t=q.c
t.toString
s=A4.eC()
x.push(new E.Gv(u,q.gir(),r,Aq.iI(t,new B.cI(C.cV,!A4.eC(),!1,!1,s,C.aP),!0)))}return B.J(r,r,r,new B.r(I.bcL,E.nR6(!0,x,p,n,new A.l30(d),r),r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,o,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r)},
$S:398}
A.l30.prototype={
$1(d){B.ay(this.a,!1).aI(d)
return null},
$S:z+48}
A.l3_.prototype={
$0(){return this.a.bq(this.b)},
$S:0}
A.l2R.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=this.a,m=n.a.c
if(!m.f){m=m.b.b
x=B.d(new D.e(m).i("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
return A.b0O(E.ahP(B.a([E.L7(!1,B.d(new D.e(m).i("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,o,new A.l2O(n))],y.p),o,o,O.bhS,x),o,o)}m=B.a([],y.dq)
for(x=H.a0(B.a([new B.v(n.x,N.aG),new B.v(n.y,N.bt),new B.v(n.z,N.bt),new B.v(n.Q,N.aG)],y.U),0,y.b),w=J.Q(x.a),x=x.b,v=new H.a1(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gG()):B.N(B.a_())
t=u.a
s=u.b
u=n.a.c.b.b
m.push(new E.a4h(s.a,new D.e(u).gkx()[t].a,new D.e(u).gkx()[t].b,s.b))}x=n.a.c
w=x.cy
v=B.a([],y.v)
for(r=0;r<4;++r){u=F.bJ[r].a
q=A2.Uz[u]
p=new D.e(n.a.c.b.b)
v.push(new E.YN(new B.c4(q,o,o,o,o,o,o,o,o,o,o,o,o,o),new B.M([p.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)))}u=n.a.c
q=u.ax
u=u.r.a
switch(u){case 0:p=A.p6h(n)
break
case 1:p=A.p2s(n)
break
case 2:p=A.p4l(n)
break
case 3:p=A.p4g(n)
break
default:p=o}return E.nRz(new A.cyO(new L.jG(p,o),q==null,v,u,new A.l2P(n),new H.a4(new A.l2Q(),o),o),x.gqe(),w,m)},
$S:142}
A.l2O.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fh(F.bl)
return null},
$S:0}
A.l2Q.prototype={
$2(d,e){var x,w=null,v=e.b<100,u=v?12:0,t=v?C.H:C.C
v=v?"S":"Stint"
x=E.ce(d)
return new B.n(new B.K(u,0,u,0),new B.a7(t,w,w,B.J(w,w,w,B.d(v,w,w,w,w,w,w,w,w,w,(x==null?$.ca():x).b.c,w,w,w,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),w),w)},
$S:139}
A.l2P.prototype={
$1(d){return this.a.bq(F.bJ[d])},
$S:2}
A.l32.prototype={
$3(d,e,f){return new D.e(this.a.a.c.b.b).aP(C.i.a3(d*60))},
$S:z+49}
A.iqb.prototype={
$2(d,e){var x,w,v,u,t=null
if(A.obP(d,e.b)){x=this.a
return G.C(B.a([G.R(x.d,1),G.R(x.e,1)],y.p),C.v,t,C.b,C.j,32,t,t)}x=this.a
w=y.p
v=x.e
u=x.d
return B.h(x.c?B.a([v,u],w):B.a([u,v],w),C.k,t,C.b,C.j,24,C.c)},
$S:48}
A.hPI.prototype={
$2(d,e){var x,w,v,u,t,s=null,r=this.a,q=r.gmg(),p=q.b
if(p.c)x=R.ik
else x=r.f?Y.oj:R.xX
w=new A.hPU(r,p)
v=w.$1(C.ag)
u=w.$1(C.J)
t=s
switch(p.a.a){case 0:break
case 1:t=C.ag
break
case 2:t=C.J
break}return E.nQZ(t,new A.hPm(r,p),u,!1,new A.clP(q,x,new A.hPn(r,p),r.e),new B.m8(p.b.b,s,s),I.dWA,s,M.hU,v,"Stint")},
$S:z+50}
A.hPU.prototype={
$1(d){var x=this.b,w=E.oxy(x.r,x.f,d)
if(x.c)return w.lS(R.ik)
if(this.a.f)return w.lS(Y.oj)
return w},
$S:z+51}
A.hPn.prototype={
$1(d){var x=this.b
new A.hPf(this.a,x,d).$0()
x.V()
return null},
$S:z+52}
A.hPf.prototype={
$0(){var x=this.c
this.b.c=x.j(0,R.ik)
this.a.f=x.j(0,Y.oj)},
$S:0}
A.hPm.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.b,o=B.X(d,q,y.w).w,n=p.d
if(n==null){n=B.S(d,C.z)
n=n==null?q:n.gS()
if(n==null)n=C.y}else n=new B.c6(n)
n=o.pe(!0,n)
o=y.C
x=y.ge
w=B.aA(o,x)
for(v=[!1,!0],u=this.a,t=0;t<2;++t){s=v[t]
r=!s
w.D(0,B.bU([new B.cI(C.fl,r,!1,!1,s,C.aP),new A.hP2(u),new B.cI(C.cV,r,!1,!1,s,C.aP),new A.hP3(u)],o,x))}return new L.hE(p,B.hI(new AG.hv(w,e,q),n),q)},
$S:z+35}
A.hP2.prototype={
$0(){var x=this.a.e.gbe()
return x==null?null:x.ii()},
$S:0}
A.hP3.prototype={
$0(){var x=this.a.e.gbe()
return x==null?null:x.ht()},
$S:0}
A.iy4.prototype={
$1(d){return d.gff()===this.a.gff()},
$S:329};(function installTearOffs(){var x=a._instance_0u,w=a.installInstanceTearOff,v=a._instance_1u
var u
x(u=A.c3B.prototype,"giC","ci",3)
w(u,"gkB",0,0,null,["$1","$0"],["di","kC"],11,0,0)
v(u,"gcmg","cmh",19)
v(u=A.bsk.prototype,"gkb","d3",44)
x(u,"gir","ht",7)
x(u,"giy","ek",3)
x(u,"glf","ii",3)
x(A.cuh.prototype,"giK","m",7)})();(function inheritance(){var x=a.mixinHard,w=a.inheritMany,v=a.inherit
w(B.i,[A.cxZ,A.cyO,A.dx_,A.cnJ,A.c__,A.bl3])
w(B.dc,[A.eHw,A.iOY,A.iOZ,A.iMh,A.iOl,A.iRP,A.iRQ,A.iRR,A.iPB,A.iPC,A.iRS,A.iRU,A.iRV,A.iRW,A.iRX,A.iRY,A.lSm,A.lSj,A.lSh,A.lSi,A.meg,A.ksd,A.lG9,A.lG8,A.lFF,A.lF2,A.lF1,A.lF_,A.lF0,A.lDK,A.lDG,A.lyH,A.lpm,A.lpl,A.lpk,A.lpj,A.lpi,A.lph,A.lqt,A.lA2,A.lAi,A.lq_,A.lq0,A.lpt,A.lwP,A.lwB,A.lu0,A.lrS,A.lu1,A.lrQ,A.lu2,A.lrP,A.lu3,A.lrO,A.lu4,A.lrN,A.lu5,A.lrM,A.lu6,A.lrL,A.lxs,A.lx7,A.lx2,A.lla,A.mAq,A.lWT,A.lVB,A.lVv,A.lVu,A.lVK,A.lWx,A.lWy,A.lWz,A.lWC,A.iYc,A.iYd,A.iYf,A.m5h,A.m5i,A.m7H,A.lZW,A.lZT,A.m2X,A.m3a,A.m38,A.m37,A.m34,A.m3_,A.m30,A.m31,A.m_6,A.m45,A.l2Z,A.l2U,A.l2Y,A.l31,A.l30,A.l2P,A.l32,A.hPU,A.hPn,A.iy4])
w(B.k,[A.c3i,A.aZQ,A.c3M,A.clP,A.bUu])
w(B.m,[A.c3B,A.esj,A.dyo,A.bsk,A.dbF])
w(B.dX,[A.iMV,A.iMW,A.iMi,A.iUh,A.iTV,A.iS_,A.iRZ,A.lSl,A.mft,A.meX,A.mef,A.mei,A.lFq,A.lFb,A.lEY,A.lwC,A.lw3,A.lxl,A.lWW,A.lVD,A.lWB,A.iYF,A.m7k,A.m5g,A.m5l,A.lZV,A.m35,A.m33,A.m36,A.m2Y,A.m2Z,A.m43,A.m44,A.m42,A.l2R,A.l2Q,A.iqb,A.hPI,A.hPm])
w(B.dW,[A.iNF,A.iNG,A.iLC,A.iNZ,A.iRO,A.lSn,A.lSg,A.lSk,A.mfM,A.mg6,A.lDL,A.lxS,A.lpn,A.lpo,A.lpp,A.lpq,A.lpr,A.lps,A.lyo,A.lAf,A.lAg,A.lAe,A.lAh,A.lzM,A.lzA,A.lq1,A.lpS,A.lq2,A.lq3,A.lzp,A.lyf,A.lxm,A.lx3,A.lx8,A.lx9,A.lX2,A.lVC,A.lVE,A.lVX,A.lVJ,A.lWw,A.lWe,A.lWd,A.lWc,A.lWb,A.iXG,A.iXE,A.iXD,A.iYg,A.m8j,A.m5j,A.m5k,A.lZU,A.m32,A.m39,A.m46,A.l2S,A.l2T,A.l2V,A.l2W,A.l2X,A.l3_,A.l2O,A.hPf,A.hP2,A.hP3])
v(A.cuh,E.ahR)
v(A.emS,A.cuh)
v(A.emH,E.L9)
v(A.drU,B.e1)
v(A.eh7,E.Lc)
x(A.cuh,L.R3)})()
B.cF(b.typeUniverse,JSON.parse('{"cxZ":{"i":[],"b":[]},"cyO":{"i":[],"b":[]},"c3i":{"k":[],"b":[]},"aZQ":{"k":[],"b":[]},"c3M":{"k":[],"b":[]},"clP":{"k":[],"b":[]},"bsk":{"m":["clP"]},"bUu":{"k":[],"b":[]},"c3B":{"m":["c3i"]},"dx_":{"i":[],"b":[]},"cnJ":{"i":[],"b":[]},"esj":{"m":["aZQ"]},"emS":{"ahR":["by"],"kp":["by"],"Y":[],"kp.R":"by"},"emH":{"L9":["by"],"cG":["by"]},"dyo":{"m":["c3M"]},"c__":{"i":[],"b":[]},"bl3":{"i":[],"b":[]},"dbF":{"m":["bUu"]},"drU":{"e1":["Lc"],"e1.T":"Lc"},"eh7":{"Lc":[]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eY"),g:x("Gv"),F:x("ET<eY>"),X:x("ET<er>"),P:x("ET<ep>"),u:x("qV<rz>"),Y:x("qV<ef>"),t:x("qV<l>"),e:x("qV<e2>"),m:x("qV<e0>"),Q:x("qV<t>"),Z:x("Sq<l>"),j:x("Ok"),k:x("aZ"),D:x("jR"),I:x("e8"),J:x("o<fN>"),o:x("o<L8>"),E:x("o<Gv>"),a:x("o<Sl>"),f:x("o<L9<by>>"),bn:x("o<La>"),v:x("o<YN>"),bB:x("o<Oc>"),V:x("o<Dm>"),c:x("o<ET<eY>>"),hc:x("o<ET<er>>"),bU:x("o<ET<ep>>"),au:x("o<qV<rz>>"),b_:x("o<qV<ef>>"),M:x("o<qV<l>>"),gg:x("o<qV<e2>>"),dM:x("o<qV<e0>>"),aw:x("o<qV<t>>"),dD:x("o<Do>"),d:x("o<Sq<l>>"),eZ:x("o<Sr>"),_:x("o<Oh>"),fP:x("o<St>"),dq:x("o<a4h>"),ey:x("o<aZ>"),R:x("o<fy>"),B:x("o<dA>"),hg:x("o<c0>"),T:x("o<dZ>"),U:x("o<+(dR<m<k>>,jF)>"),q:x("o<+destructive,glyph,name,run(y,j,l,~())>"),s:x("o<l>"),fI:x("o<fM>"),p:x("o<b>"),eQ:x("o<t>"),L:x("o<bj?>"),n:x("dA"),r:x("aq<fr>"),z:x("aq<m<k>>"),K:x("aq<bsk>"),dv:x("b5<l,l>"),w:x("eZ"),aU:x("a8"),W:x("er"),bL:x("rz"),b:x("+(dR<m<k>>,jF)"),b0:x("+date,end,id,note,project,start(aZ,x,l,+(l,l,l,l),l,x)"),C:x("hd"),aT:x("ef"),N:x("l"),e2:x("hl<Lc>"),eA:x("pA"),G:x("by"),aP:x("ep"),gF:x("e2"),A:x("e0"),am:x("lX<l>"),O:x("aB<l>"),l:x("b"),c1:x("Z"),x:x("aE<f?>"),g0:x("aE<D?>"),cG:x("aE<aH?>"),dB:x("aXe"),y:x("y"),i:x("t"),S:x("x"),cK:x("a8?"),H:x("~"),ge:x("~()")}})();(function constants(){var x=a.makeConstList
I.bcL=new B.B(0,560,0,460)
I.bhL=new E.a4d(null,54,null)
I.a3r=new E.a4d(null,64,null)
I.dTL=x([I.bhL,I.a3r,I.a3r,I.a3r],y.p)
I.cew=new B.c3(C.w,C.b,C.j,C.k,null,C.c,null,12,I.dTL,null)
I.cpA=new B.K(12,16,12,4)
I.dFR=new B.c4(A2.aDe,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.bjP=new A.drU()
I.dWA=x([I.bjP],B.L("o<e1<@>>"))
I.fo5=new B.aE(AE.cp,B.L("aE<fS?>"))
I.ex2=new S.bj(null,null,null,null,null,null,null,null,null,I.fo5,null,null,null,null,null,null,null,null,null,null,null,null,null,T.aJ)
I.fm3=new H.aB("task-column",y.O)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pIi","oCV",()=>{var w,v,u,t,s=B.a([],B.L("o<p0>"))
for(w=$.nPL(),v=w.length,u=0;u<w.length;w.length===v||(0,B.F)(w),++u){t=w[u]
s.push(L.wB(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["rjwya3L3wEx8/FdGoPm14hxbLEI="]=a.current})($__dart_deferred_initializers__);