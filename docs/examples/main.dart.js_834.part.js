((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A8,K,S,T,W,U,A9,D,Aa,M,N,Ab,X,P,Ac,G,A_,Ad,Y,Ae,Q,Af,Ag,A0,V,Ah,Ai,A1,R,Aj,Ak,A2,A3,Al,Am,A4,An,O,Ao,Ap,Aq,Ar,A5,As,At,Au,H,L,Av,A={
of6(d){var x,w,v,u,t=null,s=Q.wG(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=B.d(new D.e(s).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
s=B.d(new D.e(s).aP(r),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=q===0
v=w?t:new D.e(d.a.c.b.b).aP(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=O.e_
break A}u=O.f3
break A}s=A.nwg(v,w?t:new D.e(d.a.c.b.b).i("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),x,t,u,s)
x=d.a.c.b.b
v=B.d(new D.e(x).i("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).aP(p),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return B.a([s,A.nwg(t,t,v,B.d(new D.e(d.a.c.b.b).qA(o),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x)],y.z)},
oZo(d){var x,w,v,u=null,t=d.a.c.glz().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=B.d(new D.e(w).i("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=B.d(new D.e(w).pS(x.gq8(),t),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=A.nwg(u,u,v,B.d(new D.e(d.a.c.b.b).i("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,x)
break A}return x},
oeM(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wE(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).i(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).i(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glt()
s=Q.wF(s)
return B.h(B.a([E.Op(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.ahW(new E.byF(t.c,t.a,t.b,p,0,60,r,s,x),x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
oes(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).i(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glz().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).i("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.cR(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.cO():m).b.r,w,w,w,w,w))}else{o=new D.e(n.c.b.b).i("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.cR(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.cO():m).b.r,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).i(v,u,t,s)
n=Q.wC(n)
x=d.a.c
C.d.D(p,B.a([o,new E.byS(n,m,new A.ksc(d),new D.e(x.b.b).glt(),Q.wD(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.Op(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),E.ahW(p,w,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
p2r(d){var x=null
return At.w5(B.J(x,x,x,B.ug(C.m,x,d.r,C.e7,B.va(),new A.lG6(d),x,x,C.jn,!1,x,C.jx),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lG7(d),y.H)},
ogW(d){return new A.lyw(d)},
ohp(d){var x
d.e.fP(L.dv)
x=d.a.c
new A.lAa().$1(x.c)
x.V()},
lqi(d){var x=0,w=B.ah(y.H)
var $async$lqi=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=2
return B.a9(d.bO(),$async$lqi)
case 2:if(f&&d.c!=null)d.a.c.po()
return B.af(null,w)}})
return B.ag($async$lqi,w)},
p1k(d){return new A.lxR(d)},
lAp(d,e){var x=0,w=B.ah(y.H),v,u
var $async$lAp=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:x=e===G.dD&&d.a.c.ax!=null?3:4
break
case 3:x=5
return B.a9(d.bO(),$async$lAp)
case 5:if(!g||d.c==null){x=1
break}d.a.c.cY(null)
case 4:u=d.a.c
u.y=e
u.V()
case 1:return B.af(v,w)}})
return B.ag($async$lAp,w)},
p22(d,a0,a1){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Search tasks",j="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",i="Aufgaben durchsuchen",h=d.a.c,g=h.c,f=h.gj6(),e=J.hq(d.a.c.as.a[6])&&g.gnB()
h=d.c
h.toString
x=B.X(h,l,y.w).w
h=x.a.a<672
w=h?16:32
h=h?16:32
h=S.dV(l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,new B.aE(new B.ak(w,x.r.b,h-16,0),y.e),l,l,l,l,T.aJ,l,l)
w=d.a.c
v=w.b.b
u=B.d(new D.e(v).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
t=new D.e(v).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe")
s=A.p1k(d)
t=E.SE(E.vR(B.aS(I.aa9,l,l,l,l,l,l,l,l,l,l,l,l,l),s,l,t,l),t)
v=new D.e(v).i("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
s=y.p
r=E.b0Z(B.a([t,E.SE(E.vR(B.aS(F.aC9,l,l,l,l,l,l,l,l,l,l,l,l,l),w.ge0(),l,v,l),v),d.giP()],s),l,h,u)
q=new A.lBG()
u=d.a.c.b.b
h=new D.e(u).i(k,j,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",i)
h=B.J(l,l,l,E.nS8(d.e,new D.e(u).i(k,j,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",i),new A.lD3(d)),!1,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,h,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.o,l)
u=A.p12(d,a1)
w=d.a.c
v=w.e
t=B.aS(v?I.Ls:F.cJY,l,l,l,l,l,l,l,l,l,l,l,l,l)
w=w.b.b
h=B.a([h,A0.tT(u,l,l,8,E.l1(B.d(v?new D.e(w).i("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(w).i("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),!1,t,!1,l,new A.lD4(d),!1),8)],s)
if(a1){w=new D.e(d.a.c.b.b).i("View","\u0637\u0631\u064a\u0642\u0629 \u0627\u0644\u0639\u0631\u0636","\u8868\u793a","Ansicht")
v=B.a([],y.g)
for(u=y.V,p=0;p<2;++p){o=N.jk[p]
t=new D.e(d.a.c.b.b)
v.push(new E.rP(o,[t.i("List","\u0642\u0627\u0626\u0645\u0629","\u30ea\u30b9\u30c8","Liste"),t.i("Table","\u062c\u062f\u0648\u0644","\u8868","Tabelle")][o.a],l,l,u))}u=y.b9
h.push(new B.a7(C.C,l,l,E.eOG(!1,new A.lD5(d),v,B.bZ([d.a.c.y],u),w,u),l))}if(g.giJ()>0){w=B.a([],s)
v=g.a
if(v!==G.fy)w.push(q.$2(new D.e(d.a.c.b.b).tz(v),new A.lD6(d)))
for(v=g.d,v=v.gaM(v);v.B();){u=v.gG()
w.push(q.$2(d.a.c.bR(u),new A.lD7(d,u)))}for(v=g.e,v=v.gaM(v);v.B();){u=v.gG()
w.push(q.$2(d.a.c.bS(u),new A.lD8(d,u)))}for(v=g.f,v=v.gaM(v);v.B();){u=v.gG()
t=new D.e(d.a.c.b.b)
w.push(q.$2([t.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),t.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),t.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][u.a],new A.lD9(d,u)))}h.push(A4.hJ(w,L.at,C.x,8,8))}if(d.a.c.e)h.push(A.p0t(d))
w=d.a
if(e){v=B.aS(I.TR,l,l,l,l,l,l,l,l,l,l,l,l,l)
w=w.c.b.b
u=B.d(new D.e(w).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
t=B.d(new D.e(w).i("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
n=A.ogW(d)
m=E.a4p(B.a([E.l1(B.d(new D.e(w).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),!1,l,!1,l,n,!1)],s),v,t,I.By,u)}else{v=B.aS(I.aab,l,l,l,l,l,l,l,l,l,l,l,l,l)
w=w.c.b.b
u=B.d(new D.e(w).i("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
m=E.a4p(C.ay,v,B.d(new D.e(w).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),I.By,u)}w=d.a.c
if(w.Q!==N.eb||a0){h=B.aM(h,y.l)
v=d.a.c
if(v.Q!==N.eb)h.push(d.jZ(new A.lDa(m)))
else{u=f.length
if(u===0)h.push(m)
else{v=E.Op(B.d(new D.e(v.b.b).mm(u),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l))
u=d.grK()
h.push(B.h(B.a([v,E.nRP(u.gVm(),u,d.gkb(),d.a.c.e,y.G)],s),C.k,l,C.b,C.j,0,C.c))}}return E.nwe(A.ahZ(B.h(h,C.k,l,C.b,C.j,16,C.c),l,l,!0,r),w.ge0())}h=B.aM(h,y.l)
v=f.length
if(v===0)h.push(m)
else h.push(E.Op(B.d(new D.e(d.a.c.b.b).mm(v),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)))
return E.nwe(A.ahZ(Ae.tv(0,l,C.m,l,C.t,l,L.ho,l,l,l,!1,l,C.w,!1,B.a([new Ay.lB(B.h(h,C.k,l,C.b,C.j,16,C.c),l),Az.Ka(new A.lDc(f,d),f.length,l),AB.a0Y],s)),l,l,!1,r),w.ge0())},
p0t(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=y.N,k=A.ogo(d,U.fB(d.a.c.d,l)),j=d.a.c
j=B.J(m,m,m,E.ePi(m,B.d(new D.e(j.b.b).oQ(U.fB(j.d,l).a.a),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),I.EO,m),!1,m,m,m,m,m,!1,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,!0,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)
x=d.a.c
w=y.p
x=H.bh(L.L,B.a([j,E.IF(B.d(new D.e(x.b.b).i("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),!1,m,x.goP(),!1)],w),L.ax,C.x,L.L,8,8,m)
j=new D.e(d.a.c.b.b).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=k.length,t=y.v,s=0;s<k.length;k.length===u||(0,B.F)(k),++s){r=k[s]
q=r.a
p=r.c
p.toString
o=d.a.c
n=B.mz(l)
n.D(0,o.d)
v.push(new E.ai8(q,new E.a4l(p,q,new U.lX(n,t).gag(0)===0?m:r.b,m,m,m),m))}return B.h(B.a([x,E.nSg(v,j)],w),C.k,m,C.b,C.j,8,C.c)},
p0J(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.bZ([p],o),m=d.a.c
if(m.e)x=U.fB(m.d,o).a.k(0,p)
else{o=m.ax
x=(o==null?q:o.c.a)===p}o=d.a.c
o=o.e?new A.KF(new A.c_O(x,q),q):new A.aW1(o.bS(e.e),36,x,q)
m=d.a.c
w=B.d(D.az(e.b,m.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.bR(e.d)
v=d.a.c.b.b
u=v===G.ab?"\u060c ":" \xb7 "
t=E.wY(new B.a5(!0,o,q),new A.lp8(d,e),x,q,q,B.d(m+u+new D.e(v).fO(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),w,q,q)
o=d.a.c
if(o.e)t=new B.cT(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=o.b.b
m=e.y?new D.e(o).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=E.nSa(t,B.a([new E.Oq(m,new A.lp9(d,n,e),!1),new E.Oq(new D.e(o).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.lpa(d,n),!0)],y.c9))
if(d.a.c.e)r=s
else{if(x){o=d.c
o.toString
o=E.cR(o)
if(o==null)o=$.cO()
m=d.c
m.toString
m=E.nS_(o.a,E.qr(m)+1)
o=m}else o=C.F
r=new B.aC(o,!0,H.C(B.a([H.R(s,1),new B.n(Ax.qd,A.p0V(d,n,p),q)],y.p),C.h,q,C.b,C.j,0,q,q),q)}if(!f)return r
p=d.c
p.toString
p=E.cR(p)
return new B.aj(new B.am(q,q,new B.cf(C.p,C.p,new B.aw((p==null?$.cO():p).a.ch,1,C.N,-1),C.p),q,q,q,q,C.V),C.cI,r,q)},
ogo(d,e){var x,w,v,u,t=null,s=e.gfd(e)&&J.mI(d.a.c.as.a[6],new A.lnE(e)).cM(0,new A.lnF()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}u=B.aS(s?F.cKh:I.Lr,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new E.yL(x,new A.lnG(d,e,s),u,!1),new E.yL(new D.e(w).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.lnH(d,e),B.aS(F.cK2,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.yL(new D.e(w).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.lnI(d,e),B.aS(I.aCb,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.f)},
p0V(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).i(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===G.ab?"\u060c ":" \xb7 "
u=new D.e(u).i(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.nwb(new A.lpG(t+s+f),A.ogo(d,e),u)},
bsW(d,e,f){var x=0,w=B.ah(y.H),v,u,t
var $async$bsW=B.ai(function(g,h){if(g===1)return B.ae(h,w)
for(;;)switch(x){case 0:u=d.a.c.ax
t=e.k(0,u==null?null:u.c.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.a9(d.bO(),$async$bsW)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.af(v,w)}})
return B.ag($async$bsW,w)},
ohd(d,e){return A.bsW(d,e,new A.lzU(d,e))},
en6(d,e){var x=0,w=B.ah(y.H),v,u,t
var $async$en6=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.mzu(null,new A.lzm(d),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$en6)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.a9(A.bsW(d,e,new A.lzo(d,e,u)),$async$en6)
case 5:case 4:return B.af(null,w)}})
return B.ag($async$en6,w)},
p12(d,e){var x=d.a.c,w=new A.lwO(x.c,d)
if(!e)return w.$1(A.p1D(d))
return E.nS3(new A.lwy(w),new A.lwz(d),new D.e(x.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),520)},
ogA(d,e,f,g){return new K.a4(new A.lu_(d,e,f,g),null)},
lup(d){var x=0,w=B.ah(y.H),v,u,t
var $async$lup=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=d.a.c.c.mS()
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.mzu(new A.lvF(d,u),new A.lvH(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lup)
case 2:return B.af(null,w)}})
return B.ag($async$lup,w)},
p1D(d){return new A.lya(d)},
p8p(d){return new K.a4(new A.ms6(d),null)},
p06(d){var x,w,v,u,t=null,s=d.gj6(),r=d.c.a===G.qN?50:t,q=B.a([],y.P)
for(x=0;x<5;++x){w=N.xF[x]
v=M.acC(d,w)
u=w==="title"?3:2
q.push(new A.emG(d,u,w,"",t,v,w==="estimate"))}s=B.aM(s,y.G)
s=new A.emR(d,"",t,q,t,!0,new A.ll9(),s,r,Aq.ep,B.al(y.ax),$.a6())
s.JZ()
return s},
mzu(d,e,f,g,h,i){var x,w,v,u=null
if(B.X(g,C.a2,y.w).w.a.a<600){x=B.ay(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mAo(x,i))
return E.owZ(e,g,v==null?C.ay:v,w,i)}return E.bvF(u,new A.mAp(d,h,e,f,i),g,i)},
lLr(d,e,f){var x,w,v,u,t=null,s=E.Op(B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=K.a0(f,0,y.h),w=J.Q(x.a),x=x.b,v=new K.a1(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gG()):B.N(B.a_())
q.push(u.b.$1(u.a<f.length-1))}return B.h(B.a([s,E.byL(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
p3q(d){var x,w,v,u,t,s=null,r="Zeiterfassung",q=d.a.c,p=q.w,o=new D.e(q.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),n=B.a([],y.A)
for(x=y.D,w=0;w<2;++w){v=Af.eY[w]
u=new D.e(d.a.c.b.b)
n.push(new E.rP(v,[u.i("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.i("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],s,s,x))}t=E.nwj(q.gWj(),o,n,p,y.aG)
q=B.d(new D.e(d.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
q=E.b0Z(B.a([d.giP()],y.p),s,s,q)
return A.ahZ(d.jZ(new A.lS1(t,d,p)),s,1136,!0,q)},
ohS(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qR(u.at)
u=d.a.c.b.b
x=new D.e(u).i("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.SE(E.vR(B.aS(I.aac,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lLY(d),v,x,v),x)
w=H.R(B.J(v,v,v,new B.a5(!0,new K.a4(new A.lM_(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).i("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return H.C(B.a([x,w,E.SE(E.vR(B.aS(I.aad,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lM0(d),v,u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
p2P(a8,a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=a8.c
a7.toString
a7=E.cR(a7)
if(a7==null)a7=$.cO()
x=a8.c
x.toString
x=E.cR(x)
w=(x==null?$.cO():x).a
x=a8.a.c
v=x.at
u=x.mM(v)
x=a8.c
x.toString
x=B.S(x,C.z)
x=x==null?a6:x.gS()
t=(x==null?C.y:x).Z(1)>=1.6
if(u.length===0)return E.a4p(C.ay,F.aDB,a6,I.By,B.d(new D.e(a8.a.c.b.b).i("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6))
x=a8.a.c.q2(v,a9)
s=y.p
r=B.a([],s)
for(q=a8.a.c.nH(v),p=q.length,a7=a7.b.x,o=w.cW,n=y.R,m=w.cX,l=0;l<q.length;q.length===p||(0,B.F)(q),++l){k=q[l]
j=new D.e(a8.a.c.b.b).nG(k)
if(t)i="\n"
else i=a8.a.c.b.b===G.ab?"\u060c ":" \xb7 "
h=a8.a.c
h=new D.e(h.b.b).aP(h.hx(v)[B.b9(k)-1])
i=B.a([new B.bS(i+h,a6,a6,C.a3,a6,a6,a6,a6,a6,a6,new B.aH(!0,m,a6,a6,a6,a6,a6,C.aF,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6))],n)
h=B.a([],s)
for(g=C.d.gaM(u),f=new B.mm(g,new A.lLc(k));f.B();){e=g.gG().a
d=e[4]
a0=a8.a.c.b.b
a1=D.az(e[3],a0)
a0=new D.e(a0).fQ(e[5])
a2=new D.e(a8.a.c.b.b).fQ(e[1])
a3=a8.a.c
a4=a3.b.b===G.ab?"\u060c ":" \xb7 "
a3=a3.bR(e[4])
a5=t?"\n"+new D.e(a8.a.c.b.b).aP(e[1]-e[5]):""
e=t?a6:new B.M(new D.e(a8.a.c.b.b).aP(e[1]-e[5]),a6,a7.cH(o,W.a7),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6)
h.push(new E.Oo(new B.M(a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),new B.M(a0+"\u2013"+a2+a4+a3+a5,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),new A.KF(new A.bpg(d,a6),a6),e,a6,a6,!1,a6,a6,a6))}r.push(new E.a4j(new B.M(a6,new B.bS(j,i,a6,C.a3,a6,a6,a6,a6,a6,a6,a6),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),B.h(h,C.k,a6,C.b,C.j,0,C.c),!1,a6,k,a6))}return E.nRF(r,x,I.eUG,!0,new A.lLd(a8,v))},
p3I(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.l6(7,f)
for(x=0;x<7;++x)e[x]=B.V(B.ar(a0),B.au(a0),B.aG(a0)+x,0,0,0,0)
w=d.a.c.hx(a0)
v=y.s
u=B.a([],v)
for(f=K.a0(e,0,f),t=J.Q(f.a),f=f.b,s=new K.a1(t,f);s.B();){r=s.c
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
v.push(u===G.ab?G.ch[B.b9(o)-1]:new D.e(u).gcv()[B.b9(o)-1])}u=new D.e(d.a.c.b.b).i(j,i,h,g)
r=B.a([],y.av)
for(q=K.a0(w,0,y.S),n=J.Q(q.a),q=q.b,m=new K.a1(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gG()):B.N(B.a_())
r.push(new R.cH(l.a,l.b/60))}u=B.a([new R.dh(u,r)],y.c)
r=new D.e(d.a.c.b.b).i(j,i,h,g)
return B.J(k,k,k,new B.a5(!0,E.nRI(v,180*C.i.F(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
lMc(d){var x=0,w=B.ah(y.H),v,u,t
var $async$lMc=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=new B.aq(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.mzu(new A.lMO(u,d),new A.lMP(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lMc)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.eBK(t,new D.e(d.a.c.b.b).i("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.af(null,w)}})
return B.ag($async$lMc,w)},
ohT(d){return new A.lN9(d)},
p36(d){return new A.lNs(d)},
lR1(d){var x=0,w=B.ah(y.H),v
var $async$lR1=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.a9(E.bvF(null,new A.lRy(d),v,y.y),$async$lR1)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fh(G.bl)}return B.af(null,w)}})
return B.ag($async$lR1,w)},
lK6(d,e,f,g,h,i,j){return new A.lKT(e,f,i,d,h,g,j)},
p3c(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.cR(i)
if(i==null)i=$.cO()
x=y.Y
w=A.lLr(d,new D.e(d.a.c.b.b).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.lOX(d),new A.lOY(d,i.a.ef)],x))
i=d.a.c.b.b
v=new D.e(i).i("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.lK6(d,new D.e(i).i("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gDE(),new A.lP_(j),N.iT,j.a,y.Q)
t=new D.e(i).i("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.lLr(d,v,B.a([u,A.lK6(d,t,new A.lP0(d),new A.lP1(j),AD.xM,s,y.cb),A.lK6(d,new D.e(i).i("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lP2(),new A.lP3(j),G.ic,j.b,y.aa),A.lK6(d,new D.e(i).i("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.lP4(d),new A.lP5(j),AE.Hd,j.c,y.y)],x))
i=d.a.c.b.b
s=E.Op(B.d(new D.e(i).i(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=y.p
q=B.h(B.a([s,E.nS7(new A.lP6(d),5,60,5,new A.lP7(j),new D.e(i).i(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),t/60)],u),C.k,n,C.b,C.j,0,C.c)
t=new A.lQR(P.eC())
p=A.lLr(d,new D.e(d.a.c.b.b).i("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.lP8(d,t),new A.lPa(d,t)],x))
o=A.lLr(d,new D.e(d.a.c.b.b).i("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.lPb(d)],x))
x=B.d(new D.e(d.a.c.b.b).i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.ahZ(new K.a4(new A.lPc(w,q,o,r,p,d),n),n,1136,!0,E.b0Z(B.a([d.giP()],u),n,n,x))},
p9_(d,e,f){return E.nwn(d,new A.msE(f),new R.eB(C.q.cu(e,60),C.q.a5(e,60),0))},
nHm(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.y:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===G.ab?"\u060c ":" \xb7 "
return x},
nHn(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).cR(0)+new D.e(d.a.c.b.b).cR(e):new D.e(x.c.b.b).cR(e)},
p6g(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b0Z(B.a([E.SE(E.vR(B.aS(F.cK3,x,x,x,x,x,x,x,x,x,x,x,x,x),d.giy(),x,w,x),w),new K.cm(d.giP(),d.Q)],y.p),x,x,v)
return A.ahZ(d.jZ(new A.m8i(d)),x,1136,!0,v)},
p5q(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.as.a[7],i=k.jx("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gjg()
v=B.aN(w).l("aX<1>")
u=B.aM(new B.aX(w,new A.m0Q(j),v),v.l("ba.E"))
w=d.c
w.toString
w=E.cR(w)
t=(w==null?$.cO():w).a
w=d.c
w.toString
w=E.cR(w)
s=(w==null?$.cO():w).b
r=B.hX(d.a.c.as.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gS()
q=(w==null?C.y:w).Z(1)
w=new A.m0_(d,j,s,x,t)
v=d.a
if(x){p=v.c
o=new D.e(p.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")
n=o
o=p
p=n}else{p=v.c
o=new D.e(p.b.b).i("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
n=o
o=p
p=n}p=B.d(p,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
p=E.ePi(Ai.mv,p,I.Pz,x?I.aln:I.alo)
o=o.b
if(x){v.toString
v=o.b
v=D.az(i.b,v)}else{v.toString
v=new D.e(o.b).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")}o=x?t.cW:t.cX
m=y.p
o=B.a([new B.a7(C.C,l,l,p,l),B.d(v,N.jy,l,l,l,l,l,l,l,l,s.ch.u(o),l,l,l,l,l)],m)
if(x)o.push(B.d(d.a.c.bR(i.d)+A.nHm(d)+new D.e(d.a.c.b.b).oR(j.a),l,l,l,l,l,l,l,l,l,s.r.u(t.cX),l,l,l,l,l))
else{if(r!=null){v=r.a
v=v[1]===G.lw&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
o.push(B.d(new D.e(v.b.b).ln(r,v.bS(r.a[3])),l,l,l,l,l,l,l,l,l,s.r.u(t.cX),l,l,l,l,l))}else if(u.length===0)o.push(B.d(new D.e(d.a.c.b.b).i("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.r.u(t.cX),l,l,l,l,l))}if(x){v=d.a.c.hZ(G.ec)
o.push(M.i_(new A.m0R(d),d.a.c.a.f.$0(),v,y.k))}v=B.h(o,C.k,l,C.b,C.j,4,C.c)
p=d.a
if(k)k=w.$1(p.c.a.f.$0())
else{k=p.c.hZ(C.eW)
k=M.i_(new A.m0S(w),d.a.c.a.f.$0(),k,y.k)}return new K.a4(new A.m0T(d,u,new A.m11(x,d,q,u),x,E.ahW(B.h(B.a([v,k],m),C.k,l,C.cF,C.j,8,C.c),Ah.lv,l,l,l)),N.ja)},
p5O(d){var x=$.ds(),w=B.V(B.ar(x),B.au(x),B.aG(x)+(1-B.b9(x)),0,0,0,0)
return new K.a4(new A.m3K(d,d.a.c.jl(w),d.a.c.hx(w)),null)},
p51(d,e){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.as.a[7]
p=p==null?r:p.b
x=e.a
w=q.bR(e.d)
q=d.a.c.b.b
v=y.O
u=e.y
t=B.d(D.az(e.b,q),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
q=p===x?B.J(r,r,r,F.fti,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(q).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cT(B.J(r,r,u,E.wY(new B.a5(!0,new A.KF(new A.c_O(u,r),new K.aB("today-plan-lead-"+x,v)),r),new A.lZL(d,e),!1,r,r,s,t,q,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new K.aB("plan-"+x,v))},
nmr(d){var x=0,w=B.ah(y.l),v
var $async$nmr=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9(E.ore(),$async$nmr)
case 3:v=new A.bUv(d,null)
x=1
break
case 1:return B.af(v,w)}})
return B.ag($async$nmr,w)},
nJU(d){return A9.Ab(new A.mB2(d),C.ae,null,C.ae,y.H)},
c3h:function c3h(d,e,f){this.c=d
this.d=e
this.a=f},
c3A:function c3A(){var _=this
_.e=_.d=$
_.c=_.a=null},
iMT:function iMT(d){this.a=d},
iMU:function iMU(d){this.a=d},
iOW:function iOW(d){this.a=d},
iOX:function iOX(d){this.a=d},
iND:function iND(d,e){this.a=d
this.b=e},
iNE:function iNE(d,e,f){this.a=d
this.b=e
this.c=f},
iMf:function iMf(d,e){this.a=d
this.b=e},
iMg:function iMg(d,e,f){this.a=d
this.b=e
this.c=f},
iLB:function iLB(d,e){this.a=d
this.b=e},
iOk:function iOk(d,e,f){this.a=d
this.b=e
this.c=f},
iNY:function iNY(d,e){this.a=d
this.b=e},
iUg:function iUg(d){this.a=d},
iTU:function iTU(d,e){this.a=d
this.b=e},
iU6:function iU6(){},
iRN:function iRN(d){this.a=d},
iRC:function iRC(d,e){this.a=d
this.b=e},
iRD:function iRD(d,e){this.a=d
this.b=e},
iRE:function iRE(d,e){this.a=d
this.b=e},
iRJ:function iRJ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iPz:function iPz(d,e){this.a=d
this.b=e},
iPA:function iPA(d,e){this.a=d
this.b=e},
iRF:function iRF(d,e){this.a=d
this.b=e},
iRG:function iRG(d,e){this.a=d
this.b=e},
iRH:function iRH(d,e){this.a=d
this.b=e},
iRK:function iRK(d,e){this.a=d
this.b=e},
iRL:function iRL(d,e){this.a=d
this.b=e},
iRM:function iRM(d){this.a=d},
aZP:function aZP(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
esi:function esi(){this.d=$
this.c=this.a=null},
mfr:function mfr(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
meW:function meW(d){this.a=d},
meT:function meT(d,e){this.a=d
this.b=e},
meU:function meU(d){this.a=d},
meV:function meV(d,e,f){this.a=d
this.b=e
this.c=f},
ksc:function ksc(d){this.a=d},
lG7:function lG7(d){this.a=d},
lG6:function lG6(d){this.a=d},
lFE:function lFE(d){this.a=d},
lFp:function lFp(d){this.a=d},
lFa:function lFa(d){this.a=d},
lEX:function lEX(d){this.a=d},
lEW:function lEW(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lEU:function lEU(){},
lET:function lET(d,e){this.a=d
this.b=e},
lDT:function lDT(d,e){this.a=d
this.b=e},
lEV:function lEV(d){this.a=d},
lyw:function lyw(d){this.a=d},
lAa:function lAa(){},
lxR:function lxR(d){this.a=d},
lBG:function lBG(){},
lBK:function lBK(d){this.a=d},
lD3:function lD3(d){this.a=d},
lBz:function lBz(d){this.a=d},
lD4:function lD4(d){this.a=d},
lD5:function lD5(d){this.a=d},
lD6:function lD6(d){this.a=d},
lBy:function lBy(){},
lD7:function lD7(d,e){this.a=d
this.b=e},
lBx:function lBx(d){this.a=d},
lD8:function lD8(d,e){this.a=d
this.b=e},
lBw:function lBw(d){this.a=d},
lD9:function lD9(d,e){this.a=d
this.b=e},
lBv:function lBv(d){this.a=d},
lDa:function lDa(d){this.a=d},
lDc:function lDc(d,e){this.a=d
this.b=e},
lp8:function lp8(d,e){this.a=d
this.b=e},
lp9:function lp9(d,e,f){this.a=d
this.b=e
this.c=f},
loF:function loF(d,e,f){this.a=d
this.b=e
this.c=f},
lpa:function lpa(d,e){this.a=d
this.b=e},
lnE:function lnE(d){this.a=d},
lnF:function lnF(){},
lnG:function lnG(d,e,f){this.a=d
this.b=e
this.c=f},
lna:function lna(d,e,f){this.a=d
this.b=e
this.c=f},
lnH:function lnH(d,e){this.a=d
this.b=e},
lnI:function lnI(d,e){this.a=d
this.b=e},
lpG:function lpG(d){this.a=d},
lzU:function lzU(d,e){this.a=d
this.b=e},
lzI:function lzI(d,e){this.a=d
this.b=e},
lzm:function lzm(d){this.a=d},
lz9:function lz9(d,e){this.a=d
this.b=e},
lzo:function lzo(d,e,f){this.a=d
this.b=e
this.c=f},
lwO:function lwO(d,e){this.a=d
this.b=e},
lwy:function lwy(d){this.a=d},
lwz:function lwz(d){this.a=d},
lw2:function lw2(d){this.a=d},
lu_:function lu_(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
ltm:function ltm(d){this.a=d},
lrA:function lrA(d){this.a=d},
ltn:function ltn(d){this.a=d},
lry:function lry(d){this.a=d},
lto:function lto(d){this.a=d},
lrx:function lrx(d){this.a=d},
lrH:function lrH(d){this.a=d},
lrw:function lrw(d){this.a=d},
lrI:function lrI(d){this.a=d},
lrv:function lrv(d){this.a=d},
lrJ:function lrJ(d){this.a=d},
lru:function lru(d){this.a=d},
lrK:function lrK(d){this.a=d},
lrt:function lrt(d){this.a=d},
lya:function lya(d){this.a=d},
lvH:function lvH(d,e){this.a=d
this.b=e},
lvj:function lvj(d,e){this.a=d
this.b=e},
luN:function luN(d,e){this.a=d
this.b=e},
luA:function luA(d,e){this.a=d
this.b=e},
lvF:function lvF(d,e){this.a=d
this.b=e},
lvl:function lvl(d,e){this.a=d
this.b=e},
lvm:function lvm(d,e,f){this.a=d
this.b=e
this.c=f},
luP:function luP(d){this.a=d},
ms6:function ms6(d){this.a=d},
emR:function emR(d,e,f,g,h,i,j,k,l,m,n,o){var _=this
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
ll9:function ll9(){},
emG:function emG(d,e,f,g,h,i,j){var _=this
_.Q=d
_.f=e
_.a=f
_.b=g
_.c=h
_.d=i
_.e=j},
mAo:function mAo(d,e){this.a=d
this.b=e},
mAp:function mAp(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mzT:function mzT(d,e){this.a=d
this.b=e},
mzU:function mzU(d){this.a=d},
brj:function brj(d,e,f){this.c=d
this.d=e
this.a=f},
lS1:function lS1(d,e,f){this.a=d
this.b=e
this.c=f},
lRH:function lRH(d,e,f){this.a=d
this.b=e
this.c=f},
lLY:function lLY(d){this.a=d},
lM_:function lM_(d,e){this.a=d
this.b=e},
lM0:function lM0(d){this.a=d},
lLd:function lLd(d,e){this.a=d
this.b=e},
lLc:function lLc(d){this.a=d},
lN9:function lN9(d){this.a=d},
lMP:function lMP(d,e){this.a=d
this.b=e},
lMO:function lMO(d,e){this.a=d
this.b=e},
lMo:function lMo(d,e){this.a=d
this.b=e},
lNs:function lNs(d){this.a=d},
lRy:function lRy(d){this.a=d},
lRe:function lRe(d){this.a=d},
lRg:function lRg(d){this.a=d},
lKT:function lKT(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lKC:function lKC(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lKo:function lKo(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lKd:function lKd(d,e){this.a=d
this.b=e},
lKn:function lKn(d,e,f){this.a=d
this.b=e
this.c=f},
lKe:function lKe(d,e){this.a=d
this.b=e},
lOX:function lOX(d){this.a=d},
lOY:function lOY(d,e){this.a=d
this.b=e},
lP_:function lP_(d){this.a=d},
lOw:function lOw(d,e){this.a=d
this.b=e},
lP0:function lP0(d){this.a=d},
lP1:function lP1(d){this.a=d},
lOv:function lOv(d,e){this.a=d
this.b=e},
lP2:function lP2(){},
lP3:function lP3(d){this.a=d},
lOu:function lOu(d,e){this.a=d
this.b=e},
lP4:function lP4(d){this.a=d},
lP5:function lP5(d){this.a=d},
lOt:function lOt(d,e){this.a=d
this.b=e},
lP6:function lP6(d){this.a=d},
lP7:function lP7(d){this.a=d},
lOs:function lOs(d,e){this.a=d
this.b=e},
lQR:function lQR(d){this.a=d},
lP8:function lP8(d,e){this.a=d
this.b=e},
lPa:function lPa(d,e){this.a=d
this.b=e},
lPb:function lPb(d){this.a=d},
lPc:function lPc(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aY6:function aY6(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
ccU:function ccU(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jRu:function jRu(d){this.a=d},
jRl:function jRl(d,e){this.a=d
this.b=e},
aWQ:function aWQ(d,e){this.c=d
this.a=e},
c42:function c42(){this.d=$
this.c=this.a=null},
iXr:function iXr(d){this.a=d},
iX7:function iX7(d){this.a=d},
iWE:function iWE(d,e){this.a=d
this.b=e},
iX9:function iX9(d){this.a=d},
iWD:function iWD(d,e){this.a=d
this.b=e},
iXa:function iXa(d){this.a=d},
iWB:function iWB(d,e){this.a=d
this.b=e},
msE:function msE(d){this.a=d},
m8i:function m8i(d){this.a=d},
m7j:function m7j(d){this.a=d},
m6Q:function m6Q(d){this.a=d},
m6O:function m6O(d){this.a=d},
m6R:function m6R(){},
m6S:function m6S(d){this.a=d},
m6T:function m6T(d){this.a=d},
m6U:function m6U(d,e){this.a=d
this.b=e},
m6V:function m6V(d){this.a=d},
m54:function m54(d){this.a=d},
m6W:function m6W(d){this.a=d},
m6X:function m6X(d,e){this.a=d
this.b=e},
m53:function m53(d,e){this.a=d
this.b=e},
m6Y:function m6Y(d,e){this.a=d
this.b=e},
m6Z:function m6Z(d){this.a=d},
m7D:function m7D(){},
m0Q:function m0Q(d){this.a=d},
m11:function m11(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m1D:function m1D(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m1r:function m1r(d){this.a=d},
m1s:function m1s(d,e){this.a=d
this.b=e},
m0_:function m0_(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m0R:function m0R(d){this.a=d},
m0S:function m0S(d){this.a=d},
m0T:function m0T(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m3K:function m3K(d,e,f){this.a=d
this.b=e
this.c=f},
m3A:function m3A(d){this.a=d},
m3s:function m3s(d){this.a=d},
lZL:function lZL(d,e){this.a=d
this.b=e},
KF:function KF(d,e){this.c=d
this.a=e},
bpg:function bpg(d,e){this.c=d
this.a=e},
jYk:function jYk(d){this.a=d},
dKj:function dKj(d){this.a=d},
c_O:function c_O(d,e){this.c=d
this.a=e},
clw:function clw(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
bro:function bro(d,e,f){this.c=d
this.e=e
this.a=f},
et5:function et5(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
mi7:function mi7(){},
duA:function duA(d,e,f){this.c=d
this.d=e
this.a=f},
iEw:function iEw(d,e){this.a=d
this.b=e},
bus:function bus(d,e,f,g,h,i){var _=this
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
mo2:function mo2(){},
mnL:function mnL(d){this.a=d},
mnq:function mnq(d){this.a=d},
mnr:function mnr(d){this.a=d},
mns:function mns(d){this.a=d},
moJ:function moJ(d,e){this.a=d
this.b=e},
mmm:function mmm(d){this.a=d},
mm4:function mm4(d){this.a=d},
mm6:function mm6(d){this.a=d},
mm7:function mm7(d){this.a=d},
mm5:function mm5(d){this.a=d},
eho:function eho(d){this.a=d},
aW1:function aW1(d,e,f,g){var _=this
_.d=d
_.e=e
_.f=f
_.a=g},
dzC:function dzC(d,e){this.c=d
this.a=e},
bUv:function bUv(d,e){this.c=d
this.a=e},
eh1:function eh1(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kZX:function kZX(d){this.a=d},
kZY:function kZY(d){this.a=d},
kZZ:function kZZ(d){this.a=d},
kZV:function kZV(d){this.a=d},
kZW:function kZW(d){this.a=d},
kZU:function kZU(d,e){this.a=d
this.b=e},
kZT:function kZT(d){this.a=d},
kZS:function kZS(d){this.a=d},
mB2:function mB2(d){this.a=d},
cq7:function cq7(d,e){this.c=d
this.a=e},
cui:function cui(){},
nRV(d){return new E.byH(d,null)},
nwg(d,e,f,g,h,i){return new E.SC(i,f,g,d,h,!0,e,null,null,null)},
ahZ(d,e,f,g,h){return new E.SB(d,h,e,g,f,null)}},F,E,I,Aw,A6,A7,Z,Ax,Ay,Az,AA,AB,AC,AD,AE,AF
J=c[1]
B=c[0]
C=c[2]
A8=c[915]
K=c[354]
S=c[301]
T=c[371]
W=c[364]
U=c[353]
A9=c[341]
D=c[237]
Aa=c[186]
M=c[233]
N=c[899]
Ab=c[345]
X=c[275]
P=c[192]
Ac=c[218]
G=c[896]
A_=c[555]
Ad=c[337]
Y=c[437]
Ae=c[346]
Q=c[217]
Af=c[906]
Ag=c[284]
A0=c[180]
V=c[209]
Ah=c[937]
Ai=c[935]
A1=c[936]
R=c[330]
Aj=c[911]
Ak=c[174]
A2=c[314]
A3=c[365]
Al=c[909]
Am=c[961]
A4=c[305]
An=c[254]
O=c[357]
Ao=c[342]
Ap=c[224]
Aq=c[484]
Ar=c[313]
A5=c[223]
As=c[269]
At=c[230]
Au=c[202]
H=c[351]
L=c[369]
Av=c[948]
A=a.updateHolder(c[33],A)
F=c[955]
E=c[59]
I=c[508]
Aw=c[957]
A6=c[958]
A7=c[960]
Z=c[959]
Ax=c[595]
Ay=c[215]
Az=c[165]
AA=c[125]
AB=c[962]
AC=c[956]
AD=c[963]
AE=c[964]
AF=c[176]
A.c3h.prototype={
p(){return new A.c3A()}}
A.c3A.prototype={
geo(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.az(x.ax.c.b,w)
v=this.d=new H.cA(new B.dH(w,C.cM,C.bH),$.a6())}return v},
gj1(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.az(x.ax.c.c,w)
v=this.e=new H.cA(new B.dH(w,C.cM,C.bH),$.a6())}return v},
m(){var x=this.geo(),w=$.a6()
x.k1$=w
x.id$=0
x=this.gj1()
x.k1$=w
x.id$=0
this.R()},
cmk(){var x,w=this,v=null,u=w.a
if(u.c.a.c.oM(u.d).length===0)return E.a4p(C.ay,F.dEd,v,I.By,B.d(new D.e(w.a.c.a.c.b.b).i("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.cR(u)
if(x==null)x=$.cO()
u=w.a
return new M.rd(u.c.a.c,u.d,new A.iMT(x),new A.iMU(w),N.lO,v)},
cmr(){return new Ap.rk(new A.iOW(this),new A.iOX(this),null)},
ci(){var x=0,w=B.ah(y.H),v=this
var $async$ci=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.a.c.bO(),$async$ci)
case 2:if(e&&v.c!=null)v.a.c.a.c.cY(null)
return B.af(null,w)}})
return B.ag($async$ci,w)},
di(d){return this.cRP(d)},
kC(){return this.di(null)},
cRP(d){var x=0,w=B.ah(y.H),v,u=this,t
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
cml(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.c
p.toString
x=E.cR(p)
if(x==null)x=$.cO()
p=d.c
w=D.az(p,r.a.c.a.c.b.b)
v=p.a
u=D.m3(v[0])===G.dX?AC.afg:q
u=B.a([new E.b18(d.r,w,1.3333333333333333,Y.iq,u,q)],y.p)
if(D.m3(v[0])===G.dX&&!(d.w<1))u.push(B.aS(I.aae,q,q,x.a.cX,q,q,q,q,q,q,q,20,q,q))
w=d.w
v=w<1
if(v)u.push(E.nwf(24,q,w))
t=r.a.c.a.c.b.b
p=B.d(D.az(p,t),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
if(v)w=new D.e(t).pC(w)
else{w=new D.e(t).jS(d.d)
t=r.a.c.a.c
s=t.b.b===G.ab?"\u060c ":" \xb7 "
t=w+s+t.bS(d.e)
w=t}w=B.d(w,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
t=v?E.vR(F.dEF,new A.iND(r,d),q,new D.e(r.a.c.a.c.b.b).i("Cancel upload","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0641\u0639","\u30a2\u30c3\u30d7\u30ed\u30fc\u30c9\u3092\u4e2d\u6b62","Hochladen abbrechen"),q):q
s=v?q:new A.iNE(r,e,d)
return E.wY(new B.a5(!0,new B.u(64,q,new B.ac(C.H,q,C.a_,C.m,u,q),q),q),s,!1,!v,F.exD,w,p,t,q)},
cmj(d,e){var x,w,v,u,t=this,s=t.a.c.a.c.p_(d.a),r=B.a([],y.J)
for(x=s.length,w=0;w<s.length;s.length===x||(0,B.F)(s),++w){v=s[w]
if(!(v.w<1))r.push(v)}x=B.a([new M.qw(new A.iMf(t,d),new A.iMg(t,e,d),null)],y.p)
for(u=s.length,w=0;w<s.length;s.length===u||(0,B.F)(s),++w)x.push(t.cml(s[w],r))
return B.h(x,C.k,null,C.b,C.j,8,C.c)},
cmq(d,e){var x=this.c
x.toString
return E.bvF(null,new A.iOk(this,d,e),x,y.H)},
cmn(d){var x,w,v=this,u=v.a.c.a.c.jW(d.a)
if(u==null||v.c==null)return
x=v.a.c.gej()
w=v.c
w.toString
x=$.aF.CW$.x.v(0,x.c)
if(x==null)x=w
w=v.a.c.a.c.b.b
E.eBK(x,new D.e(w).pl(D.az(d.c,w)),new D.e(v.a.c.a.c.b.b).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.iNY(v,u))},
h(d){return new B.bf(new A.iUg(this),null,this.a.c.a.c,null)}}
A.aZP.prototype={
p(){return new A.esi()},
k0(d){return this.f.$1(d)}}
A.esi.prototype={
gdZ(){var x=this.d
return x===$?this.d=Ar.mP(this.a.e):x},
m(){var x=this.gdZ(),w=x.c
w.k1$=$.a6()
w.id$=0
x.cL()
this.R()},
cmo(d){var x,w,v,u,t,s,r=null,q=this.c
q.toString
x=E.cR(q)
if(x==null)x=$.cO()
q=this.a.c.b.b
w=d.r
if(w!=null)return new E.b18(w,D.az(d.c,q),1.3333333333333333,Y.i4,r,r)
w=d.c
v=D.az(w,q)
u=x.a
w=D.m3(w.a[0])===G.dX?I.aae:I.aC7
w=B.aS(w,r,r,u.to,r,r,r,r,r,r,r,40,r,r)
t=M.v8(d)
s=q===G.ab?"\u060c ":" \xb7 "
return B.J(r,r,r,new B.aC(u.x2,!0,B.O(B.h(B.a([w,B.d(t+s+new D.e(q).i("No preview","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0639\u0627\u064a\u0646\u0629","\u30d7\u30ec\u30d3\u30e5\u30fc\u306a\u3057","Keine Vorschau"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)],y.p),C.h,r,C.b,C.f,8,C.c),r,r),r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,v,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r)},
h(d){var x=this,w=x.a,v=w.c,u=v.b.b,t=w.d,s=A5.n8(d,300,32,960)
w=x.gdZ()
return new Q.tU(w,x.a.d.length,new B.bf(new A.mfr(x,t,new D.e(u),s,v),null,w,null),null)}}
A.emR.prototype={
gmg(){return this.RG}}
A.emG.prototype={
gda(){return M.acB(new D.e(this.Q.b.b),this.a)}}
A.brj.prototype={
h(d){var x,w=null
if(this.c){x=E.cR(d)
x=new B.iW(C.p,C.p,new B.aw((x==null?$.cO():x).a.ch,1,C.N,-1),C.p)}else x=w
return new B.aj(new B.am(w,w,x,w,w,w,w,C.V),C.cI,this.d,w)}}
A.aY6.prototype={
p(){return new A.ccU(this.$ti.l("ccU<1>"))}}
A.ccU.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nS5(t,w.e,new A.jRu(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aWQ.prototype={
p(){return new A.c42()}}
A.c42.prototype={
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
h(d){return new B.bf(new A.iXr(this),null,this.gc9(),null)}}
A.KF.prototype={
h(d){return B.b8(B.O(B.bu(this.c,Aw.LB),null,null),24,null)}}
A.bpg.prototype={
h(d){var x,w,v=E.cR(d)
if(v==null)v=$.cO()
x=C.d.ec(G.bi,new A.jYk(this))
w=x<0?0:x
return B.b8(new B.aC(E.bve(v.a,w),!0,null,null),12,null)}}
A.dKj.prototype={
h(d){var x=null,w=E.cR(d)
if(w==null)w=$.cO()
return B.b8(new B.aj(new H.bn(w.a.co,x,x,x,new B.m4(0,C.p)),C.S,x,x),10,x)}}
A.c_O.prototype={
h(d){var x,w,v=null,u=E.cR(d),t=(u==null?$.cO():u).a
u=this.c
x=u?t.ry:v
w=u?v:Ag.e_(t.ry,-1,C.N,1)
u=u?new E.byy(!0,t.R8,v,v):v
return B.b8(new B.aj(new B.am(x,v,w,C.yH,v,v,v,C.V),C.S,u,v),16,v)}}
A.clw.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.cR(d)
if(q==null)q=$.cO()
x=q.b
w=s.d
v=s.e
u=q.a.cX
t=y.p
return E.ahW(new B.a5(!0,B.h(B.a([H.C(B.a([B.aS(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new H.at(1,C.R,B.d(w,r,r,r,r,r,r,r,r,r,x.a.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.CW.de(W.a7),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),r),r,s.f,w+", "+v,r)}}
A.bro.prototype={
y_(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=K.a0(x,0,y.h),v=J.Q(w.a),w=w.b,u=new K.a1(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gG()):B.N(B.a_())
r.push(t.b.$1(t.a<x.length-1))}return E.byL(r,null,s)},
rE(){return this.y_(!0)},
h(d){var x=null
return B.h(B.a([E.Op(B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),this.y_(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.et5.prototype={
h(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=E.cR(a8)
if(a7==null)a7=$.cO()
x=a7.a
w=$.ds()
v=B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0)
u=this.d
t=C.q.cu(C.d.aO(u,480,new A.mi7())+479,480)*480
s=this.c
r=a7.b.a
q=x.cX
p=B.d(s.aP(t),a6,a6,a6,a6,a6,a6,a6,a6,a6,r.u(q),a6,a6,a6,a6,a6)
o=y.p
n=B.a([],o)
for(u=K.a0(u,0,y.S),m=J.Q(u.a),u=u.b,l=new K.a1(m,u),k=y.O,j=this.e,i=x.cW,h=s.a===G.ab,g=w.a,f=w.b,w=w.c;l.B();){e=l.c
e=e>=0?new B.v(u+e,m.gG()):B.N(B.a_())
d=e.a
a0=e.b
e=B.V(B.ar(v),B.au(v),B.aG(v)+d,0,0,0,0)
e=s.gcv()[B.b9(e)-1]
a1=s.aP(a0)
a2=""+d
a3=B.V(B.ar(v),B.au(v),B.aG(v)+d,0,0,0,0)
a3=a3.a===g&&a3.b===f&&a3.c===w
if(j){a4=B.V(B.ar(v),B.au(v),B.aG(v)+d,0,0,0,0)
a4=(h?G.ch[B.b9(a4)-1]:s.gcv()[B.b9(a4)-1])[0]}else{a4=B.V(B.ar(v),B.au(v),B.aG(v)+d,0,0,0,0)
a4=h?G.ch[B.b9(a4)-1]:s.gcv()[B.b9(a4)-1]}a5=B.V(B.ar(v),B.au(v),B.aG(v)+d,0,0,0,0)
a2=B.h(B.a([new H.bt(1,C.aa,new A.duA(a0/t,a3,new K.aB("today-day-slot-"+a2,k)),a6),new B.M(a4,a6,r.ze(a5.a===g&&a5.b===f&&a5.c===w?i:q,0),a6,a6,a6,a6,a6,a6,a6,1,a6,a6,a6,a6,a6,new K.aB("today-day-label-"+a2,k))],o),C.h,a6,C.b,C.j,8,C.c)
n.push(new H.bt(1,C.aa,new B.dl(new B.fP(a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,e+", "+a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6,a6,a6,a6),!1,!1,a6,!0,!1,a2,a6),a6))}return E.ahW(B.h(B.a([p,H.R(H.C(n,C.k,A6.B3,C.b,C.j,0,a6,a6),1)],o),C.k,a6,C.b,C.j,4,C.c),N.jb,a6,a6,a6)}}
A.duA.prototype={
h(d){var x=E.cR(d)
return new K.a4(new A.iEw(this,(x==null?$.cO():x).a),null)}}
A.bus.prototype={
gej(){var x=this.d
return x===$?this.d=Aa.Ae(new A.mo2()):x},
grK(){var x,w=this,v=w.f
if(v===$){x=A.p06(w.a.c)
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
return B.a9(E.bvF(null,new A.mnL(r),p,y.y),$async$bO)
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
bq(d){return this.bpq(d)},
bpq(d){var x=0,w=B.ah(y.H),v,u=this,t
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
d3(d){return this.cNJ(d)},
cNJ(d){var x=0,w=B.ah(y.H),v=this,u,t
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
if(w.f)if(!x.w)if(w.r===G.d_){w=w.ax
w=(w==null?null:w.ghW())===!0&&x.a.c.jE()}else w=v
else w=v
else w=v
if(w){Ac.wV()
w=x.gej()
v=x.c
v.toString
w=$.aF.CW$.x.v(0,w.c)
if(w==null)w=v
E.eBK(w,new D.e(x.a.c.b.b).i("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
ek(){var x=0,w=B.ah(y.H),v=this,u
var $async$ek=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.bq(G.bl),$async$ek)
case 2:if(v.c!=null&&v.a.c.r===G.bl){u=v.a.c
u.fh(G.bl)
u.cy=0
u.V()}return B.af(null,w)}})
return B.ag($async$ek,w)},
ii(){var x,w,v,u,t,s,r,q=this,p=q.a.c
if(!p.f||q.w||p.cy!=null)return
x=q.c
x.toString
p=new D.e(p.b.b).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.K)
for(v=0;v<4;++v){u=G.bJ[v]
t=new D.e(q.a.c.b.b)
w.push(new E.Lf([t.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],new A.moJ(q,u),null,C.ap))}w.push(new E.Lf(new D.e(q.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.ohT(q),null,C.ap))
w.push(new E.Lf(new D.e(q.a.c.b.b).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.giy(),null,C.ap))
t=q.a.c
if(t.ax!=null){t=new D.e(t.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.eC()
w.push(new E.Lf(t,q.gir(),X.iI(s,new B.cI(C.cV,!P.eC(),!1,!1,r,C.aP),!0),C.ap))}E.ox_(x,w,p)},
giP(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.X(r,C.a2,y.w).w
x=u.glf()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).i(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.SE(E.vR(B.aS(I.TR,t,t,t,t,t,t,t,t,t,t,t,t,t),x,t,r,t),r)}else{r=new D.e(w.c.b.b).i(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.eC()
v=r+"  "+X.iI(w,new B.cI(C.fl,!P.eC(),!1,!1,v,C.aP),!0)
v=E.SE(E.vR(B.aS(F.cKa,t,t,t,t,t,t,t,t,t,t,t,t,t),x,t,v,t),v)
r=v}return r},
jZ(d){var x,w,v,u,t=null,s=this.a.c
switch(s.Q.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).i("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).i("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.a4p(B.a([E.l1(B.d(R.T(v).gi2(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,F.dF2,!1,t,s.ge0(),!1)],y.p),t,x,I.Py,w)
s=w
break
case 0:s=new D.e(s.b.b).i("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(F.blJ)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bf(new A.mmm(this),null,this.a.c,null)}}
A.eho.prototype={
h(d){var x,w=null,v=E.cR(d)
if(v==null)v=$.cO()
x=v.a
return B.J(w,w,w,H.C(B.a([B.b8(new B.aC(x.x1,!0,B.O(B.aS(F.cKm,w,w,x.RG,w,w,w,w,w,w,w,20,w,w),w,w),w),32,w),new H.at(1,C.R,B.d("Stint",w,w,w,w,w,w,w,w,w,v.b.at,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,12,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aW1.prototype={
h(d){var x,w=null
if(this.f){x=E.cR(d)
x=S.dV(w,w,new B.aE((x==null?$.cO():x).a.b,y.x),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,T.aJ,w,w)}else x=w
return new B.a5(!0,new E.YV(this.d,w,this.e,x,w),w)}}
A.dzC.prototype={
h(d){var x=null,w=E.cR(d)
if(w==null)w=$.cO()
return B.J(x,x,x,new B.n(A_.dR,B.d(this.c,x,x,x,x,x,x,x,x,x,w.b.r.u(w.a.ef),x,x,x,x,x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)}}
A.bUv.prototype={
p(){return new A.eh1(new B.aq(null,y.t))}}
A.eh1.prototype={
gfC(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pf()
w=M.v_(x,v.a.c,$.oCU())
w.dt()
v.d!==$&&B.aL()
v.d=w
u=w}return u},
m(){this.gfC().m()
this.R()},
h(d){return new B.bf(new A.kZX(this),null,this.gfC().b,null)}}
A.cq7.prototype={
p(){var x=null,w=y.cl
return new A.bus(new H.cA(L.bx,$.a6()),new B.aq(x,y.r),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w))}}
A.cui.prototype={
m(){this.RG.a4(this.gFG())
this.cL()}}
var z=a.updateTypes(["~(f5)","Oo(y)","y(by)","Lg(c)","~()","eH(c,B)","~(eB?)","b4<~>()","l(by)","a4()","Z_<~>(b(c))","Lg(c,b?)","a4(c,b?)","kq<l>(c,B)","brj(c)","ahY(c,+comment,opensDay,position(+at,id,person,status,task,text(aZ,l,l,e7?,l,+(l,l,l,l)),y,jg))","SB(c)","bb(c,cA,~()?)","~(W<ep>)","b1c()","cm(c,x)","b15(c,y)","ai8(c,~(),y)","b17(c)","ew(c,b?)","~(e0)","~(e2)","~(W<dA>)","~(U<dA>)","fj(c)","~(~(f5))","hE(c,b?)","aZP(c)","ko<a8?>(c,b?)","b4<~>([l?])","aWQ(c)","~(W<er>)","~(eY)","l(ef)","~(ef)","l(t,fp)","b(c,by)","b4<~>(by)","~(fN)","a4s(b)","ahV(c,b?)","SD(dF)","ew(c,B)"])
A.iMT.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.a.u(w.a.cX),C.a1,x,x,x,x)},
$S:62}
A.iMU.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.az(t[5],u)
x=t[2]
w=x==="maya"?O.ck:O.fc
x=v.bS(x)
v=t[0]
return E.oGu(null,e.c,x,w,t[3],u,v)},
$S:z+15}
A.iOW.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mh(x.d,d)},
$S:1}
A.iOX.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return H.C(B.a([H.R(E.a4q(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).i(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(t).i(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x),1),E.vR(F.dFv,f,x,new D.e(t).i("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cw,x,C.b,C.j,8,x,x)},
$S:z+17}
A.iND.prototype={
$0(){return this.a.a.c.a.c.jW(this.b.a)},
$S:0}
A.iNE.prototype={
$0(){var x=this.b
return this.a.cmq(x,C.d.dU(x,this.c))},
$S:0}
A.iMf.prototype={
$1(d){return this.a.a.c.a.c.mf(this.b.a,d)},
$S:97}
A.iMg.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c.a.c.b.b,u=new D.e(v).i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),t=!this.b?new D.e(v).i("Drop files here, or add them from your device.","\u0623\u0641\u0644\u062a \u0627\u0644\u0645\u0644\u0641\u0627\u062a \u0647\u0646\u0627 \u0623\u0648 \u0623\u0636\u0641\u0647\u0627 \u0645\u0646 \u062c\u0647\u0627\u0632\u0643.","\u3053\u3053\u306b\u30d5\u30a1\u30a4\u30eb\u3092\u30c9\u30ed\u30c3\u30d7\u3059\u308b\u304b\u3001\u30c7\u30d0\u30a4\u30b9\u304b\u3089\u8ffd\u52a0\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Dateien hier ablegen oder vom Ger\xe4t hinzuf\xfcgen."):new D.e(v).i("Proofs and photos from the site.","\u0646\u0645\u0627\u0630\u062c \u0648\u0635\u0648\u0631 \u0645\u0646 \u0627\u0644\u0645\u0648\u0642\u0639.","\u6821\u6b63\u5237\u308a\u3084\u73fe\u5730\u306e\u5199\u771f\u306a\u3069\u3002","Korrekturen und Fotos vom Ort.")
return E.nRT(B.d(new D.e(v).i("Add files","\u0625\u0636\u0627\u0641\u0629 \u0645\u0644\u0641\u0627\u062a","\u30d5\u30a1\u30a4\u30eb\u3092\u8ffd\u52a0","Dateien hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),e,C.ap,t,u,new A.iLB(w,this.c),x)},
$S:z+21}
A.iLB.prototype={
$0(){return this.a.a.c.a.c.nC(this.b.a)},
$S:0}
A.iOk.prototype={
$1(d){var x=this.a
return new A.aZP(x.a.c.a.c,this.b,this.c,x.gcmm(),null)},
$S:z+32}
A.iNY.prototype={
$0(){var x=this.a.a.c.a.c,w=x.a
w.ps(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.iUg.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.ax
if(v==null||v.c.a!==w.d)return C.ai
return new B.bf(new A.iTU(x,v),null,v,null)},
$S:11}
A.iTU.prototype={
$2(c2,c3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0="Task details",a1="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a2="Comments",a3="\u0627\u0644\u062a\u0639\u0644\u064a\u0642\u0627\u062a",a4="Kommentare",a5="Estimate (minutes)",a6="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a7="Sch\xe4tzung (Minuten)",a8="Priority",a9="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",b0="Priorit\xe4t",b1=this.a,b2=this.b,b3=b1.a.c.a.c.pB(b2.c.a),b4=B.X(c2,C.a2,y.w).w.a.a<600,b5=b2.b,b6=!b5,b7=b6&&b1.a.c.a.c.x===G.h0,b8=b2.c,b9=b2.d?b2.ju(new D.e(b1.a.c.a.c.b.b)):C.dH,c0=new A.iU6(),c1=b1.a
if(b5){b5=c1.c
x=new D.e(b5.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe")
w=x
x=b5
b5=w}else{b5=c1.c
x=new D.e(b5.a.c.b.b).i(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
w=x
x=b5
b5=w}b5=E.b0Z(C.ay,b1.giC(),d,B.d(b5,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
if(b7)c1=b1.cmr()
else{c1.toString
c1=x.c
c1.toString
x=P.eC()
x=X.iI(c1,new B.cI(C.cV,!P.eC(),!1,!1,x,C.aP),!0)
c1=b2.ghW()?b1.a.c.gir():d
x=E.SE(E.Dp(!1,B.d(new D.e(b1.a.c.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),F.dEz,!1,d,c1,!1),x)
c1=x}x=y.p
v=B.a([],x)
if(b6&&!b4){u=b1.a.c.a.c
t=b2.a
v.push(E.nRJ(B.a([new E.Sz(new D.e(u.b.b).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),b1.gkB()),new E.Sz(u.bR(t.d),new A.iRC(b1,b2)),new E.Sz(D.az(t.b,b1.a.c.a.c.b.b),d)],y.Z),!1))}if(b6){u=b1.a.c.a.c
t=u.b.b
s=new D.e(t).i(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
r=u.x
q=new D.e(t).i("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details")
p=y.B
o=new D.e(t).i(a2,a3,"\u30b3\u30e1\u30f3\u30c8",a4)
n=b3===0
m=n?d:E.nRH(b3)
if(n)t=d
else{n=new D.e(t)
n=new D.e(t).i(a2,a3,"\u30b3\u30e1\u30f3\u30c8",a4)+(n.i(", ","\u060c ","\u3001",", ")+n.q7(b3))
t=n}v.push(E.nwj(u.gWi(),s,B.a([new E.rP(G.wd,q,d,d,p),new E.rP(G.h0,o,m,t,p)],y.o),r,y.m))}if(b7)v.push(b1.cmk())
else{u=E.ePi(d,B.d(b8.a,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),I.Pz,d)
t=new D.e(b1.a.c.a.c.b.b).i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
t=E.a4q(d,!1,b1.geo(),!0,d,b9.v(0,"title"),d,d,d,d,d,d,d,t,d,1,d,!1,new A.iRD(b1,b2),d,d,d,d,d,d)
s=new D.e(b1.a.c.a.c.b.b).i("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
s=E.a4q(d,!1,b1.gj1(),!0,d,d,d,d,d,d,d,d,d,s,d,7,3,!1,new A.iRE(b1,b2),d,d,d,d,d,d)
r=$.ds()
q=new D.e(b1.a.c.a.c.b.b).i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.V(2020,1,1,0,0,0,0)
o=B.V(2040,12,31,0,0,0,0)
o=E.nRQ(r,b9.v(0,"due"),p,q,o,b2.grm(),b8.f)
q=new D.e(b1.a.c.a.c.b.b).i(a5,a6,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a7)
p=b9.v(0,"estimate")
r=C.q.F(b8.r,5,480)
p=c0.$3$error(q,new B.a7(C.C,d,d,new B.u(220,d,E.nS0(480,5,new A.iRF(b2,b8),new D.e(b1.a.c.a.c.b.b).i(a5,a6,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a7),5,r),d),d),p)
r=b1.a.c.a.c.b.b
q=new D.e(r).i(a8,a9,"\u512a\u5148\u5ea6",b0)
r=new D.e(r).i(a8,a9,"\u512a\u5148\u5ea6",b0)
n=y.W
m=B.bZ([b8.w],n)
l=B.a([],y.u)
for(k=y.C,j=0;j<3;++j){i=G.iV[j]
h=new D.e(b1.a.c.a.c.b.b)
l.push(new E.rP(i,[h.i("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),h.i("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),h.i("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][i.a],d,d,k))}r=c0.$2(q,E.eOG(!0,new A.iRG(b2,b8),l,m,r,n))
q=new D.e(b1.a.c.a.c.b.b).i("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
n=B.a([],x)
for(m=b8.x,j=0;j<3;++j){g=G.bO[j]
l=new D.e(b1.a.c.a.c.b.b)
n.push(new E.byx(new B.M([l.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),l.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),l.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][g.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),m.k(0,g),new A.iRH(b2,g),d))}q=c0.$2(q,new B.a7(C.C,d,d,A4.hJ(n,L.at,C.x,8,8),d))
n=b1.a.c.a.c.b.b
m=b8.z
n=B.a([new B.a7(C.C,d,d,u,d),t,s,new K.a4(new A.iRJ(b1,b9,b8,b2),d),o,p,r,q,new B.a7(C.C,d,d,E.eMn(d,B.d(new D.e(n).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new A.iRK(b2,b8),d,!1,b8.y),d),new B.a7(C.C,d,d,E.nSb(new D.e(n).i("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),new A.iRL(b2,b8),d,m),d)],x)
if(m){u=b8.Q
n.push(new B.a7(C.C,d,d,E.nwn(new D.e(b1.a.c.a.c.b.b).i("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),new A.iRM(b2),new R.eB(C.q.cu(u,60),C.q.a5(u,60),0)),d))}if(b6){b2=b2.a
b6=b1.cmj(b2,b4)
f=b1.a.c.a.c.a.f.$0()
e=b1.a.c.a.c.pA(b2.a,f)
u=b1.a.c.a.c
t=new D.e(u.b.b).i("Created by","\u0623\u0646\u0634\u0623\u0647\u0627","\u4f5c\u6210\u8005","Erstellt von")
u=u.bS(b2.as)
s=b1.a.c.a.c.b.b
r=new D.e(s).i("Created","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0625\u0646\u0634\u0627\u0621","\u4f5c\u6210\u65e5\u6642","Erstellt")
s=new D.e(s).hU(b2.at,f)
q=b1.a.c.a.c.b.b
p=new D.e(q).i("Last edited","\u0622\u062e\u0631 \u062a\u0639\u062f\u064a\u0644","\u6700\u7d42\u66f4\u65b0","Zuletzt bearbeitet")
b2=new D.e(q).hU(b2.ax,f)
q=b1.a.c.a.c.b.b
o=new D.e(q).i("Time tracked","\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Zeit")
q=e===0?new D.e(q).i("None yet","\u0644\u0627 \u0634\u064a\u0621 \u0628\u0639\u062f","\u307e\u3060\u3042\u308a\u307e\u305b\u3093","Noch keine"):new D.e(q).aP(e)
C.d.D(n,B.a([b6,new E.byD(B.a([new E.Om(t,u),new E.Om(r,s),new E.Om(p,b2),new E.Om(o,q)],y._),d)],x))}C.d.D(v,n)}return H.q1(!1,A.ahZ(B.h(v,C.k,d,C.b,C.j,24,C.c),c1,672,!0,b5),new A.iRN(b1),y.X)},
$S:z+33}
A.iU6.prototype={
$3$error(d,e,f){var x=null
return E.IH(e,x,!0,x,f,x,x,x,x,d,x)},
$2(d,e){return this.$3$error(d,e,null)},
$S:358}
A.iRN.prototype={
$2(d,e){if(!d)this.a.ci()},
$S:90}
A.iRC.prototype={
$0(){return this.a.di(this.b.a.d)},
$S:0}
A.iRD.prototype={
$1(d){return this.b.pu(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iRE.prototype={
$1(d){return this.b.pp(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iRJ.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gS()
w=(x==null?C.y:x).Z(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new D.e(x.a.c.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=u.v(0,"project")
s=m.c
r=y.s
q=B.a([],r)
for(p=0;p<3;++p)q.push(G.bi[p].a)
o=m.d
n=y.N
q=E.nw8(x.a.c.a.c.gkT(),t,l,v,new A.iPz(o,s),q,s.d,n)
v=new D.e(x.a.c.a.c.b.b).i("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
u=u.v(0,"assignee")
t=new D.e(x.a.c.a.c.b.b).i("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
r=B.a([],r)
for(p=0;p<5;++p)r.push(G.bb[p].a)
return H.bh(L.L,B.a([new B.u(k,l,q,l),new B.u(k,l,E.nw8(x.a.c.a.c.gj2(),u,t,v,new A.iPA(o,s),r,s.e,n),l)],y.p),L.at,C.x,L.L,24,16,l)},
$S:z+5}
A.iPz.prototype={
$1(d){var x=this.a
x.c=this.b.pc(d)
x.V()
return null},
$S:1}
A.iPA.prototype={
$1(d){var x=this.a
x.c=this.b.p8(d)
x.V()
return null},
$S:1}
A.iRF.prototype={
$1(d){var x
if(d!=null){x=this.a
x.c=this.b.p9(C.i.a3(d))
x.V()}},
$S:96}
A.iRG.prototype={
$1(d){var x=this.a
x.c=this.b.pb(d.gai(d))
x.V()
return null},
$S:z+36}
A.iRH.prototype={
$1(d){return this.a.nw(this.b)},
$S:3}
A.iRK.prototype={
$1(d){var x=this.a
x.c=this.b.nq(d===!0)
x.V()
return null},
$S:25}
A.iRL.prototype={
$1(d){var x=this.a
x.c=this.b.nE(d)
x.V()
return null},
$S:3}
A.iRM.prototype={
$1(d){var x
if(d!=null){x=this.a
x.c=x.c.pd(d.a*60+d.b)
x.V()}},
$S:z+6}
A.mfr.prototype={
$2(d,e){var x,w,v,u,t,s=this,r=null,q=s.b,p=s.a,o=p.gdZ(),n=q[C.q.F(o.b,0,q.length-1)],m=s.c,l=B.d(m.qt(o.b+1,q.length),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),k=m.a,j=B.d(D.az(n.c,k),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
q=E.nRK(1.3333333333333333,o,new A.meT(p,q),q.length,m.i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"))
o=m.jS(n.d)
k=k===G.ab
x=k?"\u060c ":" \xb7 "
w=s.e
v=w.bS(n.e)
w=w.a.f.$0()
k=k?"\u060c ":" \xb7 "
w=m.hU(n.f,w)
u=E.cR(d)
if(u==null)u=$.cO()
t=y.p
u=B.O(new B.r(new B.B(0,s.d,0,1/0),B.h(B.a([q,B.d(o+x+(v+k+w),r,r,r,r,r,r,r,r,r,u.b.c,r,r,r,r,r)],t),C.k,r,C.b,C.f,12,C.c),r),r,r)
return E.b13(B.a([E.l1(B.d(m.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b","Schlie\xdfen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),!1,r,!1,r,new A.meU(d),!1),E.Dp(!1,B.d(m.i("Remove file","\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0644\u0641","\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664","Datei entfernen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,!0,r,new A.meV(p,d,n),!1)],t),u,l,new A.meW(d),I.Bw,j)},
$S:z+11}
A.meW.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.meT.prototype={
$2(d,e){return this.a.cmo(this.b[e])},
$S:53}
A.meU.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.meV.prototype={
$0(){B.ay(this.b,!1).aI(null)
this.a.a.k0(this.c)},
$S:0}
A.ksc.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aP(C.i.a3(d))},
$S:4}
A.lG7.prototype={
$1(d){var x=this.a.r.gbe()
return x==null?null:x.j0()},
$S:100}
A.lG6.prototype={
$1(d){return A.nJU(new A.lFE(this.a))},
$S:108}
A.lFE.prototype={
$1(d){var x=this.a
return new B.bf(new A.lFp(x),null,x.a.c,null)},
$S:130}
A.lFp.prototype={
$2(d,e){return new K.a4(new A.lFa(this.a),null)},
$S:z+12}
A.lFa.prototype={
$2(d,e){var x=e.b>=840,w=x&&this.a.a.c.y===G.dD,v=x&&!w,u=this.a,t=u.a.c.ax
t=t==null?null:t.c.a
return Q.wn(new A.lET(u,v),new A.lEU(),new A.lEV(u),new A.lEW(v,u,x,w),462,new A.lEX(u),t,v,y.N)},
$S:z+13}
A.lEX.prototype={
$1(d){if(d==null)this.a.a.c.cY(null)},
$S:65}
A.lEW.prototype={
$1(d){var x=this,w=x.a,v=x.b
return new A.brj(w,v.gej().tl(A.p22(v,x.d,x.c),w),null)},
$S:z+14}
A.lEU.prototype={
$1(d){return E.nwc(d,null,y.H)},
$S:z+10}
A.lET.prototype={
$2(d,e){var x=this.a
return x.gej().t9(new K.a4(new A.lDT(e,x),null),this.b)},
$S:91}
A.lDT.prototype={
$2(d,e){var x
if(e.b<96)x=C.ai
else{x=this.a
x=new A.c3h(this.b,x,new K.aB(x,y.O))}return x},
$S:9}
A.lEV.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.b0Z(C.ay,v,v,B.d(new D.e(t.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.Q===N.eb&&t.gj6().length!==0
x=B.aS(F.cKl,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.ahZ(A.p8p(As.pf(E.a4p(C.ay,x,B.d(new D.e(u).i("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),I.By,w),!1,!1,!1,t)),v,v,!1,s)},
$S:z+16}
A.lyw.prototype={
$0(){return A.ohp(this.a)},
$S:0}
A.lAa.prototype={
$1(d){return d.lv()},
$S:z+0}
A.lxR.prototype={
$0(){return A.lqi(this.a)},
$S:8}
A.lBG.prototype={
$2(d,e){var x=null
return E.nRL(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lBK(e),!0)},
$S:279}
A.lBK.prototype={
$1(d){return this.a.$0()},
$S:3}
A.lD3.prototype={
$1(d){var x=this.a.a.c
new A.lBz(d).$1(x.c)
x.V()
return null},
$S:1}
A.lBz.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lD4.prototype={
$0(){return this.a.a.c.px()},
$S:0}
A.lD5.prototype={
$1(d){return A.lAp(this.a,d.gai(d))},
$S:z+18}
A.lD6.prototype={
$0(){var x=this.a.a.c
new A.lBy().$1(x.c)
x.V()
return null},
$S:0}
A.lBy.prototype={
$1(d){return d.a=G.fy},
$S:z+0}
A.lD7.prototype={
$0(){var x=this.a.a.c
new A.lBx(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.lBx.prototype={
$1(d){return d.d=d.d.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lD8.prototype={
$0(){var x=this.a.a.c
new A.lBw(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.lBw.prototype={
$1(d){return d.e=d.e.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lD9.prototype={
$0(){var x=this.a.a.c
new A.lBv(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.lBv.prototype={
$1(d){return d.f=d.f.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lDa.prototype={
$0(){return this.a},
$S:z+19}
A.lDc.prototype={
$2(d,e){var x=this.a,w=x[e]
return new K.cm(A.p0J(this.b,w,e<x.length-1),new K.aB("task-frame-row-"+w.a,y.O))},
$S:z+20}
A.lp8.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.ml(v.a):x.d3(v)},
$S:0}
A.lp9.prototype={
$0(){var x=this.a,w=this.b
return A.bsW(x,w,new A.loF(x,w,this.c))},
$S:0}
A.loF.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c.y)},
$S:0}
A.lpa.prototype={
$0(){return A.ohd(this.a,this.b)},
$S:0}
A.lnE.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.lnF.prototype={
$1(d){return d.y},
$S:z+2}
A.lnG.prototype={
$0(){var x=this.a,w=this.b
return A.bsW(x,w,new A.lna(x,w,this.c))},
$S:0}
A.lna.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c)},
$S:0}
A.lnH.prototype={
$0(){return A.en6(this.a,this.b)},
$S:0}
A.lnI.prototype={
$0(){return A.ohd(this.a,this.b)},
$S:0}
A.lpG.prototype={
$3(d,e,f){var x=this.a
return E.SE(E.vR(F.dEp,e,null,x,null),x)},
$S:z+22}
A.lzU.prototype={
$0(){var x=this.a,w=x.a.c.pg(this.b),v=x.gej(),u=x.c
u.toString
v=$.aF.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.eBK(v,new D.e(u).i("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.lzI(x,w))},
$S:0}
A.lzI.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pt(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.lzm.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bi[w]
t.push(new E.Oo(new B.M(D.az(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.KF(new A.bpg(v.a,u),u),u,u,new A.lz9(d,v),!1,u,u,u))}return E.byL(t,u,u)},
$S:z+23}
A.lz9.prototype={
$0(){B.ay(this.a,!1).aI(this.b.a)
return null},
$S:0}
A.lzo.prototype={
$0(){return this.a.a.c.p5(this.b,this.c)},
$S:0}
A.lwO.prototype={
$1(d){var x=null,w=this.a,v=w.giJ(),u=this.b.a
if(v===0)w=new D.e(u.c.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{v=u.c.b.b
w=new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(v).cR(w.giJ())+")"}return E.l1(B.d(w,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,F.dFf,!1,x,d,!1)},
$S:45}
A.lwy.prototype={
$3(d,e,f){return this.a.$1(e)},
$S:214}
A.lwz.prototype={
$2(d,e){var x=this.a
return new B.r(new B.B(0,1/0,0,B.X(d,C.a2,y.w).w.a.b/2),new B.bf(new A.lw2(x),null,x.a.c,null),null)},
$S:175}
A.lw2.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c,u=A.ogA(w,v.c,v.ghP(),!0)
w=A.ogW(w)
return H.a3(B.h(B.a([u,new B.a7(C.C,x,x,E.IF(B.d(new D.e(v.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,w,!1),x)],y.p),C.k,x,C.b,C.f,16,C.c),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+24}
A.lu_.prototype={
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
r=B.a([],y.q)
for(q=y.j,p=0;p<3;++p){o=G.h5[p]
n=new D.e(x.a.c.b.b)
r.push(new E.zN(o,[n.i("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.i("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],q))}q=e.c
s=E.eOO(r,u,new A.ltm(q),s,y.b3)
u=new D.e(x.a.c.b.b).i("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.E)
for(m=y.d,p=0;p<3;++p){o=N.hm[p]
l=new D.e(x.a.c.b.b)
n.push(new E.zN(o,[l.i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.i("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],m))}u=E.eOO(n,u,new A.ltn(q),r,y.cL)
r=new D.e(x.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(G.bi[p].a)
l=x.a.c
k=y.N
m=E.eMo(d,d,l.gkT(),r,new A.lto(q),m,d,t.d,k)
r=e.d
l=l.b.b
if(r){l=new D.e(l).i(a0,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",a1)
n=B.a([],n)
for(p=0;p<5;++p)n.push(G.bb[p].a)
n=E.eMo(d,d,x.a.c.gj2(),l,new A.lrH(q),n,d,t.e,k)}else{j=new D.e(l).i(a0,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",a1)
l=new D.e(l).i("Anyone","\u0623\u064a \u0634\u062e\u0635","\u5168\u54e1","Alle")
i=B.a([],n)
for(p=0;p<5;++p)i.push(G.bb[p].a)
h=x.a.c
n=B.a([],n)
for(p=0;p<5;++p){g=G.bb[p].a
if(t.e.k(0,g))n.push(g)}n=E.nwk(h.gj2(),l,j,new A.lrI(q),i,n,k)}x=x.a
if(r){x=x.c.b.b
t=E.eMo(d,d,new D.e(x).gkY(),new D.e(x).i(a2,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",a2),new A.lrJ(q),G.bO,d,t.f,y.n)
x=t}else{x=x.c.b.b
r=new D.e(x).i(a2,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",a2)
l=new D.e(x).i("Any label","\u0623\u064a \u0648\u0633\u0645","\u3059\u3079\u3066\u306e\u30e9\u30d9\u30eb","Alle Labels")
k=B.a([],y.bn)
for(p=0;p<3;++p){f=G.bO[p]
if(t.f.k(0,f))k.push(f)}x=E.nwk(new D.e(x).gkY(),l,r,new A.lrK(q),G.bO,k,y.n)}t=y.p
return H.bh(L.L,B.a([new B.u(v,d,s,d),new B.u(v,d,u,d),new B.u(v,d,m,d),new B.u(v,d,B.h(B.a([n,x],t),C.k,d,C.b,C.j,16,C.c),d)],t),L.at,C.x,L.L,16,24,d)},
$S:z+5}
A.ltm.prototype={
$1(d){return this.a.$1(new A.lrA(d))},
$S:z+25}
A.lrA.prototype={
$1(d){return d.a=this.a},
$S:z+0}
A.ltn.prototype={
$1(d){return this.a.$1(new A.lry(d))},
$S:z+26}
A.lry.prototype={
$1(d){return d.b=this.a},
$S:z+0}
A.lto.prototype={
$1(d){return this.a.$1(new A.lrx(d))},
$S:17}
A.lrx.prototype={
$1(d){return d.d=this.a},
$S:z+0}
A.lrH.prototype={
$1(d){return this.a.$1(new A.lrw(d))},
$S:17}
A.lrw.prototype={
$1(d){return d.e=this.a},
$S:z+0}
A.lrI.prototype={
$1(d){return this.a.$1(new A.lrv(d))},
$S:59}
A.lrv.prototype={
$1(d){return d.e=J.n9(this.a)},
$S:z+0}
A.lrJ.prototype={
$1(d){return this.a.$1(new A.lru(d))},
$S:z+27}
A.lru.prototype={
$1(d){return d.f=this.a},
$S:z+0}
A.lrK.prototype={
$1(d){return this.a.$1(new A.lrt(d))},
$S:z+28}
A.lrt.prototype={
$1(d){return d.f=J.n9(this.a)},
$S:z+0}
A.lya.prototype={
$0(){return A.lup(this.a)},
$S:8}
A.lvH.prototype={
$1(d){return new An.fj(new A.lvj(this.a,this.b),null)},
$S:z+29}
A.lvj.prototype={
$2(d,e){var x=this.b
return A.ogA(this.a,x,new A.luN(e,x),!1)},
$S:162}
A.luN.prototype={
$1(d){return this.a.$1(new A.luA(d,this.b))},
$S:z+30}
A.luA.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.lvF.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b
return B.a([E.IF(B.d(new D.e(v).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.lvl(w,d),!1),E.Dp(!1,B.d(new D.e(v).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lvm(w,this.b,d),!1)],y.p)},
$S:192}
A.lvl.prototype={
$0(){A.ohp(this.a)
this.b.$0()},
$S:0}
A.lvm.prototype={
$0(){var x=this.a.a.c
new A.luP(this.b).$1(x.c)
x.V()
this.c.$0()},
$S:0}
A.luP.prototype={
$1(d){return d.kc(0,this.a)},
$S:z+0}
A.ms6.prototype={
$2(d,e){var x=null
return H.a3(new B.r(new B.B(0,1/0,e.d,1/0),B.O(this.a,x,x),x),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+47}
A.ll9.prototype={
$1(d){return d.a},
$S:z+8}
A.mAo.prototype={
$1(d){return this.a.aI(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mAp.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mzT(d,u.e))
if(r==null)r=C.ay
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cz(r)
if(v.gag(r)>1)C.d.D(w,v.kc(r,v.gag(r)-1))
w.push(E.IF(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,t,new A.mzU(d),!1))
if(v.gfd(r))w.push(v.gb4(r))
return E.b13(w,x,t,t,I.Bw,s)},
$S:z+3}
A.mzT.prototype={
$1(d){B.ay(this.a,!1).aI(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mzU.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.lS1.prototype={
$0(){return new K.a4(new A.lRH(this.a,this.b,this.c),null)},
$S:z+9}
A.lRH.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(H.C(B.a([H.R(i,1),new B.u(280,n,A.ohS(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.ohS(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.cR(m)
x=(m==null?$.cO():m).b
m=h.c
m.toString
m=E.cR(m)
if(m==null)m=$.cO()
i=h.a.c
w=i.jl(i.at)
i=h.a.c
v=i.b.e
u=A5.vz(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
t=(i==null?C.y:i).Z(1)
i=h.a.c.b.b
s=new D.e(i).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gnu()
q=E.nRU(n,s,n,u.b,n,new D.e(i).q1(w,v),160*C.i.F(t,1,1.6),u.a,r)
m=m.a.cX
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).i("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.a.u(m),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aP(v),n,n,n,n,n,n,n,n,n,x.ch,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).pw(w,v),n,n,n,n,n,n,n,n,n,x.r.u(m),n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.O(q,n,n),p],k))
else m.push(H.C(B.a([q,H.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.p3I(h,h.a.c.at))
i=A.ohT(h)
m.push(E.Dp(!1,B.d(new D.e(h.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),I.aaK,!1,n,i,!1))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.p2P(h,l)
m=l?H.C(B.a([H.R(m,2),H.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.oZo(h)
if(m==null){m=B.a([new V.fY(A.of6(h),150,8,n),A.oeM(h)],k)
if(o!=null)m.push(o)
m.push(A.oes(h,220))}else{i=B.aM(A.of6(h),y.l)
if(o!=null)i.push(o)
m=B.a([new V.fY(i,150,8,n),new V.fY(B.a([A.oeM(h),A.oes(h,Math.max(220,m*7/12-43))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lLY.prototype={
$0(){return this.a.a.c.k7(-1)},
$S:0}
A.lM_.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.cR(p)
x=(p==null?$.cO():p).b.a
p=this.b
w=B.b6(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gS()
t=Au.kG(r,w,v,u==null?C.y:u)
q=q.a.c
s=new D.e(q.b.b).pD(q.at,!0)
return B.d(t<=e.b?p:C.A.kj(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:102}
A.lM0.prototype={
$0(){return this.a.a.c.k7(1)},
$S:0}
A.lLd.prototype={
$1(d){var x=this.a.a.c
x.dy.a1(0,this.b,d.ox(0,y.k))
x.V()
return null},
$S:1567}
A.lLc.prototype={
$1(d){return d.a[0].j(0,this.a)},
$S:95}
A.lN9.prototype={
$0(){return A.lMc(this.a)},
$S:8}
A.lMP.prototype={
$1(d){return new A.aWQ(this.a.a.c,this.b)},
$S:z+35}
A.lMO.prototype={
$1(d){var x=null
return B.a([E.Dp(!1,B.d(new D.e(this.b.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),I.aaK,!1,x,new A.lMo(this.a,d),!1)],y.p)},
$S:197}
A.lMo.prototype={
$0(){var x=this.a.gbe()
x=x==null?null:x.a.c.oZ(x.gc9())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lNs.prototype={
$0(){return A.lR1(this.a)},
$S:8}
A.lRy.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).i("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.b13(B.a([E.IF(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.lRe(d),!1),E.Dp(!1,B.d(new D.e(w).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lRg(d),!1)],y.p),x,x,x,I.Bw,v)},
$S:z+3}
A.lRe.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.lRg.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.lKT.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t)
return B.J(w,!0,w,E.wY(w,new A.lKC(t,x.d,v,x.e,u,x.f,x.r),!1,w,w,w,B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,u.$1(t)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:237}
A.lKC.prototype={
$0(){return this.boy()},
boy(){var x=0,w=B.ah(y.H),v=this,u,t,s,r,q,p,o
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
return B.a9(A.mzu(new A.lKn(p,u,r),new A.lKo(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.lKo.prototype={
$1(d){var x=this,w=x.f
return new A.aY6(x.b,x.c,x.d,x.e,new A.lKd(x.a,w),null,w.l("aY6<0>"))},
$S(){return this.f.l("aY6<0>(c)")}}
A.lKd.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lKn.prototype={
$1(d){var x=null
return B.a([E.Dp(!1,B.d(new D.e(this.b.a.c.b.b).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lKe(this.a,d),!1)],y.p)},
$S(){return this.c.l("U<b>(~([0?]))")}}
A.lKe.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lOX.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.bS("maya"),t=B.d(v.a.c.bS("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.wY(new A.aW1(u,36,!1,x),x,!1,x,x,B.d(new D.e(v.a.c.b.b).i(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x,x)},
$S:z+1}
A.lOY.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).i(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=B.aS(F.cKd,x,x,this.b,x,x,x,x,x,x,x,x,x,x)
s=B.d(new D.e(s).i(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return B.J(x,!0,x,E.wY(new A.KF(q,x),A.p36(t),!1,x,x,x,s,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:237}
A.lP_.prototype={
$1(d){var x=this.a
new A.lOw(x,d).$0()
x.V()
return null},
$S:z+37}
A.lOw.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lP0.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).i("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).tp(d)},
$S:4}
A.lP1.prototype={
$1(d){var x=this.a
new A.lOv(x,d).$0()
x.V()
return null},
$S:10}
A.lOv.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lP2.prototype={
$1(d){return d.c},
$S:z+38}
A.lP3.prototype={
$1(d){var x=this.a
new A.lOu(x,d).$0()
x.V()
return null},
$S:z+39}
A.lOu.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lP4.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).i("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).i(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:314}
A.lP5.prototype={
$1(d){var x=this.a
new A.lOt(x,d).$0()
x.V()
return null},
$S:3}
A.lOt.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lP6.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aP(C.i.a3(d*60))},
$S:z+40}
A.lP7.prototype={
$1(d){var x=this.a
new A.lOs(x,d).$0()
x.V()
return null},
$S:10}
A.lOs.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.lQR.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,H.C(B.a([A.nRV(B.d(w?"Cmd":"Ctrl",x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),A.nRV(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))],y.p),C.h,x,C.b,C.f,4,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:177}
A.lP8.prototype={
$1(d){var x=null
return E.wY(x,x,!1,x,x,x,B.d(new D.e(this.a.a.c.b.b).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"),x)},
$S:z+1}
A.lPa.prototype={
$1(d){var x=null
return E.wY(x,x,!1,x,x,x,B.d(new D.e(this.a.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"),x)},
$S:z+1}
A.lPb.prototype={
$1(d){var x=null
return E.wY(F.ftz,x,!1,x,x,x,B.d(new D.e(this.a.a.c.b.b).i("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:z+1}
A.lPc.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=H.C(B.a([H.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),H.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.X(u,C.a2,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:48}
A.jRu.prototype={
$1(d){var x=this.a
x.n(new A.jRl(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jRl.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iXr.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc9(),p=q.f?q.ju(r):C.dH,o=r.i("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qe(q.a,q.b),m=B.V(2020,1,1,0,0,0,0),l=B.V(2040,12,31,0,0,0,0)
n=B.a([E.nRR($.ds(),p.v(0,"start"),m,u,o,l,q.gqb(),n),new B.a7(C.C,u,u,A.p9_(r.i("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iX7(t)),u)],y.p)
x=p.v(0,"end")
if(x!=null)n.push(new A.dzC(x,u))
o=r.i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.T)
for(l=y.F,w=0;w<3;++w){v=G.bi[w]
m.push(new E.zN(v.a,D.az(v.b,s),l))}n.push(E.eOO(m,o,new A.iX9(t),q,y.N))
s=r.i("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.i("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
n.push(E.a4q(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,u,s,u,5,2,!1,new A.iXa(t),u,u,u,u,u,u))
return B.h(n,C.k,u,C.b,C.f,16,C.c)},
$S:58}
A.iX7.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWE(x,d).$0()
w.V()
return null},
$S:2}
A.iWE.prototype={
$0(){return this.a.gc9().c=this.b},
$S:0}
A.iX9.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWD(x,d).$0()
w.V()
return null},
$S:1}
A.iWD.prototype={
$0(){return this.a.gc9().d=this.b},
$S:0}
A.iXa.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWB(x,d).$0()
w.V()
return null},
$S:1}
A.iWB.prototype={
$0(){return this.a.gc9().e=this.b},
$S:0}
A.msE.prototype={
$1(d){if(d!=null)this.a.$1(d.a*60+d.b)},
$S:z+6}
A.m8i.prototype={
$0(){return new K.a4(new A.m7j(this.a),null)},
$S:z+9}
A.m7j.prototype={
$2(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=B.S(a5,C.z)
a4=a4==null?a3:a4.gS()
x=a6.b>=590*(a4==null?C.y:a4).Z(1)
a4=this.a
w=a4.a.c.gnQ()
v=w.length
u=a4.a
u=B.fJ(v===0?E.wY(a3,a3,!1,a3,a3,a3,B.d(new D.e(u.c.b.b).i("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),a3,a3):E.nS6(new A.m6O(a4),w,new A.m6Q(a4),u.c.gqy(),!0,y.G),N.hD,a3,a3)
t=a4.a.c.b.b
s=B.d(new D.e(t).i("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
v=w.length===0?a3:new D.e(t).oK(new B.aX(w,new A.m6R(),B.aN(w).l("aX<1>")).gag(0),w.length)
v=v==null?a3:B.d(v,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
t=y.p
r=E.byL(B.a([u,E.wY(F.fty,new A.m6S(a4),!1,a3,a3,v,s,a3,a3)],t),a3,Al.kG)
q=E.Op(B.d(new D.e(a4.a.c.b.b).i("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))
p=B.h(B.a([q,r],t),C.k,a3,C.b,C.j,0,C.c)
o=a4.a.c.gop()
s=new D.e(a4.a.c.b.b).i("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
A.nHn(a4,x?3:2)
v=y.Y
u=B.a([],v)
if(o.length===0)u.push(new A.m6T(a4))
for(n=K.a0(o,0,y.a5),m=J.Q(n.a),n=n.b,l=new K.a1(m,n);l.B();){k={}
j=l.c
j=j>=0?new B.v(n+j,m.gG()):B.N(B.a_())
k.a=k.b=null
k.b=j.a
k.a=j.b
u.push(new A.m6U(k,a4))}u.push(new A.m6V(a4))
i=new A.bro(s,u,Z.nN)
h=a4.a.c.gn8()
u=new D.e(a4.a.c.b.b).i("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
A.nHn(a4,x?4:5)
s=B.a([],v)
if(h.length===0)s.push(new A.m6W(a4))
for(n=h.length,g=0;g<h.length;h.length===n||(0,B.F)(h),++g)s.push(new A.m6X(h[g],a4))
f=new A.bro(u,s,Z.nP)
u=new D.e(a4.a.c.b.b).i("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
A.nHn(a4,x?2:3)
v=B.a([],v)
for(g=0;g<5;++g)v.push(new A.m6Y(G.bb[g],a4))
e=new A.bro(u,v,Z.l8)
v=a4.a.c.hZ(G.ec)
d=M.i_(new A.m6Z(a4),a4.a.c.a.f.$0(),v,y.k)
v=new A.m7D()
a0=new K.cm(A.p5q(a4),a4.x)
a1=new K.cm(A.p5O(a4),a4.z)
s=a4.a.c.b.b
n=$.ds()
m=new D.e(s).gcv()[B.b9(n)-1]
l=s===G.ab?"\u060c ":" \xb7 "
n=new D.e(s).fO(n)
s=a4.c
s.toString
s=E.cR(s)
if(s==null)s=$.cO()
k=a4.c
k.toString
k=E.cR(k)
if(k==null)k=$.cO()
k=B.d(m+l+n,a3,a3,a3,a3,a3,a3,a3,a3,a3,s.b.a.u(k.a.cX),a3,a3,a3,a3,a3)
s=new D.e(a4.a.c.b.b).i("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
n=a4.c
n.toString
n=E.cR(n)
s=B.a([B.h(B.a([k,B.J(a3,a3,a3,B.d(s,a3,a3,a3,a3,a3,a3,a3,a3,a3,(n==null?$.cO():n).b.cx,a3,a3,a3,a3,a3),!1,a3,a3,a3,a3,a3,!1,a3,!1,a3,a3,!0,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.o,a3)],t),C.v,a3,C.b,C.j,4,C.c)],t)
if(x){n=A2.ms(a3,B.a([new A2.fM(a3,a3,B.a([a0,C.ai,a1],t))],y.aY),A6.oN,A3.dO,A3.he)
u=E.Op(B.d(u,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))
m=e.rE()
a4=a4.y
a2=w.length!==0?new V.fY(B.a([B.fJ(r,a4,a3,a3),m],t),0,24,a3):H.C(B.a([H.R(B.fJ(r,a4,a3,a3),1),H.R(m,1)],t),C.v,a3,C.b,C.j,24,a3,a3)
C.d.D(s,B.a([n,B.h(B.a([H.C(B.a([H.R(q,1),H.R(u,1)],t),C.v,a3,C.b,C.j,24,a3,a3),a2],t),C.k,a3,C.b,C.j,0,C.c),H.C(B.a([H.R(v.$1(B.a([i,f],t)),1),H.R(d,1)],t),C.v,a3,C.b,C.j,24,a3,a3)],t))}else C.d.D(s,B.a([a0,a1,B.fJ(p,a4.y,a3,a3),i,e,d,f],t))
return v.$1(s)},
$S:9}
A.m6Q.prototype={
$1(d){return D.az(d.b,this.a.a.c.b.b)},
$S:z+8}
A.m6O.prototype={
$2(d,e){return A.p51(this.a,e)},
$S:z+41}
A.m6R.prototype={
$1(d){return d.y},
$S:z+2}
A.m6S.prototype={
$0(){return this.a.bq(G.d_)},
$S:0}
A.m6T.prototype={
$1(d){var x=null
return E.wY(x,x,!1,x,x,x,B.d(new D.e(this.a.a.c.b.b).i("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:85}
A.m6U.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.az(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.wY(new A.KF(new A.bpg(w,t),new K.aB("today-blocks-lead-"+r,y.O)),t,!1,t,t,B.d(new D.e(v).oc(q)+A.nHm(s)+s.a.c.bR(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t,t)},
$S:85}
A.m6V.prototype={
$1(d){var x=null,w=this.a
return E.wY(F.fto,new A.m54(w),!1,x,x,x,B.d(new D.e(w.a.c.b.b).i("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:z+1}
A.m54.prototype={
$0(){return this.a.bq(G.fq)},
$S:0}
A.m6W.prototype={
$1(d){var x=null
return E.wY(x,x,!1,x,x,x,B.d(new D.e(this.a.a.c.b.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:85}
A.m6X.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.az(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.wY(new A.KF(F.dFL,new K.aB("today-later-lead-"+w.a,y.O)),new A.m53(v,w),!1,x,x,B.d(new D.e(u).gcv()[B.b9(w.f)-1]+A.nHm(v)+v.a.c.bR(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x,x)},
$S:z+1}
A.m53.prototype={
$0(){return this.a.d3(this.b)},
$S:0}
A.m6Y.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.az(u,q)
q=B.d(D.az(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jx(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.az(w.b,u)
break A}u=new D.e(s.a.c.b.b).i("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.wY(new A.aW1(x,36,!1,new K.aB("today-team-lead-"+t,y.O)),v,!1,v,v,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v,v)},
$S:z+1}
A.m6Z.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=E.Op(B.d(new D.e(o.a.c.b.b).i("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)),m=y.p,l=B.a([],m)
if(J.fi(o.a.c.as.a[0]))l.push(E.wY(p,p,!1,p,p,p,B.d(new D.e(o.a.c.b.b).i("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p))
else{x=B.a([],y.i)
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
x.push(new E.a4r(t,s,D.az(r[4],q)))}l.push(new B.n(L.b1,new E.byZ(x,Av.l6),p))}return B.h(B.a([n,E.byL(l,p,p)],m),C.k,p,C.b,C.j,0,C.c)},
$S:1568}
A.m7D.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:63}
A.m0Q.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.m11.prototype={
$0(){var x=0,w=B.ah(y.H),v=this,u,t,s,r
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.a9(E.bvF(null,new A.m1D(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oq(u)
t.as=s.gfv()
t.V()}return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.m1D.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a,m=B.d(n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),l=p.b,k=B.a([E.IF(B.d(new D.e(l.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,o,new A.m1r(d),!1)],y.p),j=p.c,i=C.i.F(j,1,1.6)
j=j>1.4?4:6
x=new D.e(l.a.c.b.b).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
w=B.a([],y.K)
for(v=p.d,u=v.length,t=y.s,s=0;s<v.length;v.length===u||(0,B.F)(v),++s){r=v[s]
q=l.a.c
w.push(new E.Lf(D.az(r.b,q.b.b),new A.m1s(d,r),o,B.a([q.bR(r.d)],t)))}return E.b13(k,B.J(o,o,o,new B.r(new B.B(0,1/0,0,52*i*j),E.nRO(!0,w,o,x,o),o),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o),o,o,I.Bw,m)},
$S:z+3}
A.m1r.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.m1s.prototype={
$0(){B.ay(this.a,!1).aI(this.b.a)
return null},
$S:0}
A.m0_.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ae:d.dJ(s.a)
x=new D.e(t).oC(s)
u=new D.e(u.a.c.b.b).pj(x)
t=w.e
t=w.d?t.cW:t.cX
return new B.ht(B.J(v,v,v,Ad.cL(C.C,B.d(x,N.jz,v,v,v,v,v,v,v,v,w.c.cy.cH(t,W.a7),v,C.U,v,v,v),Y.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:98}
A.m0R.prototype={
$2(d,e){var x,w=this.a,v=w.a.c,u=e.b
u.toString
x=v.qq(u)
A:{if(x!=null){v=x.b
u=x.a
u=new B.n(A_.dR,E.nS4(new D.e(w.a.c.b.b).pG(v,u),new D.e(w.a.c.b.b).i("Time against estimate","\u0627\u0644\u0648\u0642\u062a \u0645\u0642\u0627\u0628\u0644 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u306b\u5bfe\u3059\u308b\u6642\u9593","Zeit gegen\xfcber Sch\xe4tzung"),v/u),null)
w=u
break A}w=C.ai
break A}return w},
$S:118}
A.m0S.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:89}
A.m0T.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.Dp(!1,B.d(new D.e(r).i("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),F.dED,!1,A1.i1,s.goV(),!1)
s=u.b.length===0
x=s?t:u.c
w=E.l1(B.d(new D.e(r).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,F.dE7,!1,A1.im,x,!1)
if(u.d)v=A0.tT(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.Dp(!1,B.d(new D.e(r).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),F.dF1,!1,t,s,!1)}s=e.d<1/0?C.aa:C.R
return B.h(B.a([new H.at(1,s,u.e,t),v],y.p),C.k,t,C.cF,C.f,12,C.c)},
$S:16}
A.m3K.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gS()
x=(o==null?C.y:o).Z(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).cR(v.gjg().length)
t=new D.e(o.a.c.b.b).aP(this.b)
v=o.a.c.b.b
s=new A.clw(F.aaf,new D.e(v).i("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.m3A(o),A7.ws)
r=new A.clw(I.Lt,new D.e(v).i("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.m3s(o),A7.wt)
q=new A.et5(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new Ab.eh(H.C(B.a([H.R(s,1),H.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(H.R(q,1))
else o.push(new B.u(p,148*C.i.F(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.m3A.prototype={
$0(){return this.a.bq(G.d_)},
$S:0}
A.m3s.prototype={
$0(){return this.a.bq(G.fq)},
$S:0}
A.lZL.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.jYk.prototype={
$1(d){return d.a===this.a.c},
$S:114}
A.mi7.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.iEw.prototype={
$2(d,e){var x,w,v=null,u=B.a([],y.p),t=this.a,s=t.c
if(s>0){x=e.d
w=this.b
u.push(new B.u(16,C.i.F(x*s,2,x-1),new B.aC(Ak.t5(E.bve(w,0),B.a([w.x2],y.bT),3),!0,v,v),v))}s=this.b
u.push(new B.u(24,1,new B.aC(t.d?s.Q:s.as,!0,v,v),v))
return B.h(u,C.h,v,C.d9,C.j,0,C.c)},
$S:16}
A.mo2.prototype={
$1(d){return new E.a4s(d,null)},
$S:z+44}
A.mnL.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).i("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).i("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.b13(B.a([E.IF(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.mnq(d),!1),E.l1(B.d(new D.e(w).i("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,!0,x,new A.mnr(d),!1),E.Dp(!1,B.d(new D.e(w).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.mns(d),!1)],y.p),u,x,x,I.Bw,v)},
$S:z+3}
A.mnq.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.mnr.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.mns.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.moJ.prototype={
$0(){return this.a.bq(this.b)},
$S:0}
A.mmm.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="maya",i="Fieldwork Studio",h=this.a,g=h.a.c
if(!g.f){g=g.b.b
x=B.d(new D.e(g).i("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
return A.ahZ(E.a4p(B.a([E.Dp(!1,B.d(new D.e(g).i("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,new A.mm4(h),!1)],y.p),k,k,I.all,x),k,k,!0,k)}g=B.a([],y.L)
for(x=K.a0(B.a([new B.v(h.x,O.aG),new B.v(h.y,O.bt),new B.v(h.z,O.bt),new B.v(h.Q,O.aG)],y.U),0,y.b),w=J.Q(x.a),x=x.b,v=new K.a1(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gG()):B.N(B.a_())
t=u.a
s=u.b
u=h.a.c.b.b
g.push(new E.a4t(s.a,new D.e(u).gkx()[t].a,new D.e(u).gkx()[t].b,s.b))}x=h.a.c
w=x.cy
v=B.a([],y.a)
for(r=0;r<4;++r){u=G.bJ[r].a
q=F.dOL[u]
p=new D.e(h.a.c.b.b)
v.push(new E.IG(new B.c4(q,k,k,k,k,k,k,k,k,k,k,k,k,k),[p.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u]))}u=h.a.c
q=u.r
p=u.ax
o=new D.e(u.b.b).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
u=u.bS(j)
n=h.a.c.bS(j)
m=B.d(h.a.c.bS(j),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=h.a.c
m=E.wY(new B.u(26,k,new B.a7(C.C,k,k,new A.aW1(n,24,!1,k),k),k),new A.mm5(h),!1,k,F.exx,B.d(new D.e(l.b.b).i(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,k)
switch(l.r.a){case 0:n=A.p6g(h)
break
case 1:n=A.p2r(h)
break
case 2:n=A.p3q(h)
break
case 3:n=A.p3c(h)
break
default:n=k}return E.nSh(new E.b1a(v,q.a,new A.mm6(h),new M.jG(n,k),k,!1,F.fw7,new AA.QT(o+", "+u,k,new A.mm7(h),m,k),p==null,k),x.gqe(),w,g)},
$S:142}
A.mm4.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fh(G.bl)
return null},
$S:0}
A.mm6.prototype={
$1(d){return this.a.bq(G.bJ[d])},
$S:2}
A.mm7.prototype={
$0(){return this.a.bq(G.mJ)},
$S:0}
A.mm5.prototype={
$0(){return this.a.bq(G.mJ)},
$S:0}
A.kZX.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfC().b,u=new A.kZY(w),t=new A.kZZ(v),s=t.$1(C.ag),r=t.$1(C.J),q=x
switch(v.a.a){case 0:break
case 1:q=C.ag
break
case 2:q=C.J
break}return E.nRG(q,new A.kZU(w,v),r,!1,x,new B.m8(v.b.b,x,x),x,new A.kZV(u),new A.kZW(u),N.hU,s,"Stint")},
$S:z+45}
A.kZY.prototype={
$1(d){var x=this.a
return new A.cq7(x.gfC(),x.e)},
$S:7}
A.kZZ.prototype={
$1(d){var x=this.a,w=E.oxx(x.r,x.f,d)
if(x.c)return w.lS(A8.ik)
return w},
$S:z+46}
A.kZV.prototype={
$1(d){return B.a([A.nJU(this.a)],y.ci)},
$S:159}
A.kZW.prototype={
$1(d){return A.nJU(this.a)},
$S:108}
A.kZU.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.X(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.y}else q=new B.c6(q)
q=r.pe(!0,q)
r=this.a
x=B.aA(y.c7,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a1(0,new B.cI(C.cV,!u,!1,!1,u,C.aP),new A.kZS(r))}e.toString
return new M.hE(s,B.hI(AF.E9(new Ao.hv(x,e,t),new A.kZT(r)),q),t)},
$S:z+31}
A.kZT.prototype={
$0(){var x=this.a.e.gbe()
return x==null?null:x.ii()},
$S:0}
A.kZS.prototype={
$0(){var x=this.a.e.gbe()
return x==null?null:x.ht()},
$S:0}
A.mB2.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:134};(function installTearOffs(){var x=a._instance_0u,w=a.installInstanceTearOff,v=a._instance_1u
var u
x(u=A.c3A.prototype,"giC","ci",7)
w(u,"gkB",0,0,null,["$1","$0"],["di","kC"],34,0,0)
v(u,"gcmm","cmn",43)
v(u=A.bus.prototype,"gkb","d3",42)
x(u,"gir","ht",4)
x(u,"giy","ek",7)
x(u,"glf","ii",4)
x(A.cui.prototype,"giK","m",4)})();(function inheritance(){var x=a.mixinHard,w=a.inheritMany,v=a.inherit
w(B.k,[A.c3h,A.aZP,A.aY6,A.aWQ,A.bUv,A.cq7])
w(B.m,[A.c3A,A.esi,A.ccU,A.c42,A.bus,A.eh1])
w(B.dX,[A.iMT,A.iMU,A.iMg,A.iUg,A.iTU,A.iRN,A.iRJ,A.mfr,A.meT,A.lFp,A.lFa,A.lET,A.lDT,A.lBG,A.lDc,A.lwz,A.lw2,A.lu_,A.lvj,A.ms6,A.lRH,A.lM_,A.lP6,A.lPc,A.iXr,A.m7j,A.m6O,A.m6Z,A.m0R,A.m0S,A.m0T,A.m3K,A.mi7,A.iEw,A.mmm,A.kZX,A.kZU])
w(B.dc,[A.iOW,A.iOX,A.iMf,A.iOk,A.iU6,A.iRD,A.iRE,A.iPz,A.iPA,A.iRF,A.iRG,A.iRH,A.iRK,A.iRL,A.iRM,A.ksc,A.lG7,A.lG6,A.lFE,A.lEX,A.lEW,A.lEU,A.lEV,A.lAa,A.lBK,A.lD3,A.lBz,A.lD5,A.lBy,A.lBx,A.lBw,A.lBv,A.lnE,A.lnF,A.lpG,A.lzm,A.lwO,A.lwy,A.ltm,A.lrA,A.ltn,A.lry,A.lto,A.lrx,A.lrH,A.lrw,A.lrI,A.lrv,A.lrJ,A.lru,A.lrK,A.lrt,A.lvH,A.luN,A.lvF,A.luP,A.ll9,A.mAo,A.mAp,A.mzT,A.lLd,A.lLc,A.lMP,A.lMO,A.lRy,A.lKT,A.lKo,A.lKd,A.lKn,A.lOX,A.lOY,A.lP_,A.lP0,A.lP1,A.lP2,A.lP3,A.lP4,A.lP5,A.lP7,A.lQR,A.lP8,A.lPa,A.lPb,A.jRu,A.iX7,A.iX9,A.iXa,A.msE,A.m6Q,A.m6R,A.m6T,A.m6U,A.m6V,A.m6W,A.m6X,A.m6Y,A.m7D,A.m0Q,A.m1D,A.m0_,A.jYk,A.mo2,A.mnL,A.mm6,A.kZY,A.kZZ,A.kZV,A.kZW,A.mB2])
w(B.dW,[A.iND,A.iNE,A.iLB,A.iNY,A.iRC,A.meW,A.meU,A.meV,A.lyw,A.lxR,A.lD4,A.lD6,A.lD7,A.lD8,A.lD9,A.lDa,A.lp8,A.lp9,A.loF,A.lpa,A.lnG,A.lna,A.lnH,A.lnI,A.lzU,A.lzI,A.lz9,A.lzo,A.lya,A.luA,A.lvl,A.lvm,A.mzU,A.lS1,A.lLY,A.lM0,A.lN9,A.lMo,A.lNs,A.lRe,A.lRg,A.lKC,A.lKe,A.lOw,A.lOv,A.lOu,A.lOt,A.lOs,A.jRl,A.iWE,A.iWD,A.iWB,A.m8i,A.m6S,A.m54,A.m53,A.m11,A.m1r,A.m1s,A.m3A,A.m3s,A.lZL,A.mnq,A.mnr,A.mns,A.moJ,A.mm4,A.mm7,A.mm5,A.kZT,A.kZS])
v(A.cui,E.ai4)
v(A.emR,A.cui)
v(A.emG,E.Ol)
w(B.i,[A.brj,A.KF,A.bpg,A.dKj,A.c_O,A.clw,A.bro,A.et5,A.duA,A.eho,A.aW1,A.dzC])
x(A.cui,M.R3)})()
B.cF(b.typeUniverse,JSON.parse('{"c3h":{"k":[],"b":[]},"aZP":{"k":[],"b":[]},"brj":{"i":[],"b":[]},"aY6":{"k":[],"b":[]},"aWQ":{"k":[],"b":[]},"c42":{"m":["aWQ"]},"bus":{"m":["cq7"]},"bUv":{"k":[],"b":[]},"cq7":{"k":[],"b":[]},"c3A":{"m":["c3h"]},"esi":{"m":["aZP"]},"emR":{"ai4":["by"],"kp":["by"],"Y":[],"kp.R":"by"},"emG":{"Ol":["by"],"cG":["by"]},"ccU":{"m":["aY6<1>"]},"KF":{"i":[],"b":[]},"bpg":{"i":[],"b":[]},"dKj":{"i":[],"b":[]},"c_O":{"i":[],"b":[]},"clw":{"i":[],"b":[]},"bro":{"i":[],"b":[]},"et5":{"i":[],"b":[]},"duA":{"i":[],"b":[]},"eho":{"i":[],"b":[]},"aW1":{"i":[],"b":[]},"dzC":{"i":[],"b":[]},"eh1":{"m":["bUv"]}}'))
var y=(function rtii(){var x=B.L
return{Q:x("eY"),C:x("rP<er>"),V:x("rP<ep>"),B:x("rP<v2>"),D:x("rP<xI>"),F:x("zN<l>"),d:x("zN<e2>"),j:x("zN<e0>"),k:x("aZ"),I:x("e8"),J:x("o<fN>"),K:x("o<Lf>"),Z:x("o<Sz>"),P:x("o<Ol<by>>"),_:x("o<Om>"),a:x("o<IG>"),f:x("o<yL>"),u:x("o<rP<er>>"),g:x("o<rP<ep>>"),o:x("o<rP<v2>>"),A:x("o<rP<xI>>"),T:x("o<zN<l>>"),E:x("o<zN<e2>>"),q:x("o<zN<e0>>"),z:x("o<SC>"),c9:x("o<Oq>"),i:x("o<a4r>"),L:x("o<a4t>"),bT:x("o<f>"),R:x("o<fy>"),bn:x("o<dA>"),av:x("o<cH>"),c:x("o<dh>"),U:x("o<+(dR<m<k>>,jF)>"),ci:x("o<da<@>>"),s:x("o<l>"),aY:x("o<fM>"),p:x("o<b>"),Y:x("o<b(y)>"),n:x("dA"),r:x("aq<fr>"),cl:x("aq<m<k>>"),c1:x("aq<c42>"),t:x("aq<bus>"),w:x("eZ"),ax:x("a8"),W:x("er"),b:x("+(dR<m<k>>,jF)"),a5:x("+date,end,id,note,project,start(aZ,x,l,+(l,l,l,l),l,x)"),c7:x("hd"),aa:x("ef"),N:x("l"),G:x("by"),b9:x("ep"),cL:x("e2"),b3:x("e0"),m:x("v2"),aG:x("xI"),v:x("lX<l>"),O:x("aB<l>"),l:x("b"),x:x("aE<f?>"),e:x("aE<fS?>"),h:x("b(y)"),y:x("y"),cb:x("t"),S:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
F.blJ=new E.ai1(null,56,null)
F.cJY=new B.j(57367,"CarbonIcons","carbon_ui",!1)
F.cK2=new B.j(57397,"CarbonIcons","carbon_ui",!1)
F.cK3=new B.j(57400,"CarbonIcons","carbon_ui",!1)
F.cKa=new B.j(57409,"CarbonIcons","carbon_ui",!1)
F.aaf=new B.j(57414,"CarbonIcons","carbon_ui",!1)
F.cKd=new B.j(57418,"CarbonIcons","carbon_ui",!1)
F.aC9=new B.j(57433,"CarbonIcons","carbon_ui",!1)
F.cKh=new B.j(57434,"CarbonIcons","carbon_ui",!1)
F.cKl=new B.j(57448,"CarbonIcons","carbon_ui",!1)
F.cKm=new B.j(57450,"CarbonIcons","carbon_ui",!1)
F.cJS=new B.j(57352,"CarbonIcons","carbon_ui",!1)
F.dE7=new B.c4(F.cJS,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dEd=new B.c4(I.aC4,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dEp=new B.c4(I.aag,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dEz=new B.c4(I.Lr,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cJX=new B.j(57366,"CarbonIcons","carbon_ui",!1)
F.dED=new B.c4(F.cJX,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dEF=new B.c4(I.Ls,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.aDB=new B.c4(I.Lt,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cKg=new B.j(57430,"CarbonIcons","carbon_ui",!1)
F.dF1=new B.c4(F.cKg,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dF2=new B.c4(F.aC9,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cK1=new B.j(57393,"CarbonIcons","carbon_ui",!1)
F.dFf=new B.c4(F.cK1,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cKj=new B.j(57437,"CarbonIcons","carbon_ui",!1)
F.dFv=new B.c4(F.cKj,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dFL=new B.c4(I.aC3,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cKb=new B.j(57411,"CarbonIcons","carbon_ui",!1)
F.cKk=new B.j(57438,"CarbonIcons","carbon_ui",!1)
F.dOL=x([F.cKb,F.aaf,I.Lt,F.cKk],B.L("o<j>"))
F.cmN=new B.ak(0,6,12,6)
F.fob=new B.aE(F.cmN,y.e)
F.exx=new S.bj(null,null,null,null,null,null,null,null,null,F.fob,null,null,null,null,null,null,null,null,null,null,null,null,null,T.aJ)
F.cmK=new B.ak(0,14,16,14)
F.fol=new B.aE(F.cmK,y.e)
F.exD=new S.bj(null,null,null,null,null,null,null,null,null,F.fol,null,null,null,null,null,null,null,null,null,null,null,null,null,T.aJ)
F.fti=new A.dKj(Aj.l7)
F.fto=new A.KF(F.aDB,null)
F.dFg=new B.c4(F.aaf,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.fty=new A.KF(F.dFg,Am.p5)
F.cK8=new B.j(57406,"CarbonIcons","carbon_ui",!1)
F.dEK=new B.c4(F.cK8,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.ftz=new A.KF(F.dEK,null)
F.fw7=new A.eho(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pLh","oEr",()=>{var w,v,u=B.a([],B.L("o<e4>"))
for(w=$.nPn(),v=0;v<6;++v)u.push(w[v].d)
return u})
x($,"pIj","oCU",()=>{var w,v,u,t,s=B.a([],B.L("o<p0>"))
for(w=$.oEr(),v=w.length,u=0;u<w.length;w.length===v||(0,B.F)(w),++u){t=w[u]
s.push(M.wB(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["bHVO8uZpOZOsnry+8CaIQogKu+U="]=a.current})($__dart_deferred_initializers__);