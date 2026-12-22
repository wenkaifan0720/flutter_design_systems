((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A7,Y,A8,Aw,Ax,Ay,H,Az,A9,AA,A3,AB,AC,Z,AD,W,D,AE,AF,A={
q1o(d){var x=null
return H.ek(!1,Ar.mz(B.J(x,x,x,B.lJ(C.l,x,d.r,C.cU,B.mr(),new A.kII(d),x,x,C.em,!1,x,C.ep),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),new A.kI2(d),y.H),!0,!1,C.I,!0,!0)},
pdu(d){var x="Projects",w="\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639",v="Projekte",u=d.a.c,t=u.b.b,s=new D.e(t).i(x,w,"\u30d7\u30ed\u30b8\u30a7\u30af\u30c8",v)
u=u.z
return new E.a44(B.a([new E.OA(new D.e(t).i(x,w,"\u30d7\u30ed\u30b8\u30a7\u30af\u30c8",v),null),new E.OA(new D.e(t).i("Team","\u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0","Team"),null)],y.g),u.a,new A.kEV(d),s,null)},
pdM(d){var x=null,w=B.d(new D.e(d.a.c.b.b).i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),v=d.c
v.toString
v=B.V(v,C.a2,y.w).w.a.a<600?16:24
return new E.a40(w,x,B.a([d.gfG()],y.p),!0,v,x)},
pcH(d,e){return B.h(B.a([A.pdM(d),I.O(H.ek(!0,d.yx(new A.kAF(d,e)),!0,!1,C.I,!0,!1),1)],y.p),C.k,null,C.b,C.j,0,C.c)},
pce(d,e,f){var x,w,v,u,t,s=d.a.c
s=new D.e(s.b.b).qV(As.vC(s,e.a))
x=B.a([],y.p)
for(w=e.r,v=w.length,u=0;u<v;++u){t=w[u]
x.push(new E.Jd(A.bCf(d.a.c.aP(t)),32,null,null))}return E.p2C(x,f,s,32)},
q0r(d,e,f){return new H.bZ(E.p2P(new A.kzs(d,e),f),new H.ax("person-"+e,y.O))},
pd4(d,e,f){return new B.aZ(new A.kDq(d,e,f),null,d.gf4(),null)},
q1_(d){return B.h(B.a([A.pdM(d),I.O(H.ek(!0,d.xk(new A.kEr(d),1136),!0,!1,C.I,!0,!1),1)],y.p),C.k,null,C.b,C.j,0,C.c)},
q0c(d,e){var x,w=d.a.c.fq(e)
A:{if(w!=null){x=d.a.c.b.b
x=new D.e(x).mw(D.an(w.b,x))
break A}x=new D.e(d.a.c.b.b).i("No timer running","\u0644\u0627 \u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u306f\u6b62\u307e\u3063\u3066\u3044\u307e\u3059","Kein Timer l\xe4uft")
break A}return x},
pfs(d){var x,w,v,u,t=null,s=V.wU(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=new D.e(s).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(s).av(r)
w=q===0
v=w?t:new D.e(d.a.c.b.b).av(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=S.e6
break A}u=S.fd
break A}s=A.ox8(v,w?t:new D.e(d.a.c.b.b).i("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),t,x,u,s)
x=d.a.c.b.b
v=new D.e(x).i("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).av(p)
return B.a([s,A.ox8(t,t,new D.e(d.a.c.b.b).qU(o),v,t,x)],y.Z)},
q2P(d){var x,w,v,u=null,t=d.a.c.glL().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).i("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).qJ(x.gqY(),t)
x=A.ox8(u,u,new D.e(d.a.c.b.b).i("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x)
break A}return x},
pev(d,e,f){var x,w=null,v=d.c
v.toString
v=E.dT(v)
x=d.c
x.toString
x=B.a([B.J(w,w,w,B.d(e,w,w,w,w,w,w,w,w,w,v.b.e.v(E.dT(x).a.e),w,w,w,w,w),!1,w,w,w,w,w,!1,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.n,w),T.au],y.p)
C.d.D(x,f)
return new E.Sr(B.h(x,C.k,w,C.b,C.j,0,C.c),L.b4,w)},
q2X(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=V.wT(d.a.c),t=d.a.c,s=t.b.b
return A.pev(d,new D.e(s).i(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),B.a([new E.bYe(u.c,u.a,u.b,new D.e(s).i(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new A.lek(d),V.w8(t),null)],y.p))},
peQ(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e="Estimate and actual time",d="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",a0="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",a1="Gesch\xe4tzte und tats\xe4chliche Zeit",a2=a3.c
a2.toString
a2=E.dT(a2)
x=a3.c
x.toString
w=a2.b.r.v(E.dT(x).a.f)
x=new D.e(a3.a.c.b.b).i(e,d,a0,a1)
a2=y.p
v=B.a([],a2)
u=a3.a.c.glL().length
t=a3.a
if(u===0)v.push(B.d(new D.e(t.c.b.b).i("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),f,f,f,f,f,f,f,f,f,w,f,f,f,f,f))
else{u=t.c
t=u.b.b
s=B.d(new D.e(t).i("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit."),f,f,f,f,f,f,f,f,f,w,f,f,f,f,f)
t=new D.e(t).i(e,d,a0,a1)
u=V.wS(u)
r=B.a([],y.c)
for(q=V.wR(a3.a.c),p=q.length,o=y.e,n=0;n<q.length;q.length===p||(0,B.A)(q),++n){m=q[n]
l=B.a([],o)
for(k=m.b,j=k.length,i=0;i<k.length;k.length===j||(0,B.A)(k),++i){h=k[i]
g=h.b
if(g!=null)l.push(new P.cB(h.a/60,g/60))}r.push(new P.dj(m.a,l))}C.d.D(v,B.a([s,T.au,E.p2Y(new A.lea(a3),new A.leb(a3),a4,t,u,r)],a2))}return A.pev(a3,x,v)},
q73(d){var x=null
return Ar.mz(H.ek(!1,B.J(x,x,x,B.lJ(C.l,x,d.f,C.cU,B.mr(),new A.mvm(d),x,x,C.em,!1,x,C.ep),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),!0,!1,C.I,!0,!0),new A.mvv(d),y.H)},
phe(d){return new A.mnl(d)},
phI(d){var x
d.e.fQ(L.dw)
x=d.a.c
new A.mp0().$1(x.c)
x.O()},
mfc(d){var x=0,w=B.ai(y.H)
var $async$mfc=B.aj(function(e,f){if(e===1)return B.af(f,w)
for(;;)switch(x){case 0:x=2
return B.aa(d.bP(),$async$mfc)
case 2:if(f&&d.c!=null)d.a.c.nI()
return B.ag(null,w)}})
return B.ah($async$mfc,w)},
q5U(d){return new A.mmR(d)},
q6h(d){return new A.mnw(d)},
mpv(d,e){var x=0,w=B.ai(y.H),v,u
var $async$mpv=B.aj(function(f,g){if(f===1)return B.af(g,w)
for(;;)switch(x){case 0:x=e===G.dL&&d.a.c.ch!=null?3:4
break
case 3:x=5
return B.aa(d.bP(),$async$mpv)
case 5:if(!g||d.c==null){x=1
break}d.a.c.ee(null)
case 4:u=d.a.c
u.y=e
u.O()
case 1:return B.ag(v,w)}})
return B.ah($async$mpv,w)},
q6D(a1,a2,a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Aufgaben",f=a1.a.c,e=f.c,d=f.gjh(),a0=J.fI(a1.a.c.ax.a[7])&&e.gnW()
f=a1.a.c
x=y.p
w=B.a([a1.th(F.eHM,new D.e(f.b.b).i("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren"),f.ge3(),!0),a1.gfG()],x)
f=a1.a.c.b.b
f=E.p2Z(a1.e,new D.e(f).i("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.mr3(a1),new D.e(f).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"))
v=A.q5A(a1,a3)
u=a1.a.c
t=u.e
s=t?K.a26:K.Pu
u=u.b.b
f=B.a([f,Ah.uV(v,h,h,6,E.kj(B.d(t?new D.e(u).i("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(u).i("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),new E.iY(s,h,h,h,h),!1,h,new A.mr4(a1),!1),8)],x)
if(a3){v=new D.e(a1.a.c.b.b).i("View","\u0637\u0631\u064a\u0642\u0629 \u0627\u0644\u0639\u0631\u0636","\u8868\u793a","Ansicht")
u=B.a([],y.F)
for(t=y.u,r=0;r<2;++r){q=Aa.jX[r]
s=new D.e(a1.a.c.b.b)
u.push(new E.w0(q,[s.i("List","\u0642\u0627\u0626\u0645\u0629","\u30ea\u30b9\u30c8","Liste"),s.i("Table","\u062c\u062f\u0648\u0644","\u8868","Tabelle")][q.a],t))}f.push(new B.a6(C.B,h,h,new E.Su(u,a1.a.c.y,A.q6h(a1),!1,v,h,y.o),h))}if(e.giC()>0){v=B.a([],x)
u=e.a
if(u!==G.fS)v.push(E.p2G(new D.e(a1.a.c.b.b).ut(u),new A.mr5(a1),!0))
for(u=e.d,u=u.gaR(u);u.B();){t=u.gF()
v.push(new E.a41(a1.a.c.bp(t),!0,new A.mr6(a1,t),h))}for(u=e.e,u=u.gaR(u);u.B();){t=u.gF()
v.push(new E.a41(a1.a.c.aP(t),!0,new A.mr7(a1,t),h))}for(u=e.f,u=u.gaR(u);u.B();){t=u.gF()
s=new D.e(a1.a.c.b.b)
v.push(new E.a41([s.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),s.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),s.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][t.a],!0,new A.mr8(a1,t),h))}f.push(Al.i1(L.D,v,L.aq,C.w,8,8))}v=a1.a.c
if(v.e){u=y.N
v=E.hsh(new D.e(v.b.b).pg(Z.fH(v.d,u).a.a),h,K.b3k)
t=a1.a.c
s=t.b.b
p=new D.e(s).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
t=B.a([a1.th(F.ahY,new D.e(s).i("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),t.gpf(),!0)],x)
for(s=A.pgT(a1,Z.fH(a1.a.c.d,u)),o=y.aF,r=0;r<3;++r){n=s[r]
m=n.b
l=a1.a.c
k=B.mX(u)
k.D(0,l.d)
l=new Z.mo(k,o).gah(0)===0?h:n.c
t.push(new E.aIx(m,new E.biX(new E.iY(n.a,h,h,h,h),m,l,h,!1,!0,h),h))}f.push(I.b3(L.D,B.a([v,E.p34(t,p)],x),L.ay,C.w,L.D,6,8,h))}v=a0?K.a29:K.Pu
u=a1.a
if(a0){t=u.c
s=new D.e(t.b.b).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
j=s
s=t
t=j}else{t=u.c
s=new D.e(t.b.b).i("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
j=s
s=t
t=j}t=B.d(t,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
s=s.b
if(a0){u.toString
u=new D.e(s.b).i("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck.")}else{u.toString
u=new D.e(s.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an.")}u=B.d(u,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
s=B.a([],x)
if(a0){p=A.phe(a1)
s.push(E.kj(B.d(new D.e(a1.a.c.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,p,!1))}i=E.acg(s,new E.iY(v,h,h,h,h),u,t,h)
v=new A.msh()
u=a1.a.c
if(u.at!==N.cY)return a1.tO(new D.e(u.b.b).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",g),E.ox7(a1.xk(new A.mr9(v,f,a1,i),640),u.ge3()),w)
t=new D.e(u.b.b).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",g)
x=B.a([E.ox7(new H.a5(new A.mra(a1,a2,v,f,d,i),h),u.ge3())],x)
if(!a1.a.c.e){f=a1.c
f.toString
v=y.w
f=B.V(f,C.a2,v).w.a.a<600?16:24
u=a1.c
u.toString
if(B.V(u,C.a2,v).w.a.a<600)u=16
else{u=a1.c
u.toString
u=B.V(u,C.a2,v).w.a.a<600?16:24}s=a1.c
s.toString
x.push(new B.d_(h,h,f,u+B.V(s,C.b_,v).w.r.d,h,h,E.p2N(K.wZ,B.d(new D.e(a1.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),A.q5U(a1)),h))}return a1.tO(t,new B.ab(C.L,h,C.Y,C.l,x,h),w)},
q51(d,e){var x,w,v,u,t,s=null,r=e.a,q=y.N,p=B.ci([r],q),o=d.a.c
if(o.e)x=Z.fH(o.d,q).a.k(0,r)
else{q=o.ch
x=(q==null?s:q.c.a)===r}w=d.a.c.aP(e.e)
r=d.a.c.e?new B.fd(!0,B.cG(E.biV(!1,s,new A.mdS(),s,!1,x),!0,s),s):new E.Jd(A.bCf(w),40,s,s)
q=D.an(e.b,d.a.c.b.b)
o=d.c
o.toString
o=B.R(o,C.z)
o=o==null?s:o.gR()
q=B.d(q,s,s,(o==null?C.x:o).W(15)/15>=1.2?4:s,s,s,s,s,s,s,s,s,s,s,s,s)
v=d.a.c.bp(e.d)
u=d.a.c.b.b
o=u===G.a5?"\u060c ":" \xb7 "
u=B.d(v+o+new D.e(u).fD(e.f),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
o=d.a.c.e?s:A.q6w(d,e)
t=E.Az(new B.a_(!0,new A.JT(24,r,s),s),new A.mdT(d,e),x,u,q,o)
r=d.a.c
if(r.e)t=new B.cI(B.J(s,s,x,t,!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.n,s),s)
r=r.b.b
q=e.y?new D.e(r).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(r).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
return E.p30(t,B.a([new Av.eo(q,s,new A.mdU(d,p,e),!1,s),new Av.eo(new D.e(r).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),s,new A.mdV(d,p),!0,s)],y.C))},
pgT(d,e){var x,w,v,u=e.gfg(e)&&J.mU(d.a.c.ax.a[7],new A.meO(e)).cL(0,new A.meP()),t=d.a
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
return B.a([new B.Ps(K.Pu,x,new A.meQ(d,e,u)),new B.Ps(F.a28,new D.e(w).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.meR(d,e)),new B.Ps(F.eHK,new D.e(w).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.meS(d,e))],y.K)},
q6w(d,e){var x,w,v,u,t,s,r,q=null,p="Task actions",o="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",n="Aufgabenaktionen",m=d.a.c.b.b,l=new D.e(m).i(p,o,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",n),k=m===G.a5?"\u060c ":" \xb7 ",j=e.a
m=new D.e(m).i(p,o,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",n)
x=y.x
w=B.a([],x)
for(v=A.pgT(d,B.ci([j],y.N)),u=0;u<3;++u){t=v[u]
s=B.a([],x)
r=t.b
if(r===new D.e(d.a.c.b.b).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"))s.push(new E.XS("",q,q,!1,!0))
s.push(new E.XS(r,t.c,q,r===new D.e(d.a.c.b.b).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),!1))
C.d.D(w,s)}return new E.bYl(w,new A.mpb(l+k+j),m,q)},
bzW(d,e,f){var x=0,w=B.ai(y.H),v,u,t
var $async$bzW=B.aj(function(g,h){if(g===1)return B.af(h,w)
for(;;)switch(x){case 0:u=d.a.c.ch
t=e.k(0,u==null?null:u.c.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.aa(d.bP(),$async$bzW)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ag(v,w)}})
return B.ah($async$bzW,w)},
phw(d,e){return A.bzW(d,e,new A.moK(d,e))},
eDp(d,e){var x=0,w=B.ai(y.H),v,u,t
var $async$eDp=B.aj(function(f,g){if(f===1)return B.af(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.aa(A.nr_(null,new A.moo(d),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$eDp)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.aa(A.bzW(d,e,new A.mop(d,e,u)),$async$eDp)
case 5:case 4:return B.ag(null,w)}})
return B.ah($async$eDp,w)},
q6N(d){var x=null,w=d.a.c.gfN(),v=d.a.c,u=v.e,t=y.p
u=B.a([E.p2H(new A.msB(d),w,new A.msC(),d.gkA(),new D.e(v.b.b).i("Select every row on this page","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0635\u0641\u0648\u0641 \u0647\u0630\u0647 \u0627\u0644\u0635\u0641\u062d\u0629","\u3053\u306e\u30da\u30fc\u30b8\u306e\u884c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Zeilen dieser Seite ausw\xe4hlen"),u,y.G)],t)
if(d.a.c.gfN().giF()>1){w=d.a.c
v=new D.e(w.b.b).i("Pages","\u0627\u0644\u0635\u0641\u062d\u0627\u062a","\u30da\u30fc\u30b8","Seiten")
C.d.D(u,B.a([Q.m,new B.a6(C.B,x,x,new E.a43(w.gfN().r,d.a.c.gfN().giF(),d.a.c.gfN().gti(),v,x),x)],t))}return B.h(u,C.k,x,C.b,C.j,0,C.c)},
q5A(d,e){var x=d.a.c,w=new A.mlI(x.c,d)
if(!e)return w.$1(A.q61(d))
return new E.bYs(new A.mlz(w),new A.mlA(d),new D.e(x.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),520,null)},
ph4(d,e,a0,a1){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Labels",j="Assignee",i="Zust\xe4ndig",h=new D.e(d.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt"),g=y.s,f=B.a([],g)
for(x=0;x<3;++x)f.push(G.bq[x].a)
w=y.N
v=E.hso(l,l,d.a.c.gkZ(),h,new A.mir(a0),f,e.d,w)
f=d.c
f.toString
f=B.R(f,C.z)
h=f==null?l:f.gR()
h=(h==null?C.x:h).W(15)
f=new D.e(d.a.c.b.b).i("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
u=e.a
t=B.a([],y.Q)
for(s=y.a3,x=0;x<3;++x){r=G.hp[x]
q=new D.e(d.a.c.b.b)
t.push(new E.CK(r,[q.i("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),q.i("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),q.i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][r.a],s))}f=E.hu5(t,f,new A.mis(a0),u,y.b3)
u=new D.e(d.a.c.b.b).i("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
t=e.b
s=B.a([],y.M)
for(q=y.P,x=0;x<3;++x){r=N.hB[x]
p=new D.e(d.a.c.b.b)
s.push(new E.CK(r,[p.i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),p.i("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),p.i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][r.a],q))}q=y.p
t=B.a([f,E.hu5(s,u,new A.mit(a0),t,y.cL)],q)
u=d.c
u.toString
u=B.R(u,C.z)
f=u==null?l:u.gR()
f=(f==null?C.x:f).W(15)
u=d.a
if(a1){u=u.c.b.b
u=B.h(B.a([v,E.hso(l,l,new D.e(u).glk(),new D.e(u).i(k,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",k),new A.miv(a0),G.bW,e.f,y.n)],q),C.k,l,C.b,C.j,12,C.c)
s=new D.e(d.a.c.b.b).i(j,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",i)
g=B.a([],g)
for(x=0;x<5;++x)g.push(G.aY[x].a)
g=B.a([u,E.hso(l,l,d.a.c.gje(),s,new A.miw(a0),g,e.e,w)],q)}else{u=u.c.b.b
s=new D.e(u).i(j,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",i)
u=new D.e(u).i("Anyone","\u0623\u064a \u0634\u062e\u0635","\u5168\u54e1","Alle")
p=B.a([],g)
for(x=0;x<5;++x)p.push(G.aY[x].a)
o=d.a.c
g=B.a([],g)
for(x=0;x<5;++x){n=G.aY[x].a
if(e.e.k(0,n))g.push(n)}g=E.oxa(o.gje(),u,s,new A.mix(a0),p,g,w)
w=d.a.c.b.b
u=new D.e(w).i(k,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",k)
s=new D.e(w).i("Any label","\u0623\u064a \u0648\u0633\u0645","\u3059\u3079\u3066\u306e\u30e9\u30d9\u30eb","Alle Labels")
p=B.a([],y.L)
for(x=0;x<3;++x){m=G.bW[x]
if(e.f.k(0,m))p.push(m)}g=B.a([v,B.h(B.a([g,E.oxa(new D.e(w).glk(),s,u,new A.miy(a0),G.bW,p,y.n)],q),C.k,l,C.b,C.j,12,C.c)],q)}return B.h(B.a([new X.hf(t,160*(h/15),10,l),Q.m,new X.hf(g,160*(f/15),10,l)],q),C.k,l,C.b,C.f,0,C.c)},
mj9(d){var x=0,w=B.ai(y.H),v,u,t
var $async$mj9=B.aj(function(e,f){if(e===1)return B.af(f,w)
for(;;)switch(x){case 0:u=d.a.c.c.nf()
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.aa(A.nr_(new A.mkA(d,u),new A.mkB(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$mj9)
case 2:return B.ag(null,w)}})
return B.ah($async$mj9,w)},
q61(d){return new A.mn_(d)},
pkv(d){return new H.a5(new A.nj6(d),null)},
nr_(d,e,f,g,h,i){var x,w,v,u=null
if(B.V(g,C.a2,y.w).w.a.a<600){x=B.aC(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.nrX(x,i))
return E.pyy(e,g,v==null?C.ar:v,w,i)}return E.eTk(new A.nrY(d,h,e,f,i),g,i)},
q7Y(d){var x=new D.e(d.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),w=B.a([d.gfG()],y.p)
return d.tO(x,d.yx(new A.mHb(d)),w)},
pi7(d){var x=null,w=d.a.c,v=new D.e(w.b.b).rp(w.ay)
w=d.a.c.b.b
return I.D(B.a([d.J7(K.JR,new D.e(w).i("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche"),new A.mAP(d)),Af.dS,I.O(B.J(x,x,x,new B.a_(!0,new H.a5(new A.mAQ(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),1),Af.dS,d.J7(K.z_,new D.e(w).i("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"),new A.mAR(d))],y.p),C.i,x,C.b,C.j,0,x,x)},
pi4(d){var x,w,v,u,t,s,r,q,p=null,o=d.a.c,n=o.ay,m=o.fT(n)
o=d.a.c
x=o.b.e
w=As.w9(o)
o=d.c
o.toString
v=E.dT(o).b
o=d.c
o.toString
u=E.dT(o).a
o=d.a.c.b.b
t=new D.e(o).go6()
s=E.p2O(p,p,p,w.b,p,new D.e(o).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme"),new D.e(o).qg(m,x),160,w.a,t)
t=v.r
o=u.f
r=y.p
q=B.h(B.a([B.d(new D.e(d.a.c.b.b).i("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),p,p,p,p,p,p,p,p,p,t.v(o),p,p,p,p,p),AU.iE,B.d(new D.e(d.a.c.b.b).av(x),p,p,p,p,p,p,p,p,p,v.b.v(u.e),p,p,p,p,p),Ae.bn,B.d(new D.e(d.a.c.b.b).pV(m,x),p,p,p,p,p,p,p,p,p,t.v(o),p,p,p,p,p)],r),C.v,p,C.b,C.j,0,C.c)
o=B.a([],r)
t=d.c
t.toString
t=B.R(t,C.z)
t=t==null?p:t.gR()
if((t==null?C.x:t).W(15)/15>=1.2)C.d.D(o,B.a([B.P(s,p,p),T.au,q],r))
else o.push(I.D(B.a([s,A6.eK,I.O(q,1)],r),C.i,p,C.b,C.j,0,p,p))
if(d.a.c.mV(n).length!==0)C.d.D(o,B.a([W.jB,K.b31,W.jB,A.q8b(d,n)],r))
o.push(Q.m)
t=A.mCi(d)
o.push(E.BA(!1,B.d(new D.e(d.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),K.wZ,!1,p,t))
return new E.Sr(B.h(o,C.k,p,C.b,C.j,0,C.c),L.b4,p)},
pi1(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=a6.a.c,a4=a3.ay,a5=a3.mV(a4)
if(a5.length===0)return E.acg(C.ar,F.b3g,a2,B.d(new D.e(a6.a.c.b.b).i("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),a2)
x=new A.mAG(a6,a4)
a3=a6.a.c.p9(a4,a7)
w=y.p
v=B.a([],w)
for(u=a6.a.c.o3(a4),t=u.length,s=y.w,r=y.b0,q=0;q<u.length;u.length===t||(0,B.A)(u),++q){p=u[q]
o=a6.c
o.toString
o=B.V(o,C.z,s)
o=o==null?a2:o.w
o=o==null?a2:o.gR()
o=(o==null?C.x:o).W(15)
n=a6.a
o=o/15>=1.2?new D.e(n.c.b.b).o2(p)+"\n"+B.aH(x.$1(p)):new D.e(n.c.b.b).o2(p)
n=a6.c
n.toString
n=B.V(n,C.z,s)
n=n==null?a2:n.w
n=n==null?a2:n.gR()
if((n==null?C.x:n).W(15)/15>=1.2)n=a2
else{n=x.$1(p)
m=a6.c.q(r)
m=m==null?a2:m.w
if(m==null)m=$.eTP()
l=a6.c.q(r)
l=l==null?a2:l.w
if(l==null)l=$.eTP()
l=new B.K(n,a2,m.b.e.v(l.a.f),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2)
n=l}m=B.a([],w)
for(l=C.d.gaR(a5),k=new B.mq(l,new A.mAy(p));k.B();){j=l.gF().a
i=j[4]
h=a6.a.c.b.b
g=D.an(j[3],h)
h=new D.e(h).h9(j[5])
f=new D.e(a6.a.c.b.b).h9(j[1])
e=a6.a.c
d=e.b.b===G.a5?"\u060c ":" \xb7 "
e=e.bp(j[4])
a0=a6.c
a0.toString
a0=B.V(a0,C.z,s)
a0=a0==null?a2:a0.w
a0=a0==null?a2:a0.gR()
a0=(a0==null?C.x:a0).W(15)/15>=1.2?"\n"+new D.e(a6.a.c.b.b).av(j[1]-j[5]):""
a1=a6.c
a1.toString
a1=B.V(a1,C.z,s)
a1=a1==null?a2:a1.w
a1=a1==null?a2:a1.gR()
j=(a1==null?C.x:a1).W(15)/15>=1.2?a2:new B.n(AO.r2,new B.K(new D.e(a6.a.c.b.b).av(j[1]-j[5]),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),a2)
m.push(new E.Oz(new B.K(g,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),new B.K(h+"\u2013"+f+d+e+a0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),new A.JT(24,new A.bw4(i,a2),a2),j,a2,!1,a2))}v.push(new E.aIk(new B.K(o,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),B.h(m,C.k,a2,C.b,C.j,0,C.c),n,p,a2))}return E.p2z(v,a3,AW.dX,!0,new A.mAz(a6,a4),y.k)},
q8b(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Hours logged",j="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",i="\u8a18\u9332\u3057\u305f\u6642\u9593",h="Erfasste Stunden",g=y.k,f=J.lp(7,g)
for(x=0;x<7;++x)f[x]=B.T(B.al(e),B.ap(e),B.aE(e)+x,0,0,0,0)
w=d.a.c.hD(e)
v=y.s
u=B.a([],v)
for(g=H.a1(f,0,g),t=J.S(g.a),g=g.b,s=new H.a2(t,g);s.B();){r=s.c
r=r>=0?new B.v(g+r,t.gF()):B.N(B.Z())
q=d.a.c.b.b
u.push(new D.e(q).gcF()[B.b0(r.b)-1]+" "+new D.e(q).av(w[r.a]))}g=d.a.c.b.b
t=new D.e(g).i(k,j,i,h)
g=C.d.an(u,new D.e(g).i(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=f[p]
u=d.a.c.b.b
v.push(u===G.a5?G.cj[B.b0(o)-1]:new D.e(u).gcF()[B.b0(o)-1])}u=new D.e(d.a.c.b.b).i(k,j,i,h)
s=B.a([],y.e)
for(r=H.a1(w,0,y.S),q=J.S(r.a),r=r.b,n=new H.a2(q,r);n.B();){m=n.c
m=m>=0?new B.v(r+m,q.gF()):B.N(B.Z())
s.push(new P.cB(m.a,m.b/60))}u=B.a([new P.dj(u,s)],y.c)
s=new D.e(d.a.c.b.b).i(k,j,i,h)
r=d.c
r.toString
r=B.R(r,C.z)
r=r==null?l:r.gR()
return B.J(l,l,l,new B.a_(!0,E.p2D(v,new A.mHv(d),160*C.h.E((r==null?C.x:r).W(15)/15,1,1.6),s,u),l),!1,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,t,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.n,g)},
mBt(d){var x=0,w=B.ai(y.H),v,u,t
var $async$mBt=B.aj(function(e,f){if(e===1)return B.af(f,w)
for(;;)switch(x){case 0:u=new B.ar(null,y.f)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.aa(A.nr_(new A.mC9(u,d),new A.mCa(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$mBt)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.eTl(t,B.d(new D.e(d.a.c.b.b).i("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ag(null,w)}})
return B.ah($async$mBt,w)},
mCi(d){return new A.mCq(d)},
q7z(d){return new A.mCE(d)},
mGd(d){var x=0,w=B.ai(y.H),v
var $async$mGd=B.aj(function(e,f){if(e===1)return B.af(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.aa(E.eTk(new A.mGK(d),v,y.y),$async$mGd)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.e0(G.bj)}return B.ag(null,w)}})
return B.ah($async$mGd,w)},
oBe(d,e,f,g,h,i,j){var x,w,v,u=null,t=B.d(e,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),s=d.c
s.toString
s=B.R(s,C.z)
s=s==null?u:s.gR()
s=(s==null?C.x:s).W(15)/15>=1.2?B.d(f.$1(i),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u):u
x=d.c
x.toString
x=B.R(x,C.z)
x=x==null?u:x.gR()
if((x==null?C.x:x).W(15)/15>=1.2)x=u
else{x=f.$1(i)
w=d.c
w.toString
w=E.dT(w)
v=d.c
v.toString
v=B.d(x,u,u,u,u,u,u,u,u,u,w.b.e.v(E.dT(v).a.f),u,u,u,u,u)
x=v}return E.Az(u,new A.mA6(i,d,e,h,f,g,j),!1,s,t,x)},
q7K(a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="Weekly target",d="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a0="Wochenziel",a1=a3.a.c.b,a2=a3.c
a2.toString
a2=E.dT(a2)
x=a3.a.c.aP("maya")
w=new D.e(a3.a.c.b.b).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
v=A.bCf(x)
u=B.d(x,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
t=a3.a.c.b.b
u=E.Az(new A.JT(24,new E.Jd(v,40,g,g),g),g,!1,B.d(new D.e(t).i(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),u,g)
a2=a2.a.at
t=B.d(new D.e(t).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,B.bV(g,g,a2,g,g,g,g,g,g,g,g,g,g,g,g,g,g,!0,g,g,g,g,g,g,g,g),g,g,g,g,g)
v=y.p
t=B.a([u,E.Az(new A.JT(24,new E.iY(F.b38,g,a2,g,g),g),A.q7z(a3),!1,g,t,g)],v)
a2=a3.a.c.b.b
u=new D.e(a2).i("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a2=A.oBe(a3,new D.e(a2).i("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(a2).gCY(),new A.mEF(a1),N.j0,a1.a,y.h)
s=new D.e(a3.a.c.b.b).i("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
r=a1.d
if(r==null)r=0
r=B.a([a2,A.oBe(a3,s,new A.mEG(a3),new A.mEH(a1),Ax.yR,r,y.i),A.oBe(a3,new D.e(a3.a.c.b.b).i("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.mEI(),new A.mEJ(a1),G.ix,a1.b,y.aa)],v)
s=a3.a.c.b.b
a2=new D.e(s).i(e,d,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a0)
q=a1.e
q=B.a([new B.n(new B.L(8,8,8,8),E.p2X(new A.mEK(a3),5,60,5,new A.mEL(a1),new D.e(s).i(e,d,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a0),q/60),g)],v)
s=new D.e(a3.a.c.b.b).i("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
p=B.a([],v)
for(o=a3.a.c.b.b,o=[new B.v(new D.e(o).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),C.fz),new B.v(new D.e(o).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),C.d1)],n=0;n<2;++n){m=o[n]
l=m.b
k=a3.c
k.toString
j=R.eK()
j=A1.j1(k,new B.cM(l,!R.eK(),!1,!1,j,C.aS),!0)
k=R.eK()?"\u2318":"Ctrl"
i=l.a
h=B.ovH(i)
i=h==null?C.agI.u(0,i):h
if(i==null)i=""
i=B.a([new E.aIn(k,g),new E.aIn(i,g)],v)
p.push(new E.Oz(new B.K(m.a,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g,new B.dn(new B.fZ(g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,j,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,C.n,g,g,g,g),!1,!1,g,!0,!1,new I.b4(C.w,C.b,C.f,C.i,g,C.c,g,4,i,g),g),g,!1,g))}o=a3.a.c.b.b
m=new D.e(o).i("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
o=B.a([new B.n(new B.L(6,6,6,6),I.D(B.a([F.b3h,Ab.aC,I.O(B.d(new D.e(o).i("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),1)],v),C.v,g,C.b,C.j,0,g,g),g)],v)
k=new D.e(a3.a.c.b.b).i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")
v=B.a([a3.gfG()],v)
return a3.tO(k,a3.yx(new A.mEM(new A.mG2(),new A.AP(w,t,g),new A.AP(m,o,g),new A.AP(u,r,g),new A.AP(a2,q,g),new A.AP(s,p,g),a3)),v)},
qb9(d){var x=d.a.c.b.b,w=new D.e(x).i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute")
x=B.a([d.th(K.a27,new D.e(x).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),d.giN(),!0),new H.bZ(d.gfG(),d.at)],y.p)
return d.tO(w,d.yx(new A.mZ8(d)),x)},
qar(b4,b5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2=null,b3=b4.c
b3.toString
b3=B.R(b3,C.z)
b3=b3==null?b2:b3.gR()
x=b5>=560*((b3==null?C.x:b3).W(15)/15)
w=x?Math.floor((b5-16)/2):b5
v=b4.a.c.go8()
b3=b4.a.c
u=b3.b.b
t=new D.e(u).i("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
b3=B.fE(v.length===0?E.Az(b2,b2,!1,b2,B.d(new D.e(u).i("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2):E.p2W(new A.mTU(b4),v,new A.mTV(b4),b3.gqS(),y.G),N.hI,b2,b2)
u=b4.a.c.b.b
s=B.d(new D.e(u).i("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
u=v.length===0?b2:new D.e(u).pb(new B.aT(v,new A.mTW(),B.aP(v).m("aT<1>")).gah(0),v.length)
u=u==null?b2:B.d(u,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
r=y.p
s=B.a([b3,E.Az(F.fPO,new A.mTX(b4),!1,u,s,b2)],r)
q=b4.a.c.goQ()
u=new D.e(b4.a.c.b.b).i("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
b3=B.a([],r)
if(q.length===0)b3.push(E.Az(b2,b2,!1,b2,B.d(new D.e(b4.a.c.b.b).i("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2))
for(p=H.a1(q,0,y._),o=J.S(p.a),p=p.b,n=new H.a2(o,p),m=y.w,l=y.O;n.B();){k=n.c
k=k>=0?new B.v(p+k,o.gF()):B.N(B.Z())
j=k.b
i=j.a
h=i[4]
g=b4.a.c.b.b
f=D.an(i[3],g)
g=new D.e(g).o7(j)
e=b4.c
e.toString
e=B.V(e,C.z,m)
e=e==null?b2:e.w
e=e==null?b2:e.gR()
if((e==null?C.x:e).W(15)/15>=1.2)e="\n"
else e=b4.a.c.b.b===G.a5?"\u060c ":" \xb7 "
b3.push(new E.Oz(new B.K(f,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.K(g+e+b4.a.c.bp(i[4]),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.JT(24,new A.bw4(h,b2),new H.ax("today-blocks-lead-"+k.a,l)),b2,b2,!1,b2))}b3.push(E.Az(F.fPI,new A.mTG(b4),!1,b2,B.d(new D.e(b4.a.c.b.b).i("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2))
d=new A.AP(u,b3,Y.op)
a0=b4.a.c.gns()
b3=new D.e(b4.a.c.b.b).i("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
u=B.a([],r)
if(a0.length===0)u.push(E.Az(b2,b2,!1,b2,B.d(new D.e(b4.a.c.b.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2))
for(p=a0.length,a1=0;a1<a0.length;a0.length===p||(0,B.A)(a0),++a1){a2=a0[a1]
o=b4.a.c.b.b
n=D.an(a2.b,o)
o=new D.e(o).gcF()[B.b0(a2.f)-1]
k=b4.c
k.toString
k=B.V(k,C.z,m)
k=k==null?b2:k.w
k=k==null?b2:k.gR()
if((k==null?C.x:k).W(15)/15>=1.2)k="\n"
else k=b4.a.c.b.b===G.a5?"\u060c ":" \xb7 "
u.push(new E.Oz(new B.K(n,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.K(o+k+b4.a.c.bp(a2.d),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.JT(24,F.eHV,new H.ax("today-later-lead-"+a2.a,l)),b2,new A.mTH(b4,a2),!1,b2))}a3=new A.AP(b3,u,Y.oq)
b3=new D.e(b4.a.c.b.b).i("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
u=B.a([],r)
for(a1=0;a1<5;++a1){a4=G.aY[a1]
p=a4.a
o=a4.b
n=A.bCf(D.an(o,b4.a.c.b.b))
m=b4.a.c
o=D.an(o,m.b.b)
a5=m.fq(p)
A:{if(a5!=null){m=b4.a.c.b.b
m=D.an(a5.b,m)
break A}m=new D.e(b4.a.c.b.b).i("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}u.push(new E.Oz(new B.K(o,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.K(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.JT(40,new E.Jd(n,40,b2,new H.ax("today-team-lead-"+p,l)),b2),b2,b2,!1,b2))}p=b4.c
p.toString
p=B.R(p,C.z)
p=p==null?b2:p.gR()
p=(p==null?C.x:p).W(1)
o=b4.a.c.ig(G.ek)
a6=new M.fn(new A.mTI(b4,p>=1.6),b4.a.c.a.f.$0(),o,b2,y.I)
o=b4.c
o.toString
a7=E.dT(o).b
o=b4.c
o.toString
a8=E.dT(o).a
o=b4.a.c.b.b
p=$.cK()
n=new D.e(o).gcF()[B.b0(p)-1]
m=o===G.a5?"\u060c ":" \xb7 "
p=B.d(n+m+new D.e(o).fD(p),b2,b2,b2,b2,b2,b2,b2,b2,b2,a7.r.v(a8.f),b2,b2,b2,b2,b2)
o=new D.e(b4.a.c.b.b).i("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
n=x?a7.a:a7.b
a9=B.h(B.a([p,Ae.bn,B.J(b2,b2,b2,B.d(o,b2,b2,b2,b2,b2,b2,b2,b2,b2,n.v(a8.e),b2,b2,b2,b2,b2),!1,b2,b2,b2,b2,b2,!1,b2,!1,b2,b2,!0,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,C.n,b2)],r),C.v,b2,C.b,C.j,0,C.c)
b0=new H.bZ(A.qad(b4,w),b4.z)
b1=new H.bZ(A.qaA(b4,w),b4.as)
if(!x)return B.h(B.a([a9,Q.m,b0,Q.m,b1,O.b0,B.fE(new H.bZ(new A.AP(t,s,A5.l9),b4.Q),b2,b2,b2),O.b0,d,O.b0,new A.AP(b3,u,Y.lA),O.b0,a6,O.b0,a3],r),C.k,b2,C.b,C.j,0,C.c)
p=new A.mTZ(w)
b3=B.a([a9,O.b0,p.$2(b0,b1),A3.n3,p.$2(new A.a_i(t,b2),new A.a_i(b3,b2))],r)
t=b4.Q
if(v.length!==0)b3.push(new X.hf(B.a([new H.bZ(E.biY(s,b2,A5.l9),t),E.biY(u,b2,Y.lA)],r),0,16,b2))
else b3.push(p.$3$level(new H.bZ(E.biY(s,b2,A5.l9),t),E.biY(u,b2,Y.lA),!1))
b3.push(A3.n3)
b3.push(I.D(B.a([new B.u(w,b2,B.h(B.a([d,A3.n3,a3],r),C.k,b2,C.b,C.j,0,C.c),b2),A6.eK,new B.u(w,b2,a6,b2)],r),C.v,b2,C.b,C.j,0,b2,b2))
return new B.a6(C.L,b2,b2,new B.u(w*2+16,b2,B.h(b3,C.k,b2,C.b,C.j,0,C.c),b2),b2)},
qad(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.ax.a[8],j=l.fq("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gjo()
v=B.aP(w).m("aT<1>")
u=B.aL(new B.aT(w,new A.mR5(k),v),v.m("b2.E"))
w=d.c
w.toString
t=E.dT(w).a
w=d.c
w.toString
s=E.dT(w).b
r=B.hE(d.a.c.ax.a[0])
w=new A.mQS(d,k,s,x,t)
if(x){v=d.a.c.bp(j.d)
q=d.c
q.toString
q=B.R(q,C.z)
q=q==null?m:q.gR()
if((q==null?C.x:q).W(15)/15>=1.2)q="\n"
else q=d.a.c.b.b===G.a5?"\u060c ":" \xb7 "
p=v+q+new D.e(d.a.c.b.b).pj(k.a)}else{if(r!=null){v=r.a
v=v[1]===G.lB&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
v=new D.e(v.b.b).li(r,v.aP(r.a[3]))
p=v}else{v=u.length===0?new D.e(d.a.c.b.b).i("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."):m
p=v}}v=d.a
v=x?new D.e(v.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(v.c.b.b).i("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
q=s.r
v=B.d(v,AQ.mz,m,m,m,m,m,m,m,m,q.Am(x?t.Q:t.f,0.8),m,m,m,m,m)
o=d.a
if(x){o=o.c.b.b
o=D.an(j.b,o)}else o=new D.e(o.c.b.b).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
n=y.p
o=B.a([v,A2.eE,B.d(o,N.jG,m,m,m,m,m,m,m,m,s.d.v(t.e),m,m,m,m,m)],n)
if(p!=null)o.push(B.d(p,m,m,m,m,m,m,m,m,m,q.v(t.f),m,m,m,m,m))
if(x){v=d.a.c.ig(G.ek)
o.push(new M.fn(new A.mR6(d,s,t),d.a.c.a.f.$0(),v,m,y.I))}v=B.h(o,C.k,m,C.b,C.j,0,C.c)
q=d.a
if(l)l=w.$1(q.c.a.f.$0())
else{l=q.c.ig(C.es)
l=new M.fn(new A.mR7(w),d.a.c.a.f.$0(),l,m,y.I)}return new H.a5(new A.mR8(x,d,u,new A.mS0(d,u,x),e,new E.Sr(B.h(B.a([v,new B.n(AM.e9,l,m)],n),C.k,m,C.cs,C.j,0,C.c),L.b4,AP.m3)),N.jj)},
qaA(d,e){var x,w,v,u=$.cK(),t=B.T(B.al(u),B.ap(u),B.aE(u)+(1-B.b0(u)),0,0,0,0),s=d.a.c.fT(t),r=d.a.c.hD(t)
u=d.a.c
x=new D.e(u.b.b).cH(u.gjo().length)
w=new D.e(d.a.c.b.b).av(s)
v=Math.floor((e-8)/2)
u=d.a.c.b.b
return new H.a5(new A.mUQ(e,d,new A.coL(new D.e(u).i("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),x,new A.mUR(d),A7.vJ),new A.coL(new D.e(u).i("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),w,new A.mUS(d),A7.vK),v,new A.eJL(new D.e(u),r,null)),null)},
q9O(d,e){var x,w,v,u,t,s,r,q=null,p=d.a.c,o=p.ax.a[8]
o=o==null?q:o.b
x=e.a
w=D.an(e.b,p.b.b)
p=y.O
v=e.y
if(v){u=d.c
u.toString
u=B.bV(q,q,E.dT(u).a.f,q,C.l2,q,q,q,q,q,q,q,q,q,q,q,q,!0,q,q,q,q,q,q,q,q)}else u=q
u=B.d(w,q,q,q,q,q,q,q,q,q,u,q,q,q,q,q)
t=B.d(d.a.c.bp(e.d),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
s=B.cG(E.biV(!1,q,new A.mPH(),q,!1,v),!0,q)
if(o===x){o=new D.e(d.a.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")
r=d.c
r.toString
o=B.J(q,q,q,new E.iY(F.eHu,q,E.dT(r).a.Q,q,AS.l8),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,o,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.n,q)}else o=q
return new B.cI(B.J(q,q,v,E.Az(new A.JT(24,new B.a_(!0,new B.fd(!0,s,q),q),new H.ax("today-plan-lead-"+x,p)),new A.mPI(d,e),!1,t,u,o),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.n,q),new H.ax("plan-"+x,p))},
bCf(d){var x=y.bw
x=B.Ei(new B.aT(B.a(d.split(" "),y.s),new A.nmW(),x),2,x.m("b2.E"))
return B.uI(x,new A.nmE(),B.as(x).m("b2.E"),y.N).ky(0)},
ofX(d){var x=0,w=B.ai(y.l),v
var $async$ofX=B.aj(function(e,f){if(e===1)return B.af(f,w)
for(;;)switch(x){case 0:x=3
return B.aa(AN.wk(B.bO(["packages/polariscope_ui/Archivo",B.a(["packages/polariscope_ui/assets/fonts/Archivo.ttf"],y.s)],y.N,y.a)),$async$ofX)
case 3:v=new A.c2v(d,null)
x=1
break
case 1:return B.ag(v,w)}})
return B.ah($async$ofX,w)},
ccz:function ccz(d,e,f){this.c=d
this.d=e
this.a=f},
ccR:function ccR(){var _=this
_.e=_.d=$
_.c=_.a=null},
jcz:function jcz(){},
jcA:function jcA(d){this.a=d},
jeC:function jeC(d){this.a=d},
jeD:function jeD(d){this.a=d},
jdj:function jdj(d,e){this.a=d
this.b=e},
jdk:function jdk(d,e,f){this.a=d
this.b=e
this.c=f},
jbW:function jbW(d,e){this.a=d
this.b=e},
jbX:function jbX(d,e,f){this.a=d
this.b=e
this.c=f},
jbd:function jbd(d,e){this.a=d
this.b=e},
jdX:function jdX(d,e,f){this.a=d
this.b=e
this.c=f},
jdz:function jdz(d,e){this.a=d
this.b=e},
jjS:function jjS(d,e){this.a=d
this.b=e},
jjd:function jjd(d,e,f){this.a=d
this.b=e
this.c=f},
jhY:function jhY(d,e){this.a=d
this.b=e},
jhZ:function jhZ(d,e){this.a=d
this.b=e},
ji7:function ji7(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
jeJ:function jeJ(d,e){this.a=d
this.b=e},
jeK:function jeK(d,e){this.a=d
this.b=e},
ji_:function ji_(d,e){this.a=d
this.b=e},
ji8:function ji8(d,e){this.a=d
this.b=e},
ji0:function ji0(d,e){this.a=d
this.b=e},
ji2:function ji2(d,e){this.a=d
this.b=e},
ji3:function ji3(d,e){this.a=d
this.b=e},
ji4:function ji4(d,e){this.a=d
this.b=e},
ji5:function ji5(d,e){this.a=d
this.b=e},
ji6:function ji6(d){this.a=d},
jia:function jia(d){this.a=d},
ji9:function ji9(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
jff:function jff(d,e){this.a=d
this.b=e},
jeI:function jeI(d){this.a=d},
dQo:function dQo(d,e){this.c=d
this.a=e},
ce4:function ce4(d,e,f){this.c=d
this.d=e
this.a=f},
b5d:function b5d(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
eJ4:function eJ4(){this.d=$
this.c=this.a=null},
n5A:function n5A(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
n6i:function n6i(d,e,f){this.a=d
this.b=e
this.c=f},
n6D:function n6D(d){this.a=d},
n5s:function n5s(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
n42:function n42(d,e){this.a=d
this.b=e},
n43:function n43(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
n44:function n44(d,e){this.a=d
this.b=e},
chd:function chd(d,e){this.c=d
this.a=e},
kI2:function kI2(d){this.a=d},
kII:function kII(d){this.a=d},
kHU:function kHU(d){this.a=d},
kHx:function kHx(d){this.a=d},
kHa:function kHa(d){this.a=d},
kFE:function kFE(d){this.a=d},
kFD:function kFD(d,e){this.a=d
this.b=e},
kFB:function kFB(){},
kFA:function kFA(d,e){this.a=d
this.b=e},
kFC:function kFC(d){this.a=d},
kEV:function kEV(d){this.a=d},
kAF:function kAF(d,e){this.a=d
this.b=e},
kAg:function kAg(d,e){this.a=d
this.b=e},
kzB:function kzB(d){this.a=d},
kzC:function kzC(d,e){this.a=d
this.b=e},
kzs:function kzs(d,e){this.a=d
this.b=e},
kDq:function kDq(d,e,f){this.a=d
this.b=e
this.c=f},
kDC:function kDC(){},
kBU:function kBU(d,e){this.a=d
this.b=e},
kBX:function kBX(d){this.a=d},
kBV:function kBV(d){this.a=d},
kBW:function kBW(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l
_.y=m
_.z=n
_.Q=o
_.as=p},
kAM:function kAM(d,e){this.a=d
this.b=e},
kAN:function kAN(d){this.a=d},
kAO:function kAO(d,e){this.a=d
this.b=e},
kEr:function kEr(d){this.a=d},
kE6:function kE6(d){this.a=d},
lek:function lek(d){this.a=d},
lea:function lea(d){this.a=d},
leb:function leb(d){this.a=d},
mvv:function mvv(d){this.a=d},
mvm:function mvm(d){this.a=d},
muG:function muG(d){this.a=d},
muq:function muq(d){this.a=d},
mua:function mua(d){this.a=d},
mt2:function mt2(d){this.a=d},
mt1:function mt1(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
mt_:function mt_(){},
mu7:function mu7(d,e){this.a=d
this.b=e},
msM:function msM(d,e){this.a=d
this.b=e},
mt0:function mt0(d){this.a=d},
mnl:function mnl(d){this.a=d},
mp0:function mp0(){},
mmR:function mmR(d){this.a=d},
mnw:function mnw(d){this.a=d},
mr3:function mr3(d){this.a=d},
mpO:function mpO(d){this.a=d},
mr4:function mr4(d){this.a=d},
mr5:function mr5(d){this.a=d},
mpN:function mpN(){},
mr6:function mr6(d,e){this.a=d
this.b=e},
mpM:function mpM(d){this.a=d},
mr7:function mr7(d,e){this.a=d
this.b=e},
mpL:function mpL(d){this.a=d},
mr8:function mr8(d,e){this.a=d
this.b=e},
mpK:function mpK(d){this.a=d},
msh:function msh(){},
mr9:function mr9(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
mpJ:function mpJ(d){this.a=d},
mra:function mra(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
mpI:function mpI(d,e){this.a=d
this.b=e},
mdS:function mdS(){},
mdT:function mdT(d,e){this.a=d
this.b=e},
mdU:function mdU(d,e,f){this.a=d
this.b=e
this.c=f},
md5:function md5(d,e,f){this.a=d
this.b=e
this.c=f},
mdV:function mdV(d,e){this.a=d
this.b=e},
meO:function meO(d){this.a=d},
meP:function meP(){},
meQ:function meQ(d,e,f){this.a=d
this.b=e
this.c=f},
mex:function mex(d,e,f){this.a=d
this.b=e
this.c=f},
meR:function meR(d,e){this.a=d
this.b=e},
meS:function meS(d,e){this.a=d
this.b=e},
mpb:function mpb(d){this.a=d},
moK:function moK(d,e){this.a=d
this.b=e},
moy:function moy(d,e){this.a=d
this.b=e},
moo:function moo(d){this.a=d},
mo_:function mo_(d,e){this.a=d
this.b=e},
mop:function mop(d,e,f){this.a=d
this.b=e
this.c=f},
msB:function msB(d){this.a=d},
msC:function msC(){},
mlI:function mlI(d,e){this.a=d
this.b=e},
mlz:function mlz(d){this.a=d},
mlA:function mlA(d){this.a=d},
ml_:function ml_(d){this.a=d},
mir:function mir(d){this.a=d},
mh2:function mh2(d){this.a=d},
mis:function mis(d){this.a=d},
mh1:function mh1(d){this.a=d},
mit:function mit(d){this.a=d},
mh0:function mh0(d){this.a=d},
miv:function miv(d){this.a=d},
mh_:function mh_(d){this.a=d},
miw:function miw(d){this.a=d},
mgZ:function mgZ(d){this.a=d},
mix:function mix(d){this.a=d},
mgY:function mgY(d){this.a=d},
miy:function miy(d){this.a=d},
mgX:function mgX(d){this.a=d},
mn_:function mn_(d){this.a=d},
mkB:function mkB(d,e){this.a=d
this.b=e},
mkg:function mkg(d,e){this.a=d
this.b=e},
mjI:function mjI(d,e){this.a=d
this.b=e},
mjk:function mjk(d,e){this.a=d
this.b=e},
mkA:function mkA(d,e){this.a=d
this.b=e},
mkh:function mkh(d,e){this.a=d
this.b=e},
mki:function mki(d,e,f){this.a=d
this.b=e
this.c=f},
mjJ:function mjJ(d){this.a=d},
nj6:function nj6(d){this.a=d},
ctV:function ctV(d,e,f){this.c=d
this.d=e
this.a=f},
bqI:function bqI(d,e,f){this.c=d
this.e=e
this.a=f},
nrX:function nrX(d,e){this.a=d
this.b=e},
nrY:function nrY(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
nrp:function nrp(d,e){this.a=d
this.b=e},
nrq:function nrq(d){this.a=d},
mHb:function mHb(d){this.a=d},
mH1:function mH1(d){this.a=d},
mH2:function mH2(d,e,f){this.a=d
this.b=e
this.c=f},
mAP:function mAP(d){this.a=d},
mAQ:function mAQ(d,e){this.a=d
this.b=e},
mAR:function mAR(d){this.a=d},
mAG:function mAG(d,e){this.a=d
this.b=e},
mAz:function mAz(d,e){this.a=d
this.b=e},
mAy:function mAy(d){this.a=d},
mHv:function mHv(d){this.a=d},
mCq:function mCq(d){this.a=d},
mCa:function mCa(d,e){this.a=d
this.b=e},
mC9:function mC9(d,e){this.a=d
this.b=e},
mBH:function mBH(d,e){this.a=d
this.b=e},
mCE:function mCE(d){this.a=d},
mGK:function mGK(d){this.a=d},
mGB:function mGB(d){this.a=d},
mGC:function mGC(d){this.a=d},
mA6:function mA6(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
mzY:function mzY(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
mzK:function mzK(d,e){this.a=d
this.b=e},
mzX:function mzX(d,e,f){this.a=d
this.b=e
this.c=f},
mzL:function mzL(d,e){this.a=d
this.b=e},
mEF:function mEF(d){this.a=d},
mCT:function mCT(d,e){this.a=d
this.b=e},
mEG:function mEG(d){this.a=d},
mEH:function mEH(d){this.a=d},
mCS:function mCS(d,e){this.a=d
this.b=e},
mEI:function mEI(){},
mEJ:function mEJ(d){this.a=d},
mDT:function mDT(d,e){this.a=d
this.b=e},
mEK:function mEK(d){this.a=d},
mEL:function mEL(d){this.a=d},
mDS:function mDS(d,e){this.a=d
this.b=e},
mG2:function mG2(){},
mEM:function mEM(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
b3a:function b3a(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
cmX:function cmX(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
krO:function krO(d){this.a=d},
krF:function krF(d,e){this.a=d
this.b=e},
b1C:function b1C(d,e){this.c=d
this.a=e},
cd7:function cd7(){this.d=$
this.c=this.a=null},
jmT:function jmT(d){this.a=d},
jmM:function jmM(d){this.a=d},
jmh:function jmh(d,e){this.a=d
this.b=e},
jmN:function jmN(d){this.a=d},
jmg:function jmg(d,e){this.a=d
this.b=e},
jmO:function jmO(d){this.a=d},
jmf:function jmf(d,e){this.a=d
this.b=e},
mZ8:function mZ8(d){this.a=d},
mYw:function mYw(d,e){this.a=d
this.b=e},
mTV:function mTV(d){this.a=d},
mTU:function mTU(d){this.a=d},
mTW:function mTW(){},
mTX:function mTX(d){this.a=d},
mTG:function mTG(d){this.a=d},
mTH:function mTH(d,e){this.a=d
this.b=e},
mTI:function mTI(d,e){this.a=d
this.b=e},
mTZ:function mTZ(d){this.a=d},
mR5:function mR5(d){this.a=d},
mS0:function mS0(d,e,f){this.a=d
this.b=e
this.c=f},
mSC:function mSC(d,e){this.a=d
this.b=e},
mQS:function mQS(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mR6:function mR6(d,e,f){this.a=d
this.b=e
this.c=f},
mR7:function mR7(d){this.a=d},
mR8:function mR8(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
mUR:function mUR(d){this.a=d},
mUS:function mUS(d){this.a=d},
mUQ:function mUQ(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
mPI:function mPI(d,e){this.a=d
this.b=e},
mPH:function mPH(){},
coL:function coL(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
eJL:function eJL(d,e,f){this.c=d
this.d=e
this.a=f},
n8x:function n8x(){},
n8y:function n8y(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
n8r:function n8r(d,e,f){this.a=d
this.b=e
this.c=f},
dHQ:function dHQ(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
j2w:function j2w(d,e){this.a=d
this.b=e},
bBG:function bBG(d,e,f,g,h,i,j){var _=this
_.d=$
_.e=d
_.f=e
_.r=f
_.x=_.w=$
_.y=!1
_.z=g
_.Q=h
_.as=i
_.at=j
_.c=_.a=null},
neR:function neR(){},
nez:function nez(d){this.a=d},
nej:function nej(d){this.a=d},
nek:function nek(d){this.a=d},
ndx:function ndx(d){this.a=d},
nfx:function nfx(d,e){this.a=d
this.b=e},
nfJ:function nfJ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
nbB:function nbB(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
nd9:function nd9(d){this.a=d},
nbQ:function nbQ(d){this.a=d},
nbS:function nbS(d){this.a=d},
nbR:function nbR(d){this.a=d},
nmW:function nmW(){},
nmE:function nmE(){},
a_i:function a_i(d,e){this.c=d
this.a=e},
AP:function AP(d,e,f){this.c=d
this.d=e
this.a=f},
JT:function JT(d,e,f){this.c=d
this.d=e
this.a=f},
bw4:function bw4(d,e){this.c=d
this.a=e},
kyX:function kyX(d){this.a=d},
c2v:function c2v(d,e){this.c=d
this.a=e},
exH:function exH(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
lOO:function lOO(d){this.a=d},
lON:function lON(d,e){this.a=d
this.b=e},
lOM:function lOM(d){this.a=d},
lOL:function lOL(d){this.a=d},
cBf:function cBf(d,e){this.c=d
this.a=e},
ox8(d,e,f,g,h,i){return new E.acf(g,i,d,h,!0,e,f,null)}},F,E,K,A_,AG,A0,Aa,AH,AI,AJ,AK,A1,R,G,M,N,Q,T,Ab,AL,AM,Ac,Ad,O,Ae,Af,AN,AO,Ag,Ah,X,AP,AQ,Ai,AR,AS,AT,Aj,A4,Ak,AU,A5,AV,AW,Al,AX,Am,AY,An,AZ,B_,Ao,V,Ap,B0,B1,Aq,Ar,As,At,B2,Au,P,S,B3,U,I,B4,L,A6,B5,Av,B6,B7,A2,B8
J=c[1]
B=c[0]
C=c[2]
A7=c[1013]
Y=c[1012]
A8=c[229]
Aw=c[183]
Ax=c[1016]
Ay=c[188]
H=c[384]
Az=c[1028]
A9=c[185]
AA=c[740]
A3=c[696]
AB=c[418]
AC=c[393]
Z=c[383]
AD=c[126]
W=c[695]
D=c[256]
AE=c[1137]
AF=c[869]
A=a.updateHolder(c[53],A)
F=c[1150]
E=c[83]
K=c[892]
A_=c[367]
AG=c[199]
A0=c[247]
Aa=c[942]
AH=c[263]
AI=c[375]
AJ=c[203]
AK=c[947]
A1=c[283]
R=c[202]
G=c[939]
M=c[252]
N=c[950]
Q=c[422]
T=c[407]
Ab=c[464]
AL=c[238]
AM=c[900]
Ac=c[468]
Ad=c[595]
O=c[408]
Ae=c[508]
Af=c[563]
AN=c[354]
AO=c[1022]
Ag=c[230]
Ah=c[193]
X=c[220]
AP=c[986]
AQ=c[984]
Ai=c[985]
AR=c[636]
AS=c[958]
AT=c[351]
Aj=c[347]
A4=c[394]
Ak=c[228]
AU=c[608]
A5=c[956]
AV=c[1014]
AW=c[980]
Al=c[323]
AX=c[276]
Am=c[548]
AY=c[237]
An=c[342]
AZ=c[661]
B_=c[239]
Ao=c[236]
V=c[235]
Ap=c[953]
B0=c[607]
B1=c[1131]
Aq=c[301]
Ar=c[254]
As=c[246]
At=c[373]
B2=c[941]
Au=c[579]
P=c[358]
S=c[387]
B3=c[350]
U=c[401]
I=c[381]
B4=c[174]
L=c[398]
A6=c[543]
B5=c[1001]
Av=c[286]
B6=c[994]
B7=c[996]
A2=c[746]
B8=c[1053]
A.ccz.prototype={
p(){return new A.ccR()}}
A.ccR.prototype={
gey(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.an(x.ch.c.b,w)
v=this.d=new I.cv(new B.dP(w,C.cR,C.bJ),$.a4())}return v},
gjf(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.an(x.ch.c.c,w)
v=this.e=new I.cv(new B.dP(w,C.cR,C.bJ),$.a4())}return v},
l(){var x=this.gey(),w=$.a4()
x.k1$=w
x.id$=0
x=this.gjf()
x.k1$=w
x.id$=0
this.P()},
cF7(){var x=this,w=null,v=x.a
if(v.c.a.c.oP(v.d).length===0)return E.acg(C.ar,F.eHZ,w,B.d(new D.e(x.a.c.a.c.b.b).i("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w)
v=x.a
return new A0.t6(v.c.a.c,v.d,new A.jcz(),new A.jcA(x),new B.a6j(20,4,12),w)},
cFc(){return new AY.th(new A.jeC(this),new A.jeD(this),null)},
ce(){var x=0,w=B.ai(y.H),v=this
var $async$ce=B.aj(function(d,e){if(d===1)return B.af(e,w)
for(;;)switch(x){case 0:x=2
return B.aa(v.a.c.bP(),$async$ce)
case 2:if(e&&v.c!=null)v.a.c.a.c.ee(null)
return B.ag(null,w)}})
return B.ah($async$ce,w)},
ds(d){return this.d8n(d)},
l0(){return this.ds(null)},
d8n(d){var x=0,w=B.ai(y.H),v,u=this,t
var $async$ds=B.aj(function(e,f){if(e===1)return B.af(f,w)
for(;;)switch(x){case 0:x=3
return B.aa(u.a.c.bP(),$async$ds)
case 3:if(!f||u.c==null){x=1
break}t=u.a
if(d==null)t.c.a.c.e0(G.fq)
else t.c.a.c.pZ(d)
case 1:return B.ag(v,w)}})
return B.ah($async$ds,w)},
cF8(d,e){var x,w,v=this,u=null,t=B.a([],y.p),s=d.r,r=v.a,q=d.c
if(s==null){s=D.an(q,r.c.a.c.b.b)
r=D.mu(q.a[0])===G.e7?F.b32:F.b33
x=v.c
x.toString
t.push(E.ox3(1.3333333333333333,B.P(new E.iY(r,20,E.dT(x).a.f,u,u),u,u),s))}else{r=D.an(q,r.c.a.c.b.b)
t.push(E.ox3(1.3333333333333333,AT.vU(C.H,u,!1,Ac.iT,u,!1,u,s,u,u),r))}s=d.w
r=s<1
if(r)t.push(F.eIo)
x=v.a.c.a.c.b.b
q=B.d(D.an(q,x),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
if(r)s=new D.e(x).qo(s)
else{s=new D.e(x).jN(d.d)
x=v.a.c.a.c
w=x.b.b===G.a5?"\u060c ":" \xb7 "
x=s+w+x.aP(d.e)
s=x}s=B.d(s,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=r?E.Jg(!0,K.a2a,new A.jdj(v,d),u,new D.e(v.a.c.a.c.b.b).i("Cancel upload","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0641\u0639","\u30a2\u30c3\u30d7\u30ed\u30fc\u30c9\u3092\u4e2d\u6b62","Hochladen abbrechen"),!0):u
r=r?u:new A.jdk(v,e,d)
return E.Az(new B.a_(!0,new B.u(48,u,new B.ab(C.H,u,C.Y,C.l,t,u),u),u),r,!1,s,q,x)},
cF6(d,e){var x,w,v,u,t,s=this,r=null,q=s.a.c.a.c.pr(d.a),p=B.a([],y.J)
for(x=q.length,w=0;w<q.length;q.length===x||(0,B.A)(q),++w){v=q[w]
if(!(v.w<1))p.push(v)}x=y.p
u=B.a([new M.qP(new A.jbW(s,d),new A.jbX(s,e,d),r)],x)
if(q.length!==0){x=B.a([],x)
for(t=q.length,w=0;w<q.length;q.length===t||(0,B.A)(q),++w)x.push(s.cF8(q[w],p))
u.push(E.biY(x,r,r))}return B.h(u,C.k,r,C.b,C.j,8,C.c)},
cFb(d,e){var x=this.c
x.toString
return E.eTk(new A.jdX(this,d,e),x,y.H)},
cFa(d){var x,w,v=this,u=null,t=v.a.c.a.c.k0(d.a)
if(t==null||v.c==null)return
x=v.a.c.geq()
w=v.c
w.toString
x=$.aD.CW$.x.u(0,x.c)
if(x==null)x=w
w=v.a.c.a.c.b.b
E.eTl(x,B.d(new D.e(w).pH(D.an(d.c,w)),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(new D.e(v.a.c.a.c.b.b).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.jdz(v,t))},
h(d){return new B.aZ(new A.jjS(this,d),null,this.a.c.a.c,null)}}
A.dQo.prototype={
h(d){var x=null,w=E.dT(d).a
return new B3.oo(x,new B.ae(new B.at(w.b,x,new B.cj(new B.aB(w.w,1,C.P,-1),C.q,C.q,C.q),x,x,x,x,C.W),C.S,new B.n(new B.L(0,8,0,8+Math.ceil(B.V(d,C.b_,y.w).w.r.d)),this.c,x),x),x)}}
A.ce4.prototype={
h(d){return E.XR(this.d,!0,null,null,null,this.c)}}
A.b5d.prototype={
p(){return new A.eJ4()},
kd(d){return this.f.$1(d)}}
A.eJ4.prototype={
ge_(){var x=this.d
return x===$?this.d=An.mY(this.a.e):x},
l(){var x=this.ge_(),w=x.c
w.k1$=$.a4()
w.id$=0
x.cv()
this.P()},
bi6(d){var x,w,v,u,t,s,r=null,q=this.c
q.toString
x=E.dT(q)
q=this.a.c.b.b
w=d.c
v=D.an(w,q)
w=D.mu(w.a[0])===G.e7?F.b32:F.b33
u=x.a.f
t=M.vL(d)
s=q===G.a5?"\u060c ":" \xb7 "
return B.J(r,r,r,new B_.rM(d,B.P(B.h(B.a([new E.iY(w,40,u,r,r),B.d(t+s+new D.e(q).i("No preview","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0639\u0627\u064a\u0646\u0629","\u30d7\u30ec\u30d3\u30e5\u30fc\u306a\u3057","Keine Vorschau"),r,r,r,r,r,r,r,r,r,x.b.r.v(u),r,r,r,r,r)],y.p),C.i,r,C.b,C.f,8,C.c),r,r),Ac.i8,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,d.r!=null,r,r,r,r,r,v,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.n,r)},
h(d){var x,w,v,u=this,t=u.a,s=t.c,r=s.b.b,q=t.d
t=y.w
x=B.V(d,C.a2,t).w.a.a<600
w=x?Ao.nE(d,360,96,720):Math.max(Ao.nE(d,360,96,720),Math.min(480,B.V(d,C.a2,t).w.a.a-96))
v=E.dT(d)
t=u.ge_()
return new V.ud(t,u.a.d.length,new B.aZ(new A.n5A(u,q,new D.e(r),x,w,v,s,d),null,t,null),null)}}
A.chd.prototype={
h(d){return new B.a_(!0,new B.fd(!0,At.p4(this.c,B8.C_),null),null)}}
A.ctV.prototype={
h(d){var x=null
if(!this.c)return this.d
return new B.ae(new B.at(x,x,new B.j3(C.q,C.q,new B.aB(E.dT(d).a.w,1,C.P,-1),C.q),x,x,x,x,C.W),C.cJ,this.d,x)}}
A.bqI.prototype={
h(d){return new B.n(new B.L(0,this.c?0:6,0,0),new E.Sr(this.e,Au.b5,null),null)}}
A.b3a.prototype={
p(){return new A.cmX(this.$ti.m("cmX<1>"))}}
A.cmX.prototype={
h(d){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c,m=y.p,l=B.a([],m)
for(x=p.$ti,w=H.a1(p.a.d,0,x.c),v=J.S(w.a),w=w.b,u=new H.a2(v,w),x=x.m("XT<1>");u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.N(B.Z())
s=t.b
r=B.a([],m)
if(t.a>0)r.push(A2.eE)
q=p.d
if(q===$)q=p.d=p.a.f
r.push(new E.XT(s,q,new A.krO(p),o,new B.K(p.a.e.$1(s),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,x))
C.d.D(l,r)}return B.J(o,o,o,B.h(l,C.v,o,C.b,C.f,0,C.c),!0,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.n,o)}}
A.b1C.prototype={
p(){return new A.cd7()}}
A.cd7.prototype={
gcj(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.ay
w=$.cK()
v=M.uy(x.j(0,B.T(B.al(w),B.ap(w),B.aE(w)+(1-B.b0(w)),0,0,0,0))?w:u.a.c.ay)
u.d!==$&&B.aG()
u.d=v
t=v}return t},
l(){var x=this.gcj()
x.k1$=$.a4()
x.id$=0
this.P()},
h(d){return new B.aZ(new A.jmT(this),null,this.gcj(),null)}}
A.coL.prototype={
h(d){var x=null,w=E.dT(d),v=w.a,u=this.c,t=this.d,s=w.b,r=B.d(u,x,x,2,x,x,x,x,x,x,s.r.v(v.f),x,x,x,x,x)
return new E.Sr(B.J(x,x,x,E.Az(x,this.e,!1,B.d(t,x,x,2,x,x,x,x,x,x,s.b.v(v.e),x,x,x,x,x),r,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,u+", "+t,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),Au.b5,x)}}
A.eJL.prototype={
h(d){var x=null,w=E.dT(d),v=w.a,u=$.cK(),t=B.T(B.al(u),B.ap(u),B.aE(u)+(1-B.b0(u)),0,0,0,0),s=C.p.cq(C.d.aT(this.d,480,new A.n8x())+479,480)*480,r=w.b.r
return new E.Sr(B.h(B.a([B.d(this.c.av(s),x,x,x,x,x,x,x,x,x,r.v(v.f),x,x,x,x,x),A2.eE,I.O(new H.a5(new A.n8y(this,t,r,s,v),x),1)],y.p),C.k,x,C.b,C.j,0,C.c),AA.od,Aa.jH)}}
A.dHQ.prototype={
h(d){return new H.a5(new A.j2w(this,E.dT(d).a),null)}}
A.bBG.prototype={
geq(){var x=this.d
return x===$?this.d=AG.Bw(new A.neR()):x},
gie(){var x,w=this,v=w.w
if(v===$){x=AJ.AA(w.a.c,AK.pR)
w.w!==$&&B.aG()
w.w=x
v=x}return v},
gf4(){var x=this.x
return x===$?this.x=M.vf(this.a.c):x},
l(){var x=this,w=x.e,v=$.a4()
w.k1$=v
w.id$=0
x.gie().l()
w=x.gf4()
w.k1$=v
w.id$=0
x.P()},
bP(){var x=0,w=B.ai(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$bP=B.aj(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.ch
if((p==null?null:p.ghY())!==!0){v=!0
x=1
break}if(r.y){v=!1
x=1
break}r.y=!0
u=3
p=r.c
p.toString
x=6
return B.aa(E.eTk(new A.nez(r),p,y.y),$async$bP)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jL()
v=p
s=[1]
x=4
break
s.push(5)
x=4
break
case 3:s=[2]
case 4:u=2
r.y=!1
x=s.pop()
break
case 5:case 1:return B.ag(v,w)
case 2:return B.af(t.at(-1),w)}})
return B.ah($async$bP,w)},
bo(d){return this.bAr(d)},
bAr(d){var x=0,w=B.ai(y.H),v,u=this,t
var $async$bo=B.aj(function(e,f){if(e===1)return B.af(f,w)
for(;;)switch(x){case 0:x=3
return B.aa(u.bP(),$async$bo)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.ch!=null?4:5
break
case 4:t.ee(null)
x=6
return B.aa($.aD.gpF(),$async$bo)
case 6:case 5:if(u.c!=null)u.a.c.e0(d)
case 1:return B.ag(v,w)}})
return B.ah($async$bo,w)},
en(){var x=0,w=B.ai(y.H),v=this,u
var $async$en=B.aj(function(d,e){if(d===1)return B.af(e,w)
for(;;)switch(x){case 0:x=2
return B.aa(v.bo(G.bj),$async$en)
case 2:if(v.c!=null&&v.a.c.r===G.bj){u=v.a.c
u.e0(G.bj)
u.dx=0
u.O()}return B.ag(null,w)}})
return B.ah($async$en,w)},
d4(d){return this.d4a(d)},
d4a(d){var x=0,w=B.ai(y.H),v=this,u,t
var $async$d4=B.aj(function(e,f){if(e===1)return B.af(f,w)
for(;;)switch(x){case 0:u=v.a.c.ch
u=u==null?null:u.c.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.aa(v.bP(),$async$d4)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.ee(d)
return B.ag(null,w)}})
return B.ah($async$d4,w)},
hx(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.y)if(v.r===G.cE){v=v.ch
v=(v==null?w:v.ghY())===!0&&x.a.c.jL()}else v=u
else v=u
else v=u
if(v){AL.x7()
v=x.geq()
u=x.c
u.toString
v=$.aD.CW$.x.u(0,v.c)
if(v==null)v=u
E.eTl(v,B.d(new D.e(x.a.c.b.b).i("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
iG(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.y)return
x=q.c
x.toString
o=new D.e(o.b.b).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.B)
for(v=0;v<5;++v){u=G.bI[v]
t=new D.e(q.a.c.b.b)
s=u.a
w.push(new E.Je([t.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),t.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],new A.nfx(q,u),new E.iY(F.aQo[s],p,p,p,p),p,C.am,p))}w.push(new E.Je(new D.e(q.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.mCi(q),K.wZ,p,C.am,p))
w.push(new E.Je(new D.e(q.a.c.b.b).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.giN(),F.b3h,p,C.am,p))
t=q.a.c
if(t.ch!=null){t=new D.e(t.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=R.eK()
w.push(new E.Je(t,q.giv(),F.b3f,p,C.am,A1.j1(s,new B.cM(C.d1,!R.eK(),!1,!1,r,C.aS),!0)))}E.cI5(x,w,o)},
th(d,e,f,g){var x=null
return E.dbc(E.Jg(g,new E.iY(d,x,x,x,x),f,x,e,!1),e)},
J7(d,e,f){return this.th(d,e,f,!1)},
gfG(){var x,w,v,u=this,t="Commands",s=u.c
s.toString
s=B.V(s,C.a2,y.w).w
x=u.glm()
w=u.a
if(s.a.a<600)s=u.th(K.a29,new D.e(w.c.b.b).i(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),x,!0)
else{s=new D.e(w.c.b.b).i(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=R.eK()
x=u.th(F.eHJ,s+"  "+A1.j1(w,new B.cM(C.fz,!R.eK(),!1,!1,v,C.aS),!0),x,!0)
s=x}return s},
tO(d,e,f){var x=null,w=B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),v=this.c
v.toString
v=B.V(v,C.a2,y.w).w.a.a<600?16:24
return H.ek(!0,B.h(B.a([new E.a40(w,x,f,!0,v,x),I.O(e,1)],y.p),C.k,x,C.b,C.j,0,C.c),!0,!1,C.I,!0,!0)},
YG(d,e){return this.tO(d,e,C.ar)},
aoR(d,e,f){return new H.a5(new A.nfJ(this,f,e,d),null)},
yx(d){return this.aoR(d,!1,1136)},
xk(d,e){return this.aoR(d,!1,e)},
cOV(d,e,f){return new H.a5(new A.nbB(this,f,e,d),null)},
ir(d){var x,w,v,u,t=null,s=this.a.c
switch(s.at.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).i("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).i("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.acg(B.a([E.kj(B.d(P.W(v).gio(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,!1,t,s.ge3(),!1)],y.p),F.eI0,x,w,K.Pw)
s=w
break
case 0:s=new D.e(s.b.b).i("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=y.p
w=B.a([],x)
for(u=0;u<4;++u){v=B.a([],x)
if(u>0)v.push(T.au)
v.push(F.eIm)
C.d.D(w,v)}s=B.J(t,t,t,B.h(w,C.k,t,C.b,C.j,0,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.n,t)
break
default:s=t}return s},
h(d){return new B.aZ(new A.nd9(this),null,this.a.c,null)}}
A.a_i.prototype={
h(d){var x=null,w=E.dT(d)
return new B.n(F.cyq,B.J(x,x,x,B.d(this.c,x,x,2,x,x,x,x,x,x,w.b.r.Am(w.a.f,0.8),x,x,x,x,x),!1,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),x)}}
A.AP.prototype={
h(d){var x=null,w=B.a([],y.p),v=this.c
if(v!=null)w.push(new A.a_i(v,x))
w.push(E.biY(this.d,x,x))
return B.h(w,C.k,x,C.b,C.j,0,C.c)}}
A.JT.prototype={
h(d){var x=this.c
return new B.t(new B.B(x,1/0,x,1/0),B.P(this.d,1,1),null)}}
A.bw4.prototype={
h(d){var x,w=null,v=E.dT(d).a,u=C.p.a7(C.d.em(G.bq,new A.kyX(this)),3)
A:{if(0===u){x=v.x
break A}if(1===u){x=v.z
break A}x=v.Q
break A}return new B.ae(new B.at(x,w,w,B.b5(4),w,w,w,C.W),C.S,AF.a3O,w)}}
A.c2v.prototype={
p(){return new A.exH(new B.ar(null,y.t))}}
A.exH.prototype={
gfS(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pB()
w=M.vA(x,v.a.c,$.pEO())
w.dl()
v.d!==$&&B.aG()
v.d=w
u=w}return u},
l(){this.gfS().l()
this.P()},
h(d){return new B.aZ(new A.lOO(this),null,this.gfS().b,null)}}
A.cBf.prototype={
p(){var x=null,w=y.d,v=y.z
return new A.bBG(new I.cv(L.by,$.a4()),new B.ar(x,w),new B.ar(x,w),new B.ar(x,v),new B.ar(x,v),new B.ar(x,v),new B.ar(x,v))}}
var z=a.updateTypes(["~(fa)","z(bA)","Jf(c)","~()","~(eI?)","lK<~>(eC)","a5(c,b?)","a42<~>(b(c))","bd<~>()","eD(c,B)","~(Ss)","Jf(c,b?)","c9(c,b,hB)","aIh(c,+comment,opensDay,position(+at,id,person,status,task,text(aW,m,m,eg?,m,+(m,m,m,m)),z,jK))","b4(c,cv,~()?)","aIm(c,z)","iY(m{expanded!z})","U<cB>(U<q>)","b5d(c)","AP()","kT<m>(c,B)","kR<a8?>(c,b?)","bd<~>(ez)","aIt()","A9(c,B)","bqI(c,w)","eL(c,B)","aIx(c,cQ)","K(c,bA,cN<bA>)","w(cN<bA>)","b(c,cQ)","eD(c,b?)","~(e4)","~(e3)","hS(c,b?)","~(U<dJ>)","f7(c)","~(~(fa))","bd<~>([m?])","~(ev)","b1C(c)","~(eZ)","m(ei)","~(ei)","m(q,fy)","m(bA)","b(c,bA)","AP(c,im<aW>)","b4(c,B)","bd<~>(bA)","~(fW)","acj(b)","~(Y<dJ>)"])
A.jcz.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,E.dT(d).b.r.v(E.dT(d).a.f),C.a1,x,x,x,x)},
$S:71}
A.jcA.prototype={
$2(d,e){var x=e.a.a,w=x[2],v=w==="maya"?S.cg:S.fc,u=this.a.a.c.a.c,t=u.b.b
t=D.an(x[5],t)
w=u.aP(w)
u=x[0]
return E.daT(null,e.c,w,v,x[3],t,u)},
$S:z+13}
A.jeC.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mt(x.d,d)},
$S:1}
A.jeD.prototype={
$3(d,e,f){var x=null,w=this.a
return I.D(B.a([I.O(E.OB(C.am,!1,e,!0,x,x,x,new D.e(w.a.c.a.c.b.b).i("Write a comment","\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627","\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f","Kommentar schreiben"),x,x,x,4,1,!1,x,x,x,x,x),1),E.BA(!1,B.d(new D.e(w.a.c.a.c.b.b).i("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,f)],y.p),C.cA,x,C.b,C.j,8,x,x)},
$S:z+14}
A.jdj.prototype={
$0(){return this.a.a.c.a.c.k0(this.b.a)},
$S:0}
A.jdk.prototype={
$0(){var x=this.b
return this.a.cFb(x,C.d.dW(x,this.c))},
$S:0}
A.jbW.prototype={
$1(d){return this.a.a.c.a.c.mr(this.b.a,d)},
$S:102}
A.jbX.prototype={
$2(d,e){var x=this.a,w=x.a.c.a.c.b.b,v=new D.e(w).i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),u=new D.e(w).i("Add files","\u0625\u0636\u0627\u0641\u0629 \u0645\u0644\u0641\u0627\u062a","\u30d5\u30a1\u30a4\u30eb\u3092\u8ffd\u52a0","Dateien hinzuf\xfcgen")
w=!this.b?new D.e(w).i("Drop files here, or add them from your device.","\u0623\u0641\u0644\u062a \u0627\u0644\u0645\u0644\u0641\u0627\u062a \u0647\u0646\u0627 \u0623\u0648 \u0623\u0636\u0641\u0647\u0627 \u0645\u0646 \u062c\u0647\u0627\u0632\u0643.","\u3053\u3053\u306b\u30d5\u30a1\u30a4\u30eb\u3092\u30c9\u30ed\u30c3\u30d7\u3059\u308b\u304b\u3001\u30c7\u30d0\u30a4\u30b9\u304b\u3089\u8ffd\u52a0\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Dateien hier ablegen oder vom Ger\xe4t hinzuf\xfcgen."):new D.e(w).i("Proofs and photos from the site.","\u0646\u0645\u0627\u0630\u062c \u0648\u0635\u0648\u0631 \u0645\u0646 \u0627\u0644\u0645\u0648\u0642\u0639.","\u6821\u6b63\u5237\u308a\u3084\u73fe\u5730\u306e\u5199\u771f\u306a\u3069\u3002","Korrekturen und Fotos vom Ort.")
return E.p2M(u,e,C.am,v,w,new A.jbd(x,this.c),null)},
$S:z+15}
A.jbd.prototype={
$0(){return this.a.a.c.a.c.ny(this.b.a)},
$S:0}
A.jdX.prototype={
$1(d){var x=this.a
return new A.b5d(x.a.c.a.c,this.b,this.c,x.gcF9(),null)},
$S:z+18}
A.jdz.prototype={
$0(){var x=this.a.a.c.a.c,w=x.a
w.pP(this.b)
x.ax=w.gfA()
x.O()
return null},
$S:0}
A.jjS.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.ch
if(v==null||v.c.a!==w.d)return C.ae
return new B.aZ(new A.jjd(x,v,this.b),null,v,null)},
$S:11}
A.jjd.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=this,a3=null,a4="Priority",a5="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a6="Priorit\xe4t",a7=a2.b,a8=a7.c,a9=a7.d?a7.jH(new D.e(a2.a.a.c.a.c.b.b)):C.dP,b0=a2.a,b1=b0.a.c.c
b1.toString
b1=B.R(b1,C.z)
b1=b1==null?a3:b1.gR()
b1=(b1==null?C.x:b1).W(15)
x=a7.b
w=!x
v=w&&b0.a.c.a.c.x===G.h7
u=B.V(b2,C.a2,y.w).w.a.a>=600
t=E.hsh(a8.a,a3,K.Pv)
s=new D.e(b0.a.c.a.c.b.b).i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
s=E.OB(C.am,!1,b0.gey(),!0,a9.u(0,"title"),a3,a3,a3,a3,s,a3,1,a3,!1,new A.jhY(b0,a7),a3,a3,a3,a3)
r=new D.e(b0.a.c.a.c.b.b).i("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
r=E.OB(C.am,!1,b0.gjf(),!0,a3,a3,a3,a3,a3,r,a3,7,3,!1,new A.jhZ(b0,a7),a3,a3,a3,a3)
q=new D.e(b0.a.c.a.c.b.b).i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.T(2020,1,1,0,0,0,0)
o=B.T(2040,12,31,0,0,0,0)
o=E.p2I($.cK(),a9.u(0,"due"),p,q,o,a7.grP(),a8.f)
q=new D.e(b0.a.c.a.c.b.b).i("Estimate (minutes)","\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642","\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09","Sch\xe4tzung (Minuten)")
q=E.p2V(a9.u(0,"estimate"),q,480,5,new A.ji_(a7,a8),a3,5,a8.r)
p=b0.a.c.a.c.b.b
n=new D.e(p).i(a4,a5,"\u512a\u5148\u5ea6",a6)
p=new D.e(p).i(a4,a5,"\u512a\u5148\u5ea6",a6)
m=B.a([],y.q)
for(l=y.R,k=0;k<3;++k){j=G.j1[k]
i=new D.e(b0.a.c.a.c.b.b)
m.push(new E.w0(j,[i.i("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),i.i("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),i.i("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][j.a],l))}l=new D.e(b0.a.c.a.c.b.b).i("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
i=y.p
h=B.a([],i)
for(g=a8.x,k=0;k<3;++k){f=G.bW[k]
e=new D.e(b0.a.c.a.c.b.b)
h.push(new E.a41([e.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),e.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),e.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][f.a],g.k(0,f),new A.ji0(a7,f),a3))}h=Al.i1(L.D,h,L.aq,C.w,8,8)
g=a8.y
e=b0.a.c.a.c.b.b
d=a8.z
e=B.a([new B.cI(B.J(a3,a3,g,E.Az(a3,new A.ji2(a7,a8),!1,a3,B.d(new D.e(e).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new A.chd(E.biV(!1,a3,new A.ji3(a7,a8),a3,!1,g),a3)),!1,a3,a3,a3,a3,a3,!1,a3,!1,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.n,a3),a3),new B.cI(B.J(a3,a3,a3,E.Az(a3,new A.ji4(a7,a8),!1,a3,B.d(new D.e(e).i("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new A.chd(E.p32(a3,new A.ji5(a7,a8),d),a3)),!1,a3,a3,a3,a3,a3,!1,a3,!1,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,d,a3,a3,C.n,a3),a3)],i)
if(d){g=a8.Q
e.push(new B.n(F.czt,E.oxb(a3,new D.e(b0.a.c.a.c.b.b).i("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),new A.ji6(a7),new P.eI(C.p.cq(g,60),C.p.a7(g,60),0)),a3))}b1=B.a([new B.a6(C.B,a3,a3,t,a3),s,r,new H.a5(new A.ji7(b0,b1/15,a8,a9,a7),a3),o,q,new A.ce4(n,new E.Su(m,a8.w,new A.ji8(a7,a8),!0,p,a3,y.W),a3),new A.ce4(l,h,a3),new A.AP(a3,e,a3)],i)
if(w){w=a7.a
t=b0.cF6(w,!u)
a0=b0.a.c.a.c.a.f.$0()
a1=b0.a.c.a.c.pX(w.a,a0)
s=b0.a.c.a.c
r=new D.e(s.b.b).i("Created by","\u0623\u0646\u0634\u0623\u0647\u0627","\u4f5c\u6210\u8005","Erstellt von")
s=B.d(s.aP(w.as),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
q=b0.a.c.a.c.b.b
p=new D.e(q).i("Created","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0625\u0646\u0634\u0627\u0621","\u4f5c\u6210\u65e5\u6642","Erstellt")
q=B.d(new D.e(q).i1(w.at,a0),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
o=b0.a.c.a.c.b.b
n=new D.e(o).i("Last edited","\u0622\u062e\u0631 \u062a\u0639\u062f\u064a\u0644","\u6700\u7d42\u66f4\u65b0","Zuletzt bearbeitet")
w=B.d(new D.e(o).i1(w.ax,a0),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
o=b0.a.c.a.c.b.b
m=new D.e(o).i("Time tracked","\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Zeit")
C.d.D(b1,B.a([t,E.p2L(B.a([new E.St(r,s),new E.St(p,q),new E.St(n,w),new E.St(m,B.d(a1===0?new D.e(o).i("None yet","\u0644\u0627 \u0634\u064a\u0621 \u0628\u0639\u062f","\u307e\u3060\u3042\u308a\u307e\u305b\u3093","Noch keine"):new D.e(o).av(a1),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))],y.j))],i))}w=b0.a
w=B.d(x?new D.e(w.c.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe"):new D.e(w.c.a.c.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
t=E.Jg(!0,K.ai1,b0.gj0(),a3,P.W(b2).gdE(),!1)
s=b0.a.c
b1=I.O(s.aoR(new A.ji9(b0,a7,u,a2.c,a8,v,b1),u,640),1)
if(v)a7=b0.cFc()
else{x=s.c
x.toString
r=R.eK()
r=A1.j1(x,new B.cM(C.d1,!R.eK(),!1,!1,r,C.aS),!0)
a7=a7.ghY()?b0.a.c.giv():a3
r=E.dbc(E.BA(!1,B.d(new D.e(b0.a.c.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),F.b3f,!1,a3,a7),r)
a7=r}return I.kl(!1,B.h(B.a([new E.a40(w,t,C.ar,!0,20,a3),b1,new A.dQo(s.cOV(a7,u,640),a3)],i),C.k,a3,C.b,C.j,0,C.c),new A.jia(b0),y.X)},
$S:z+21}
A.jhY.prototype={
$1(d){return this.b.pT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.jhZ.prototype={
$1(d){return this.b.pL(d,this.a.a.c.a.c.b.b)},
$S:1}
A.ji7.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=this,m=null,l=e.b
if(l>=560&&n.b<1.2)l=(l-10)/2
x=n.a
w=new D.e(x.a.c.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
v=n.c
u=y.s
t=B.a([],u)
for(s=0;s<3;++s)t.push(G.bq[s].a)
r=n.d
q=n.e
p=y.N
t=E.ox0(x.a.c.a.c.gkZ(),r.u(0,"project"),m,w,new A.jeJ(q,v),t,!0,v.d,p)
w=x.a.c.a.c.b.b
o=new D.e(w).i("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
w=new D.e(w).i("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
u=B.a([],u)
for(s=0;s<5;++s)u.push(G.aY[s].a)
return I.b3(L.D,B.a([new B.u(l,m,t,m),new B.u(l,m,E.ox0(x.a.c.a.c.gje(),r.u(0,"assignee"),w,o,new A.jeK(q,v),u,!0,v.e,p),m)],y.p),L.aq,C.w,L.D,12,10,m)},
$S:z+26}
A.jeJ.prototype={
$1(d){var x=this.a
x.c=this.b.pz(d)
x.O()
return null},
$S:1}
A.jeK.prototype={
$1(d){var x=this.a
x.c=this.b.pw(d)
x.O()
return null},
$S:1}
A.ji_.prototype={
$1(d){var x
if(d!=null){x=this.a
x.c=this.b.px(C.h.a1(d))
x.O()}},
$S:98}
A.ji8.prototype={
$1(d){var x=this.a
x.c=this.b.py(d)
x.O()
return null},
$S:z+39}
A.ji0.prototype={
$1(d){return this.a.nO(this.b)},
$S:3}
A.ji2.prototype={
$0(){var x=this.a,w=this.b
x.c=w.nD(!w.y)
x.O()
return null},
$S:0}
A.ji3.prototype={
$1(d){var x=this.a
x.c=this.b.nD(d===!0)
x.O()
return null},
$S:26}
A.ji4.prototype={
$0(){var x=this.a,w=this.b
x.c=w.o_(!w.z)
x.O()
return null},
$S:0}
A.ji5.prototype={
$1(d){var x=this.a
x.c=this.b.o_(d)
x.O()
return null},
$S:3}
A.ji6.prototype={
$1(d){var x
if(d!=null){x=this.a
x.c=x.c.pA(d.a*60+d.b)
x.O()}},
$S:z+4}
A.jia.prototype={
$2(d,e){if(!d)this.a.ce()},
$S:47}
A.ji9.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=y.p,n=B.a([],o),m=q.b,l=!m.b
if(l&&q.c){x=q.d.q(y.D).w===C.C?5:-5
w=q.a
v=w.a.c.a.c
u=v.b.b
t=new D.e(u).i("Breadcrumb","\u0645\u0633\u0627\u0631 \u0627\u0644\u062a\u0646\u0642\u0644","\u30d1\u30f3\u304f\u305a\u30ea\u30b9\u30c8","Navigationspfad")
s=m.a
C.d.D(n,B.a([B.ep(new E.bY0(B.a([new E.XQ(new D.e(u).i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),w.gl_()),new E.XQ(v.bp(s.d),new A.jff(w,m)),new E.XQ(D.an(s.b,w.a.c.a.c.b.b),p)],y.r),t,p),new B.p(x,0),!0),T.au],o))}if(l){m=q.a
l=m.a.c.a.c
x=l.b.b
w=new D.e(x).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
v=new D.e(x).i("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details")
x=new D.e(x).i("Comments","\u0627\u0644\u062a\u0639\u0644\u064a\u0642\u0627\u062a","\u30b3\u30e1\u30f3\u30c8","Kommentare")
r=l.pY(q.e.a)
A:{if(0===r){l=p
break A}l=E.hsh(new D.e(m.a.c.a.c.b.b).cH(r),new D.e(m.a.c.a.c.b.b).qn(r),K.Pw)
break A}n.push(new E.a44(B.a([new E.OA(v,p),new E.OA(x,l)],y.g),m.a.c.a.c.x.a,new A.jeI(m),w,p))}n.push(Q.m)
if(q.f)n.push(q.a.cF7())
else for(m=H.a1(q.r,0,y.l),l=J.S(m.a),m=m.b,x=new H.a2(l,m);x.B();){w=x.c
w=w>=0?new B.v(m+w,l.gF()):B.N(B.Z())
v=B.a([],o)
if(w.a>0)v.push(Q.m)
v.push(w.b)
C.d.D(n,v)}return B.h(n,C.k,p,C.b,C.j,0,C.c)},
$S:206}
A.jff.prototype={
$0(){return this.a.ds(this.b.a.d)},
$S:0}
A.jeI.prototype={
$1(d){return this.a.a.c.a.c.rQ(B6.mi[d])},
$S:2}
A.n5A.prototype={
$2(a4,a5){var x,w,v=this,u=null,t="Remove file",s="\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0644\u0641",r="Datei entfernen",q="Schlie\xdfen",p=v.b,o=v.a,n=p[C.p.E(o.ge_().b,0,p.length-1)],m=new A.n6i(o,a4,n),l=new A.n6D(a4),k=v.c,j=E.kj(B.d(k.i(t,s,"\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664",r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!0,u,m,!1),i=E.BA(!1,B.d(k.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b",q),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!1,u,l),h=v.d,g=v.e,f=v.f,e=k.jN(n.d),d=k.a,a0=d===G.a5,a1=a0?"\u060c ":" \xb7 ",a2=v.r,a3=a2.aP(n.e)
a2=a2.a.f.$0()
a0=a0?"\u060c ":" \xb7 "
x=y.p
f=B.a([new H.a5(new A.n5s(o,h,p,k,g,f),u),B.d(e+a1+(a3+a0+k.i1(n.f,a2)),u,u,u,u,u,u,u,u,u,f.b.r.v(f.a.f),u,u,u,u,u)],x)
if(h)f.push(new B.n(B0.ee,I.D(B.a([I.O(j,1),I.O(i,1)],x),C.i,u,C.b,C.j,8,u,u),u))
w=B.h(f,C.k,u,C.b,C.f,10,C.c)
p=h?400:g+44
d=B.d(D.an(n.c,d),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
o=v.w
g=B.V(o,C.a2,y.w).w
o=B.R(o,C.z)
o=o==null?u:o.gR()
o=Math.max(160,g.a.b-80-(o==null?C.x:o).W(184))
g=I.a7(w,C.l,u,C.t,u,u,u,u,u,u,!1,C.y)
m=h?C.ar:B.a([E.kj(B.d(k.i(t,s,"\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664",r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!0,u,m,!1),E.BA(!1,B.d(k.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b",q),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!1,u,l)],x)
return new E.Jf(d,new B.t(new B.B(0,1/0,0,o),g,u),m,p,u)},
$S:z+11}
A.n6i.prototype={
$0(){B.aC(this.b,!1).aO(null)
this.a.a.kd(this.c)},
$S:0}
A.n6D.prototype={
$0(){B.aC(this.a,!1).aO(null)
return null},
$S:0}
A.n5s.prototype={
$2(d,e){var x,w,v=this,u=null,t="Attachments",s="\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a",r=v.a,q=v.c,p=v.d,o=v.e
if(v.b)r=An.nn(!1,u,C.l,r.ge_(),u,0,new A.n42(r,q),q.length,u,new A.n43(e,o,p,v.f),!1,AZ.hh,u,p.i(t,s,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),u,C.I,1)
else{x=r.ge_()
w=q.length
p=E.p2F(x,Math.min(e.b,o)*3/4,new A.n44(r,q),w,p.i(t,s,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"))
r=p}return r},
$S:8}
A.n42.prototype={
$2(d,e){return this.a.bi6(this.b[e])},
$S:56}
A.n43.prototype={
$3(d,e,f){var x=this,w=null,v=x.a.b,u=B.a([new B.u(w,Math.min(v,x.b)*3/4,e,w)],y.p),t=f.b,s=f.a
if(t*48<=v)u.push(E.ox5(f.f,s,t))
else{v=x.d
u.push(B.d(x.c.qc(s+1,t),w,w,w,w,w,w,w,w,w,v.b.r.v(v.a.f),C.a1,w,w,w,w))}return B.h(u,C.i,w,C.b,C.f,8,C.c)},
$S:z+12}
A.n44.prototype={
$2(d,e){return this.a.bi6(this.b[e])},
$S:56}
A.kI2.prototype={
$1(d){var x=this.a.r.gaH()
return x==null?null:x.hd()},
$S:51}
A.kII.prototype={
$1(d){return A_.nx(!1,new A.kHU(this.a),C.aa,null,C.aa,A_.nU(),y.H)},
$S:z+5}
A.kHU.prototype={
$3(d,e,f){var x=this.a
return new B.aZ(new A.kHx(x),null,x.a.c,null)},
$S:93}
A.kHx.prototype={
$2(d,e){return new H.a5(new A.kHa(this.a),null)},
$S:z+6}
A.kHa.prototype={
$2(d,e){var x,w=this.a,v=w.a.c
if(v.z===G.h0)return A.q1_(w)
x=e.b>=840
return Ag.mM(new A.kFA(x,w),new A.kFB(),new A.kFC(w),new A.kFD(w,x),400,new A.kFE(w),v.Q,x,y.N)},
$S:8}
A.kFE.prototype={
$1(d){var x
if(d==null){x=this.a.a.c
x.Q=null
x.O()}},
$S:38}
A.kFD.prototype={
$1(d){var x=this.b,w=this.a
return new A.ctV(x,x?new A0.ff(A.pcH(w,!0),null):A.pcH(w,!1),null)},
$S:7}
A.kFB.prototype={
$1(d){return E.htM(d,null,y.H)},
$S:z+7}
A.kFA.prototype={
$2(d,e){var x=this.b
return this.a?new A0.ff(A.pd4(x,e,!1),null):A.pd4(x,e,!0)},
$S:48}
A.kFC.prototype={
$1(d){var x,w,v=null,u=this.a,t=B.d(new D.e(u.a.c.b.b).i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),s=u.c
s.toString
s=B.V(s,C.a2,y.w).w.a.a<600?16:24
u=u.a.c
x=u.at
u=u.b.b
w=B.d(new D.e(u).i("Choose a project","\u0627\u062e\u062a\u0631 \u0645\u0634\u0631\u0648\u0639\u064b\u0627","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3092\u9078\u629e","Projekt ausw\xe4hlen"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return B.h(B.a([new E.a40(t,v,C.ar,!0,s,v),I.O(H.ek(!0,A.pkv(Aq.jO(E.acg(C.ar,F.eHW,B.d(new D.e(u).i("Its stage, budget and hours show here.","\u062a\u0638\u0647\u0631 \u0647\u0646\u0627 \u0645\u0631\u062d\u0644\u062a\u0647 \u0648\u0645\u064a\u0632\u0627\u0646\u064a\u062a\u0647 \u0648\u0633\u0627\u0639\u0627\u062a\u0647.","\u9032\u884c\u6bb5\u968e\u30fb\u4e88\u7b97\u30fb\u4f5c\u696d\u6642\u9593\u304c\u3053\u3053\u306b\u8868\u793a\u3055\u308c\u307e\u3059\u3002","Hier stehen Phase, Budget und Stunden."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w,v),!1,!1,!1,!1,x===N.cY)),!0,!1,C.I,!0,!1),1)],y.p),C.k,v,C.b,C.j,0,C.c)},
$S:149}
A.kEV.prototype={
$1(d){var x=this.a.a.c
x.z=B7.mM[d]
x.O()
return null},
$S:2}
A.kAF.prototype={
$1(d){var x=this.a
return B.h(B.a([A.pdu(x),x.ir(new A.kAg(this.b,x))],y.p),C.k,null,C.b,C.j,16,C.c)},
$S:206}
A.kAg.prototype={
$0(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=null
if(this.a){x=this.b
w=x.gie()
x=new E.aIy(w.b,w.guh(),new A.kzB(x),w.gtY(),new D.e(x.a.c.b.b).i("Projects by client","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639 \u062d\u0633\u0628 \u0627\u0644\u0639\u0645\u064a\u0644","\u30af\u30e9\u30a4\u30a2\u30f3\u30c8\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte nach Kunden"),f,y.A)}else{x=y.p
w=B.a([],x)
for(v=this.b,u=M.t4(v.a.c),t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.A)(u),++r){q=u[r].a
p=B.a([],x)
for(o=M.q0(v.a.c,q),n=o.length,m=0;m<o.length;o.length===n||(0,B.A)(o),++m){l=o[m]
k=l.a
j=v.a.c.bp(k)
i=v.a.c
h=i.b.b
g=new D.e(h)
k=B.a([[g.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),g.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit"),g.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),g.i("Delivered","\u062a\u0645 \u0627\u0644\u062a\u0633\u0644\u064a\u0645","\u7d0d\u54c1\u6e08\u307f","Ausgeliefert")][l.c.a],new D.e(h).jq(M.kV(i,k),l.f)],s)
if(h===G.a5)i="\u060c "
else i=" \xb7\xa0"
p.push(new E.Oz(new B.K(j,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f),new B.K(C.d.an(k,i),f,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f),f,A.pce(v,l,3),new A.kzC(v,l),!1,f))}w.push(new A.AP(M.kU(v.a.c,q),p,f))}x=B.h(w,C.k,f,C.b,C.j,24,C.c)}return x},
$S:28}
A.kzB.prototype={
$2$expanded(d,e){var x=null
return new E.iY(J.fI(this.a.gie().b.a.$1(d))?F.eHx:F.a28,x,x,x,x)},
$S:z+16}
A.kzC.prototype={
$0(){var x=this.a.a.c
x.Q=this.b.a
x.O()
return null},
$S:0}
A.kzs.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=this.b,m=o.c
m.toString
x=E.dT(m)
w=x.b
v=o.a.c.fq(n)
m=w.d
u=B.d(o.a.c.aP(n),p,p,p,p,p,p,p,p,p,m,p,p,p,p,p)
t=o.a.c.b.b
s=N.en.u(0,n)
s.toString
r=w.f
q=x.a.f
t=B.d(D.an(s,t),p,p,p,p,p,p,p,p,p,r.v(q),p,p,p,p,p)
s=o.a
if(v==null)s=new D.e(s.c.b.b).i("No timer running","\u0644\u0627 \u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u306f\u6b62\u307e\u3063\u3066\u3044\u307e\u3059","Kein Timer l\xe4uft")
else{s=s.c.b.b
s=new D.e(s).mw(D.an(v.b,s))}m=B.d(s,p,p,p,p,p,p,p,p,p,m,p,p,p,p,p)
o=o.a.c
return B.h(B.a([u,t,m,B.d(new D.e(o.b.b).ys(M.JB(o,n)),p,p,p,p,p,p,p,p,p,r.v(q),p,p,p,p,p)],y.p),C.v,p,C.b,C.f,4,C.c)},
$S:7}
A.kDq.prototype={
$2(a2,a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Hours used",e="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062a\u062e\u062f\u0645\u0629",d="Verbrauchte Stunden",a0=this.a,a1=this.b
if(a0.a.c.ax.a[5].u(0,a1)==null)return C.ae
x=M.qj(a0.a.c,a1)
w=M.kV(a0.a.c,a1)
v=E.dT(a2)
u=v.b
t=v.a
s=x.c.gjI()
r=V.wQ(a0.a.c,a1)
q=y.w
p=B.V(a2,C.a2,q).w
o=a0.gf4()
n=o.pi(a1)
m=a0.a.c.b.b
l=new D.e(m).i("Budget","\u0627\u0644\u0645\u064a\u0632\u0627\u0646\u064a\u0629","\u4e88\u7b97","Budget")
m=B.d(new D.e(m).i("h","\u0633\u0627\u0639\u0629","\u6642\u9593","h"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
k=E.OB(C.am,!1,n,!0,o.ch,g,g,g,L.dB,l,g,1,g,!1,o.gpu(),g,g,g,m)
m=B.d(new D.e(a0.a.c.b.b).i(f,e,"\u4f7f\u7528\u3057\u305f\u6642\u9593",d),g,g,g,g,g,g,g,g,g,u.f.tt(t.f,K.Oi),g,g,g,g,g)
o=x.f
l=new D.e(a0.a.c.b.b).jq(w,o)
n=a0.c
n.toString
j=y.p
n=I.b3(L.dT,B.a([m,B.d(l,g,g,g,g,g,g,g,g,g,E.dT(n).b.f,g,g,g,g,g)],j),L.aq,C.w,L.D,0,8,g)
l=Math.min(w,o)
m=a0.a.c.b.b
i=B.h(B.a([new B.a_(!0,n,g),E.p2T(o*0.9/60,o/60,0,new D.e(m).i(f,e,"\u4f7f\u7528\u3057\u305f\u6642\u9593",d),new D.e(m).jq(w,o),l/60)],j),C.k,g,C.b,C.j,8,C.c)
l=new D.e(a0.a.c.b.b).i("Dates","\u0627\u0644\u062a\u0648\u0627\u0631\u064a\u062e","\u671f\u9593","Zeitraum")
o=B.T(2026,1,1,0,0,0,0)
m=B.T(2027,12,31,0,0,0,0)
h=E.p2J($.cK(),o,l,m,new A.kBU(a0,a1),new E.Ss(x.d,x.e))
m=B.d(a0.a.c.bp(a1),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
o=a0.c
o.toString
q=B.V(o,C.a2,q).w.a.a<600?16:24
o=this.c
if(o){n=a0.c
n.toString
n=E.Jg(!0,K.ai1,new A.kBV(a0),g,P.W(n).gdE(),!1)}else n=g
l=B.a([],j)
if(o)l.push(a0.gfG())
return I.kl(!1,B.h(B.a([new E.a40(m,n,l,!1,q,g),I.O(H.ek(!0,a0.xk(new A.kBW(a0,x,u,t,s,a1,p.a.a>=600,k,h,i,r,w,new A.kDC()),720),!0,!1,C.I,!0,!1),1)],j),C.k,g,C.b,C.j,0,C.c),new A.kBX(a0),y.X)},
$S:11}
A.kDC.prototype={
$1(d){var x,w,v,u,t=B.a([],y.e)
for(x=H.a1(d,0,y.i),w=J.S(x.a),x=x.b,v=new H.a2(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.N(B.Z())
t.push(new P.cB(u.a,u.b))}return t},
$S:z+17}
A.kBU.prototype={
$1(d){return this.a.a.c.oU(this.b,d.a,d.b)},
$S:z+10}
A.kBX.prototype={
$2(d,e){var x
if(!d){x=this.a.a.c
x.Q=null
x.O()}},
$S:47}
A.kBV.prototype={
$0(){var x=this.a.a.c
x.Q=null
x.O()
return null},
$S:0}
A.kBW.prototype={
$1(a0){var x,w,v,u,t,s,r,q,p,o=this,n=null,m="Hours to date",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u062d\u062a\u0649 \u0627\u0644\u0622\u0646",k="Stunden bisher",j=o.a,i=o.b,h=o.c,g=y.p,f=I.D(B.a([I.O(B.d(M.kU(j.a.c,i.b),n,n,n,n,n,n,n,n,n,h.f.v(o.d.f),n,n,n,n,n),1),A.pce(j,i,4)],g),C.i,n,C.b,C.j,16,n,n),e=y.s,d=B.a([],e)
for(x=0;x<4;++x){w=G.lN[x]
v=new D.e(j.a.c.b.b)
d.push([v.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),v.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit"),v.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),v.i("Delivered","\u062a\u0645 \u0627\u0644\u062a\u0633\u0644\u064a\u0645","\u7d0d\u54c1\u6e08\u307f","Ausgeliefert")][w.a])}f=B.a([f,new E.bj6(d,i.c.a,n)],g)
d=o.e
if(d!=null)f.push(new B.a6(C.B,n,n,E.kj(B.d(new D.e(j.a.c.b.b).pK(d),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),F.eHO,!1,n,new A.kAM(j,o.f),!1),n))
f=B.a([B.h(f,C.k,n,C.b,C.j,16,C.c)],g)
d=o.w
v=o.x
u=o.y
if(o.r)f.push(B.h(B.a([I.D(B.a([I.O(d,1),I.O(v,1)],g),C.v,n,C.b,C.j,24,n,n),u],g),C.k,n,C.b,C.j,16,C.c))
else f.push(B.h(B.a([d,v,u],g),C.k,n,C.b,C.j,16,C.c))
d=j.a.c.b.b
v=o.z
u=v.c
t=o.as
f.push(B.h(B.a([new A.a_i(new D.e(d).i(m,l,"\u3053\u308c\u307e\u3067\u306e\u6642\u9593",k),n),E.p2B(u,new A.kAN(j),220,new D.e(d).i(m,l,"\u3053\u308c\u307e\u3067\u306e\u6642\u9593",k),new D.e(d).Ir(o.Q,i.f,u.length),B.a([new P.dj(new D.e(j.a.c.b.b).i("Budget","\u0627\u0644\u0645\u064a\u0632\u0627\u0646\u064a\u0629","\u4e88\u7b97","Budget"),t.$1(v.a)),new P.dj(new D.e(j.a.c.b.b).i("Hours","\u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u4f5c\u696d\u6642\u9593","Stunden"),t.$1(v.b))],y.c),S.eD)],g),C.k,n,C.b,C.j,16,C.c))
v=new D.e(j.a.c.b.b).i("Team","\u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0","Team")
t=B.a([],g)
for(i=H.a1(i.r,0,y.N),d=J.S(i.a),i=i.b,u=new H.a2(d,i),h=h.d;u.B();){s=u.c
s=s>=0?new B.v(i+s,d.gF()):B.N(B.Z())
r=s.b
q=A.bCf(j.a.c.aP(r))
p=j.a
if(s.a===0){s=p.c
p=s.b.b
s=B.a([s.aP(r),new D.e(j.a.c.b.b).i("Lead","\u0627\u0644\u0645\u0633\u0624\u0648\u0644","\u30ea\u30fc\u30c0\u30fc","Leitung")],e)
if(p===G.a5)p="\u060c "
else p=" \xb7\xa0"
p=C.d.an(s,p)
s=p}else s=p.c.aP(r)
t.push(A.q0r(j,r,new I.b4(C.w,C.b,C.f,C.i,n,C.c,n,8,B.a([new B.a_(!0,new E.Jd(q,32,n,n),n),new I.au(1,C.Q,new B.K(s,n,h,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n)],g),n)))}f.push(B.h(B.a([new A.a_i(v,n),I.b3(L.D,t,L.aq,C.w,L.D,8,24,n)],g),C.k,n,C.b,C.j,16,C.c))
i=j.a.c
e=i.b.b
d=o.f
f.push(B.h(B.a([new A.a_i(new D.e(e).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n),B.d(new D.e(e).pM(M.vB(i,d)),n,n,n,n,n,n,n,n,n,h,n,n,n,n,n),new B.a6(C.B,n,n,E.kj(B.d(new D.e(j.a.c.b.b).i("Show tasks","\u0639\u0631\u0636 \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u8868\u793a","Aufgaben anzeigen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),F.b3i,!1,n,new A.kAO(j,d),!1),n)],g),C.k,n,C.b,C.j,16,C.c))
return B.h(f,C.k,n,C.b,C.j,24,C.c)},
$S:206}
A.kAM.prototype={
$0(){return this.a.a.c.pq(this.b)},
$S:0}
A.kAN.prototype={
$1(d){return new D.e(this.a.a.c.b.b).te(C.h.a1(d*60))},
$S:5}
A.kAO.prototype={
$0(){return this.a.a.c.ph(this.b)},
$S:0}
A.kEr.prototype={
$1(d){var x=this.a
return B.h(B.a([A.pdu(x),x.ir(new A.kE6(x))],y.p),C.k,null,C.b,C.j,16,C.c)},
$S:206}
A.kE6.prototype={
$0(){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=B.a([],y.p)
for(x=this.a,w=y.s,v=0;v<5;++v){u=G.aY[v].a
t=A.bCf(x.a.c.aP(u))
s=x.a.c.aP(u)
r=x.a.c.b.b
q=N.en.u(0,u)
q.toString
q=D.an(q,r)
p=x.a.c
o=new D.e(p.b.b)
if(u==="maya"){n=$.cK()
n=p.fT(B.T(B.al(n),B.ap(n),B.aE(n)+(1-B.b0(n)),0,0,0,0))
p=n}else{p=N.hU.u(0,u)
if(p==null)p=0}p=B.a([q,o.i(o.av(p)+" this week",o.av(p)+" \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031"+o.av(p),o.av(p)+" diese Woche")],w)
if(r===G.a5)r="\u060c "
else r=" \xb7\xa0"
l.push(new E.Oz(new B.K(s,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),new B.K(C.d.an(B.a([C.d.an(p,r),A.q0c(x,u)],w),"\n"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),new B.a_(!0,new E.Jd(t,36,m,m),m),m,m,!1,m))}return new A.AP(m,l,m)},
$S:z+19}
A.lek.prototype={
$1(d){return new D.e(this.a.a.c.b.b).av(C.h.a1(d))},
$S:5}
A.lea.prototype={
$1(d){return new D.e(this.a.a.c.b.b).av(C.h.a1(d*60))},
$S:5}
A.leb.prototype={
$1(d){return new D.e(this.a.a.c.b.b).av(C.h.a1(d*60))},
$S:5}
A.mvv.prototype={
$1(d){var x=this.a.f.gaH()
return x==null?null:x.hd()},
$S:51}
A.mvm.prototype={
$1(d){return A_.nx(!1,new A.muG(this.a),C.aa,null,C.aa,A_.nU(),y.H)},
$S:z+5}
A.muG.prototype={
$3(d,e,f){var x=this.a
return new B.aZ(new A.muq(x),null,x.a.c,null)},
$S:93}
A.muq.prototype={
$2(d,e){return new H.a5(new A.mua(this.a),null)},
$S:z+6}
A.mua.prototype={
$2(d,e){var x=e.b>=840,w=x&&this.a.a.c.y===G.dL,v=x&&!w,u=this.a,t=u.a.c.ch
t=t==null?null:t.c.a
return Ag.mM(new A.mu7(u,v),new A.mt_(),new A.mt0(u),new A.mt1(u,v,x,w),464,new A.mt2(u),t,v,y.N)},
$S:z+20}
A.mt2.prototype={
$1(d){if(d==null)this.a.a.c.ee(null)},
$S:38}
A.mt1.prototype={
$1(d){var x=this,w=x.a,v=x.b
return w.geq().rh(new A.ctV(v,A.q6D(w,x.d,x.c),null),v)},
$S:7}
A.mt_.prototype={
$1(d){return E.htM(d,null,y.H)},
$S:z+7}
A.mu7.prototype={
$2(d,e){var x=this.a
return x.geq().u7(new H.a5(new A.msM(e,x),null),this.b)},
$S:48}
A.msM.prototype={
$2(d,e){var x
if(e.b<96)x=C.ae
else{x=this.a
x=new A.ccz(this.b,x,new H.ax(x,y.O))}return x},
$S:8}
A.mt0.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=new D.e(t.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
t=t.at===N.cY&&t.gjh().length!==0
x=u.a.c.b.b
w=B.d(new D.e(x).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return u.YG(s,A.pkv(Aq.jO(E.acg(C.ar,F.eHQ,B.d(new D.e(x).i("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w,v),!1,!1,!1,!1,t)))},
$S:7}
A.mnl.prototype={
$0(){return A.phI(this.a)},
$S:0}
A.mp0.prototype={
$1(d){return d.lp()},
$S:z+0}
A.mmR.prototype={
$0(){return A.mfc(this.a)},
$S:9}
A.mnw.prototype={
$1(d){return A.mpv(this.a,d)},
$S:z+22}
A.mr3.prototype={
$1(d){var x=this.a.a.c
new A.mpO(d).$1(x.c)
x.O()
return null},
$S:1}
A.mpO.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.mr4.prototype={
$0(){return this.a.a.c.oR()},
$S:0}
A.mr5.prototype={
$1(d){var x=this.a.a.c
new A.mpN().$1(x.c)
x.O()
return null},
$S:3}
A.mpN.prototype={
$1(d){return d.a=G.fS},
$S:z+0}
A.mr6.prototype={
$1(d){var x=this.a.a.c
new A.mpM(this.b).$1(x.c)
x.O()
return null},
$S:3}
A.mpM.prototype={
$1(d){var x=B.aV(d.d,y.N)
x.aw(0,this.a)
return d.d=x},
$S:z+0}
A.mr7.prototype={
$1(d){var x=this.a.a.c
new A.mpL(this.b).$1(x.c)
x.O()
return null},
$S:3}
A.mpL.prototype={
$1(d){var x=B.aV(d.e,y.N)
x.aw(0,this.a)
return d.e=x},
$S:z+0}
A.mr8.prototype={
$1(d){var x=this.a.a.c
new A.mpK(this.b).$1(x.c)
x.O()
return null},
$S:3}
A.mpK.prototype={
$1(d){var x=B.aV(d.f,y.n)
x.aw(0,this.a)
return d.f=x},
$S:z+0}
A.msh.prototype={
$1(d){var x,w,v,u,t,s=y.p,r=B.a([],s)
for(x=H.a1(d,0,y.l),w=J.S(x.a),x=x.b,v=new H.a2(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.N(B.Z())
t=B.a([],s)
if(u.a>0)t.push(W.jB)
t.push(u.b)
C.d.D(r,t)}return B.h(r,C.k,null,C.b,C.j,0,C.c)},
$S:70}
A.mr9.prototype={
$1(d){var x=this,w=B.aL(x.b,y.l)
w.push(x.c.ir(new A.mpJ(x.d)))
return x.a.$1(w)},
$S:103}
A.mpJ.prototype={
$0(){return this.a},
$S:z+23}
A.mra.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=this,m=null,l=e.b,k=n.a,j=k.c
j.toString
x=y.w
j=B.V(j,C.a2,x).w.a.a<600?16:24
w=n.b
v=w?l:640
u=Math.floor(Math.max(0,Math.min(l-2*j,v)))
j=k.c
j.toString
j=B.V(j,C.a2,x).w.a.a<600?16:24
v=k.c
v.toString
if(B.V(v,C.a2,x).w.a.a<600)v=8
else{v=k.c
v.toString
v=B.V(v,C.a2,x).w.a.a<600?16:24}t=k.c
t.toString
t=B.V(t,C.a2,x).w.a.a<600?16:24
s=k.c
s.toString
if(B.V(s,C.a2,x).w.a.a<600)s=16
else{s=k.c
s.toString
s=B.V(s,C.a2,x).w.a.a<600?16:24}r=k.c
r.toString
x=B.V(r,C.b_,x).w
r=k.a.c.e?0:72
q=B.aL(n.d,y.l)
p=n.e
o=p.length
if(o===0)q.push(n.f)
else q.push(new A.a_i(new D.e(k.a.c.b.b).mC(o),m))
o=y.p
q=B.a([new A8.m2(n.c.$1(q),m)],o)
if(w&&p.length!==0)q.push(new A8.m2(A.q6N(k),m))
else q.push(Aw.M8(new A.mpI(p,k),p.length,m))
return I.uw(0,m,C.l,m,C.t,m,L.hX,m,m,m,!1,m,C.y,!1,B.a([new I.CV(new B.ak(j,v,l-t-u,s+x.r.d+r),new B4.OY(q,m),m)],o))},
$S:z+24}
A.mpI.prototype={
$2(d,e){var x=this.a[e]
return new A.bqI(e===0,A.q51(this.b,x),new H.ax("task-well-row-"+x.a,y.O))},
$S:z+25}
A.mdS.prototype={
$1(d){},
$S:26}
A.mdT.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.m6(v.a):x.d4(v)},
$S:0}
A.mdU.prototype={
$0(){var x=this.a,w=this.b
return A.bzW(x,w,new A.md5(x,w,this.c))},
$S:0}
A.md5.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c.y)},
$S:0}
A.mdV.prototype={
$0(){return A.phw(this.a,this.b)},
$S:0}
A.meO.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.meP.prototype={
$1(d){return d.y},
$S:z+1}
A.meQ.prototype={
$0(){var x=this.a,w=this.b
return A.bzW(x,w,new A.mex(x,w,this.c))},
$S:0}
A.mex.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c)},
$S:0}
A.meR.prototype={
$0(){return A.eDp(this.a,this.b)},
$S:0}
A.meS.prototype={
$0(){return A.phw(this.a,this.b)},
$S:0}
A.mpb.prototype={
$2(d,e){var x=this.a
return E.dbc(E.Jg(!0,F.eHU,e.e,null,x,!1),x)},
$S:z+27}
A.moK.prototype={
$0(){var x=null,w=this.a,v=w.a.c.pC(this.b),u=w.geq(),t=w.c
t.toString
u=$.aD.CW$.x.u(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.eTl(u,B.d(new D.e(t).i("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.moy(w,v))},
$S:0}
A.moy.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pR(this.b)
x.ax=w.gfA()
x.O()
return null},
$S:0}
A.moo.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bq[w]
t.push(new E.Oz(new B.K(D.an(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.JT(24,new A.bw4(v.a,u),u),u,new A.mo_(d,v),!1,u))}return B.h(t,C.k,u,C.b,C.f,0,C.c)},
$S:149}
A.mo_.prototype={
$0(){B.aC(this.a,!1).aO(this.b.a)
return null},
$S:0}
A.mop.prototype={
$0(){return this.a.a.c.pt(this.b,this.c)},
$S:0}
A.msB.prototype={
$3(d,e,f){var x=null
return B.d(this.a.a.c.gfN().wi(e,f.a),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)},
$S:z+28}
A.msC.prototype={
$1(d){return d.a==="title"?3:2},
$S:z+29}
A.mlI.prototype={
$1(d){var x=null,w=this.a,v=w.giC(),u=this.b.a
if(v===0)w=new D.e(u.c.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{v=u.c.b.b
w=new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(v).cH(w.giC())+")"}return E.kj(B.d(w,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),F.eHX,!1,x,d,!1)},
$S:52}
A.mlz.prototype={
$2(d,e){return this.a.$1(e.e)},
$S:z+30}
A.mlA.prototype={
$2(d,e){var x=this.a
return new B.t(new B.B(0,1/0,0,C.h.E(B.V(d,C.a2,y.w).w.a.b-240,240,1/0)),new B.aZ(new A.ml_(x),null,x.a.c,null),null)},
$S:182}
A.ml_.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.a.c
u=A.ph4(v,u.c,u.gi_(),!0)
x=A.phe(v)
return I.a7(B.h(B.a([u,Q.m,new B.a6(C.B,w,w,E.aca(B.d(new D.e(v.a.c.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x,!1),w)],y.p),C.k,w,C.b,C.f,0,C.c),C.l,w,C.t,w,w,w,w,w,w,!1,C.y)},
$S:z+31}
A.mir.prototype={
$1(d){return this.a.$1(new A.mh2(d))},
$S:19}
A.mh2.prototype={
$1(d){return d.d=this.a},
$S:z+0}
A.mis.prototype={
$1(d){return this.a.$1(new A.mh1(d))},
$S:z+32}
A.mh1.prototype={
$1(d){return d.a=this.a},
$S:z+0}
A.mit.prototype={
$1(d){return this.a.$1(new A.mh0(d))},
$S:z+33}
A.mh0.prototype={
$1(d){return d.b=this.a},
$S:z+0}
A.miv.prototype={
$1(d){return this.a.$1(new A.mh_(d))},
$S:z+52}
A.mh_.prototype={
$1(d){return d.f=this.a},
$S:z+0}
A.miw.prototype={
$1(d){return this.a.$1(new A.mgZ(d))},
$S:19}
A.mgZ.prototype={
$1(d){return d.e=this.a},
$S:z+0}
A.mix.prototype={
$1(d){return this.a.$1(new A.mgY(d))},
$S:67}
A.mgY.prototype={
$1(d){return d.e=J.nF(this.a)},
$S:z+0}
A.miy.prototype={
$1(d){return this.a.$1(new A.mgX(d))},
$S:z+35}
A.mgX.prototype={
$1(d){return d.f=J.nF(this.a)},
$S:z+0}
A.mn_.prototype={
$0(){return A.mj9(this.a)},
$S:9}
A.mkB.prototype={
$1(d){return new AX.f7(new A.mkg(this.a,this.b),null)},
$S:z+36}
A.mkg.prototype={
$2(d,e){var x=this.b
return A.ph4(this.a,x,new A.mjI(e,x),!1)},
$S:176}
A.mjI.prototype={
$1(d){return this.a.$1(new A.mjk(d,this.b))},
$S:z+37}
A.mjk.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.mkA.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b
return B.a([E.aca(B.d(new D.e(v).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.mkh(w,d),!1),E.BA(!1,B.d(new D.e(v).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.mki(w,this.b,d))],y.p)},
$S:220}
A.mkh.prototype={
$0(){A.phI(this.a)
this.b.$0()},
$S:0}
A.mki.prototype={
$0(){var x=this.a.a.c
new A.mjJ(this.b).$1(x.c)
x.O()
this.c.$0()},
$S:0}
A.mjJ.prototype={
$1(d){return d.km(0,this.a)},
$S:z+0}
A.nj6.prototype={
$2(d,e){var x=null
return I.a7(new B.t(new B.B(0,1/0,e.d,1/0),B.P(this.a,x,x),x),C.l,x,C.t,x,x,x,x,x,x,!1,C.y)},
$S:z+9}
A.nrX.prototype={
$1(d){return this.a.aO(d)},
$0(){return this.$1(null)},
$S(){return this.b.m("~([0?])")}}
A.nrY.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.nrp(d,u.e))
if(r==null)r=C.ar
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cE(r)
if(v.gah(r)>1)C.d.D(w,v.km(r,v.gah(r)-1))
w.push(E.aca(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.nrq(d),!1))
if(v.gfg(r))w.push(v.gb1(r))
return new E.Jf(s,x,w,400,t)},
$S:z+2}
A.nrp.prototype={
$1(d){B.aC(this.a,!1).aO(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.m("~([0?])")}}
A.nrq.prototype={
$0(){B.aC(this.a,!1).aO(null)
return null},
$S:0}
A.mHb.prototype={
$1(d){var x,w,v,u,t=null,s=d>=760,r=this.a,q=new D.e(r.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p=B.a([],y.g)
for(x=0;x<2;++x){w=Ap.fa[x]
v=new D.e(r.a.c.b.b)
p.push(new E.OA([v.i("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.i("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],t))}u=new E.a44(p,r.a.c.w.a,new A.mH1(r),q,t)
q=y.p
p=B.a([],q)
if(s)p.push(I.D(B.a([I.O(u,1),Ad.kx,new B.u(320,t,A.pi7(r),t)],q),C.i,t,C.b,C.j,0,t,t))
else C.d.D(p,B.a([u,Q.m,A.pi7(r)],q))
p.push(Q.m)
p.push(r.ir(new A.mH2(r,d,s)))
return B.h(p,C.k,t,C.b,C.j,0,C.c)},
$S:206}
A.mH1.prototype={
$1(d){var x=this.a.a.c
x.w=Ap.fa[d]
x.O()
return null},
$S:2}
A.mH2.prototype={
$0(){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.a.c.w
A:{if(B2.KM===o){x=A.q2P(p)
w=A.q2X(p)
if(this.c){v=B.aL(A.pfs(p),y.l)
if(x!=null)v.push(x)
u=p.c
u.toString
u=B.R(u,C.z)
u=u==null?q:u.gR()
u=(u==null?C.x:u).W(15)
t=p.c
t.toString
t=B.R(t,C.z)
t=t==null?q:t.gR()
t=(t==null?C.x:t).W(15)
s=y.p
s=B.a([new X.hf(v,150*(u/15),16,q),O.b0,new X.hf(B.a([w,A.peQ(p,264)],s),300*(t/15),16,q)],s)
p=s}else{v=A.pfs(p)
u=p.c
u.toString
u=B.R(u,C.z)
u=u==null?q:u.gR()
t=y.p
u=B.a([new X.hf(v,150*((u==null?C.x:u).W(15)/15),16,q),O.b0,w,O.b0],t)
if(x!=null)C.d.D(u,B.a([x,O.b0],t))
u.push(A.peQ(p,220))
p=u}p=B.h(p,C.k,q,C.b,C.j,0,C.c)
break A}r=G.G6===o
if(r&&this.c){p=I.D(B.a([I.O(A.pi4(p),2),A6.eK,I.O(A.pi1(p,!0),3)],y.p),C.v,q,C.b,C.j,0,q,q)
break A}if(r){p=B.h(B.a([A.pi4(p),O.b0,A.pi1(p,!1)],y.p),C.k,q,C.b,C.j,0,C.c)
break A}p=q}return p},
$S:28}
A.mAP.prototype={
$0(){return this.a.a.c.ke(-1)},
$S:0}
A.mAQ.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.c
s.toString
s=E.dT(s)
x=t.c
x.toString
w=s.b.e.v(E.dT(x).a.e)
t=t.a.c
v=new D.e(t.b.b).qp(t.ay,!0)
t=this.b
return B.d(A9.us(d,t,w)<=e.b?t:C.A.kJ(v," \u2013 "," \u2013\n"),u,u,u,u,u,u,u,u,u,w,C.a1,u,u,u,u)},
$S:107}
A.mAR.prototype={
$0(){return this.a.a.c.ke(1)},
$S:0}
A.mAG.prototype={
$1(d){var x=this.a.a.c
return new D.e(x.b.b).av(x.hD(this.b)[B.b0(d)-1])},
$S:218}
A.mAz.prototype={
$1(d){var x=this.a.a.c
x.fx.a3(0,this.b,d)
x.O()
return null},
$S:127}
A.mAy.prototype={
$1(d){return d.a[0].j(0,this.a)},
$S:96}
A.mHv.prototype={
$1(d){return new D.e(this.a.a.c.b.b).av(C.h.a1(d*60))},
$S:5}
A.mCq.prototype={
$0(){return A.mBt(this.a)},
$S:9}
A.mCa.prototype={
$1(d){return new A.b1C(this.a.a.c,this.b)},
$S:z+40}
A.mC9.prototype={
$1(d){var x=null
return B.a([E.BA(!1,B.d(new D.e(this.b.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),K.wZ,!1,x,new A.mBH(this.a,d))],y.p)},
$S:201}
A.mBH.prototype={
$0(){var x=this.a.gaH()
x=x==null?null:x.a.c.pp(x.gcj())
if(x===!0)this.b.$1(!0)},
$S:0}
A.mCE.prototype={
$0(){return A.mGd(this.a)},
$S:9}
A.mGK.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.Jf(B.d(new D.e(w).i("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,B.a([E.aca(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.mGB(d),!1),E.BA(!1,B.d(new D.e(w).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.mGC(d))],y.p),400,x)},
$S:z+2}
A.mGB.prototype={
$0(){B.aC(this.a,!1).aO(!1)
return null},
$S:0}
A.mGC.prototype={
$0(){B.aC(this.a,!1).aO(!0)
return null},
$S:0}
A.mA6.prototype={
$0(){return this.bzt()},
bzt(){var x=0,w=B.ai(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.aj(function(d,e){if(d===1)return B.af(e,w)
for(;;)switch(x){case 0:p={}
o=v.a
p.a=o
u=v.b
t=u.c
t.toString
s=v.c
r=v.r
x=2
return B.aa(A.nr_(new A.mzX(p,u,r),new A.mzY(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ag(null,w)}})
return B.ah($async$$0,w)},
$S:9}
A.mzY.prototype={
$1(d){var x=this,w=x.f
return new A.b3a(x.b,x.c,x.d,x.e,new A.mzK(x.a,w),null,w.m("b3a<0>"))},
$S(){return this.f.m("b3a<0>(c)")}}
A.mzK.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.m("~(0)")}}
A.mzX.prototype={
$1(d){var x=null
return B.a([E.BA(!1,B.d(new D.e(this.b.a.c.b.b).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.mzL(this.a,d))],y.p)},
$S(){return this.c.m("U<b>(~([0?]))")}}
A.mzL.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.mEF.prototype={
$1(d){var x=this.a
new A.mCT(x,d).$0()
x.O()
return null},
$S:z+41}
A.mCT.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.mEG.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).i("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).tC(d)},
$S:5}
A.mEH.prototype={
$1(d){var x=this.a
new A.mCS(x,d).$0()
x.O()
return null},
$S:10}
A.mCS.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.mEI.prototype={
$1(d){return d.c},
$S:z+42}
A.mEJ.prototype={
$1(d){var x=this.a
new A.mDT(x,d).$0()
x.O()
return null},
$S:z+43}
A.mDT.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.mEK.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).av(C.h.a1(d*60))},
$S:z+44}
A.mEL.prototype={
$1(d){var x=this.a
new A.mDS(x,d).$0()
x.O()
return null},
$S:10}
A.mDS.prototype={
$0(){return this.a.e=C.h.a1(this.b*60)},
$S:0}
A.mG2.prototype={
$1(d){var x,w,v,u,t,s=y.p,r=B.a([],s)
for(x=H.a1(d,0,y.l),w=J.S(x.a),x=x.b,v=new H.a2(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.N(B.Z())
t=B.a([],s)
if(u.a>0)t.push(O.b0)
t.push(u.b)
C.d.D(r,t)}return B.h(r,C.k,null,C.b,C.j,0,C.c)},
$S:70}
A.mEM.prototype={
$1(d){var x=this,w=x.a,v=x.b,u=x.d,t=x.e,s=y.p
if(d>=760)w=I.D(B.a([I.O(w.$1(B.a([v,x.c],s)),1),Ad.kx,I.O(w.$1(B.a([u,t,x.f],s)),1)],s),C.v,null,C.b,C.j,0,null,null)
else{v=B.a([v,u,t],s)
u=x.r.c
u.toString
if(!(B.V(u,C.a2,y.w).w.a.a<600))v.push(x.f)
v.push(x.c)
w=w.$1(v)}return w},
$S:103}
A.krO.prototype={
$1(d){var x
if(d==null)return
x=this.a
x.n(new A.krF(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.m("~(1)")}}
A.krF.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.jmT.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gcj(),p=q.f?q.jH(r):C.dP,o=r.i("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.pO(q.a,q.b),m=B.T(2020,1,1,0,0,0,0),l=B.T(2040,12,31,0,0,0,0)
n=E.p2K($.cK(),p.u(0,"start"),m,u,o,l,q.gqs(),n)
l=r.i("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
o=q.c
m=C.p.cq(o,60)
o=C.p.a7(o,60)
o=E.oxb(p.u(0,"end"),l,new A.jmM(t),new P.eI(m,o,0))
m=r.i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
l=B.a([],y.v)
for(x=y.m,w=0;w<3;++w){v=G.bq[w]
l.push(new E.CK(v.a,D.an(v.b,s),x))}s=E.hu5(l,m,new A.jmN(t),q,y.N)
q=r.i("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
m=r.i("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,W.jB,o,W.jB,s,W.jB,E.OB(C.am,!1,u,!0,p.u(0,"note"),u,u,m,u,q,u,5,2,!1,new A.jmO(t),u,u,u,u)],y.p),C.k,u,C.b,C.f,0,C.c)},
$S:64}
A.jmM.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gcj()
new A.jmh(x,d).$0()
w.O()}},
$S:z+4}
A.jmh.prototype={
$0(){var x=this.b
return this.a.gcj().c=x.a*60+x.b},
$S:0}
A.jmN.prototype={
$1(d){var x=this.a,w=x.gcj()
new A.jmg(x,d).$0()
w.O()
return null},
$S:1}
A.jmg.prototype={
$0(){return this.a.gcj().d=this.b},
$S:0}
A.jmO.prototype={
$1(d){var x=this.a,w=x.gcj()
new A.jmf(x,d).$0()
w.O()
return null},
$S:1}
A.jmf.prototype={
$0(){return this.a.gcj().e=this.b},
$S:0}
A.mZ8.prototype={
$1(d){var x=this.a
return x.ir(new A.mYw(x,d))},
$S:103}
A.mYw.prototype={
$0(){return A.qar(this.a,this.b)},
$S:28}
A.mTV.prototype={
$1(d){return D.an(d.b,this.a.a.c.b.b)},
$S:z+45}
A.mTU.prototype={
$2(d,e){return A.q9O(this.a,e)},
$S:z+46}
A.mTW.prototype={
$1(d){return d.y},
$S:z+1}
A.mTX.prototype={
$0(){return this.a.bo(G.cE)},
$S:0}
A.mTG.prototype={
$0(){return this.a.bo(G.fb)},
$S:0}
A.mTH.prototype={
$0(){return this.a.d4(this.b)},
$S:0}
A.mTI.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=this.a,l=new D.e(m.a.c.b.b).i("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),k=B.a([],y.p)
if(J.fA(m.a.c.ax.a[0]))k.push(E.Az(n,n,!1,n,B.d(new D.e(m.a.c.b.b).i("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n))
else{x=B.a([],y.T)
for(w=J.S(m.a.c.ax.a[0]),v=this.b,u=e.b;w.B();){t=w.gF()
s=m.a.c
r=s.b.b
q=t.a
s=new D.e(r).li(t,s.aP(q[3]))
if(v)r=n
else{r=m.a.c.b.b
p=q[0]
u.toString
p=new D.e(r).n1(p,u)
r=p}p=m.a
if(v){p=p.c.b.b
o=D.an(q[4],p)
q=q[0]
u.toString
q=o+"\n"+new D.e(p).n1(q,u)}else{p=p.c.b.b
p=D.an(q[4],p)
q=p}x.push(new E.aci(s,q,r))}k.push(new B.n(C.cw,new E.bYH(x,B5.l7),n))}return new A.AP(l,k,n)},
$S:z+47}
A.mTZ.prototype={
$3$level(d,e,f){var x=f?A4.hG:A4.o5,w=this.a
w=B.bO([0,new Ak.yl(w),1,AE.Wb,2,new Ak.yl(w)],y.S,y.bA)
return Aj.mZ(null,B.a([new Aj.h8(null,null,B.a([d,C.ae,e],y.p))],y.Y),w,A4.e1,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:198}
A.mR5.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.mS0.prototype={
$0(){var x,w,v,u,t,s,r,q,p,o,n,m=this.a,l=m.c
l.toString
x=new D.e(m.a.c.b.b).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
w=B.a([],y.B)
for(v=this.b,u=v.length,t=y.s,s=this.c,r=0;r<v.length;v.length===u||(0,B.A)(v),++r){q=v[r]
p=m.a.c
o=p.b.b
n=D.an(q.b,o)
o=s?new D.e(o).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(o).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
w.push(new E.Je(n,new A.mSC(m,q),null,o,B.a([p.bp(q.d)],t),null))}return E.cI5(l,w,x)},
$S:0}
A.mSC.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oS(this.b.a)
x.ax=w.gfA()
x.O()
return null},
$S:0}
A.mQS.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.aa:d.dN(s.a)
x=new D.e(t).p_(s)
u=new D.e(u.a.c.b.b).pE(x)
t=w.e
t=w.d?t.e:t.f
return B.J(v,v,v,new B.a6(C.B,v,v,B.jo(B.d(x,N.jI,v,1,v,v,v,v,v,v,w.c.a.cW(t,AC.a9),v,v,v,v,v),C.U),v),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.n,v)},
$S:100}
A.mR6.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.a.c,s=e.b
s.toString
x=t.qN(s)
A:{if(x!=null){t=x.b
s=x.a
w=C.h.E(t/s,0,1)
u=u.a.c.b.b
s=new B.n(AR.dN,B.h(B.a([new E.aIp(w,new D.e(u).i("Time against estimate","\u0627\u0644\u0648\u0642\u062a \u0645\u0642\u0627\u0628\u0644 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u306b\u5bfe\u3059\u308b\u6642\u9593","Zeit gegen\xfcber Sch\xe4tzung"),v),B.d(new D.e(u).q_(t,s),v,v,v,v,v,v,v,v,v,this.b.r.v(this.c.f),v,v,v,v,v)],y.p),C.k,v,C.b,C.j,6,C.c),v)
u=s
break A}u=C.ae
break A}return u},
$S:124}
A.mR7.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:91}
A.mR8.prototype={
$2(d,e){var x,w,v,u,t=this,s=null
if(t.a){x=t.b.a.c
w=x.b.b
x=E.BA(!1,B.d(new D.e(w).i("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),F.eHY,!1,Ai.io,x.gpn())
v=t.c.length===0?s:t.d
u=Ah.uV(x,s,s,6,E.kj(B.d(new D.e(w).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),F.eI3,!1,Ai.iF,v,!1),8)}else{x=t.c.length===0?s:t.d
u=E.BA(!1,B.d(new D.e(t.b.a.c.b.b).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),F.eHT,!1,s,x)}x=e.d<1/0?C.ad:C.Q
return new B.u(t.e,s,B.h(B.a([new I.au(1,x,t.f,s),T.au,u],y.p),C.k,s,C.b,C.f,0,C.c),s)},
$S:32}
A.mUR.prototype={
$0(){return this.a.bo(G.cE)},
$S:0}
A.mUS.prototype={
$0(){return this.a.bo(G.fb)},
$S:0}
A.mUQ.prototype={
$2(d,e){var x,w,v=this,u=null,t=v.a,s=y.p,r=B.a([],s),q=v.b,p=q.c
p.toString
p=B.R(p,C.z)
p=p==null?u:p.gR()
if((p==null?C.x:p).W(15)/15>=1.2){p=q.c
p.toString
p=B.R(p,C.z)
p=p==null?u:p.gR()
p=t/((p==null?C.x:p).W(15)/15)<300}else p=!1
x=v.c
w=v.d
if(p)r.push(B.h(B.a([x,T.au,w],s),C.k,u,C.b,C.j,0,C.c))
else{p=v.e
r.push(new AI.el(I.D(B.a([new B.u(p,u,x,u),Ab.aC,new B.u(p,u,w,u)],s),C.k,u,C.b,C.j,0,u,u),u))}r.push(T.au)
if(e.d<1/0)r.push(I.O(v.f,1))
else{s=q.c
s.toString
s=B.R(s,C.z)
s=s==null?u:s.gR()
r.push(new B.u(u,140*Math.min((s==null?C.x:s).W(15)/15,1.5),v.f,u))}return new B.u(t,u,B.h(r,C.k,u,C.b,C.j,0,C.c),u)},
$S:32}
A.mPI.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.mPH.prototype={
$1(d){},
$S:26}
A.n8x.prototype={
$2(d,e){return d>e?d:e},
$S:42}
A.n8y.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=this,a1=null,a2=B.a([],y.s)
for(x=a0.a,w=x.c,v=a0.b,u=w.a===G.a5,t=0;t<7;++t){s=B.T(B.al(v),B.ap(v),B.aE(v)+t,0,0,0,0)
a2.push(u?G.cj[B.b0(s)-1]:w.gcF()[B.b0(s)-1])}s=a0.c
r=C.d.c4(a2,new A.n8r(a3,s,a4.b/7))
a2=y.p
q=B.a([],a2)
for(x=H.a1(x.d,0,y.S),p=J.S(x.a),x=x.b,o=new H.a2(p,x),n=a0.e,m=n.f,l=y.O,k=a0.d,n=n.e;o.B();){j=o.c
j=j>=0?new B.v(x+j,p.gF()):B.N(B.Z())
t=j.a
i=j.b
j=B.T(B.al(v),B.ap(v),B.aE(v)+t,0,0,0,0)
j=w.gcF()[B.b0(j)-1]
h=w.av(i)
g=B.T(B.al(v),B.ap(v),B.aE(v)+t,0,0,0,0)
f=$.cK()
g=g.a===f.a&&g.b===f.b&&g.c===f.c
if(r){e=B.T(B.al(v),B.ap(v),B.aE(v)+t,0,0,0,0)
e=(u?G.cj[B.b0(e)-1]:w.gcF()[B.b0(e)-1])[0]}else{e=B.T(B.al(v),B.ap(v),B.aE(v)+t,0,0,0,0)
e=u?G.cj[B.b0(e)-1]:w.gcF()[B.b0(e)-1]}d=B.T(B.al(v),B.ap(v),B.aE(v)+t,0,0,0,0)
g=B.h(B.a([new I.bu(1,C.ad,new A.dHQ(t,i/k,g,a1),a1),A2.eE,new B.K(e,a1,s.v(d.a===f.a&&d.b===f.b&&d.c===f.c?n:m),a1,C.a1,a1,a1,a1,a1,a1,1,a1,a1,a1,a1,a1,new H.ax("today-day-label-"+t,l))],a2),C.k,a1,C.b,C.j,0,C.c)
q.push(new I.bu(1,C.ad,new B.dn(new B.fZ(a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,j+", "+h,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,C.n,a1,a1,a1,a1),!1,!1,a1,!0,!1,g,a1),a1))}return I.D(q,C.i,a1,C.b,C.j,0,a1,a1)},
$S:z+48}
A.n8r.prototype={
$1(d){return A9.us(this.a,d,this.b)>this.c-2},
$S:20}
A.j2w.prototype={
$2(d,e){var x,w,v,u,t,s=null,r=C.h.E(e.b*0.45,6,18),q=e.d-1,p=this.a,o=q*C.h.E(p.d,0,1),n=o<2,m=B.a([],y.p)
for(x=this.b,w=x.w,v=0;v<4;++v)m.push(new B.kF(0,q*v/4,0,s,s,s,new B.aF(w,!0,Am.n2,s),s))
q=x.r
m.push(B.dz(0,new B.aF(q,!0,Am.n2,s),s,s,0,0,s,s))
w=n?3:1
if(!n)q=p.e?x.x:x.f
x=n?2:Math.min(r/2,4)
u=n?2:0
x=AH.B3(new B.aq(u,u),new B.aq(x,x))
u=n?4:r
t=n?4:o
m.push(new B.a6(AB.bi,s,s,new B.n(new B.L(0,0,0,w),new B.ae(new B.at(q,s,s,x,s,s,s,C.W),C.S,new B.u(u,t,s,s),new H.ax("today-day-slot-"+p.c,y.O)),s),s))
return new B.ab(C.L,s,C.Y,C.l,m,s)},
$S:141}
A.neR.prototype={
$1(d){return new E.acj(d,null)},
$S:z+51}
A.nez.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.Jf(B.d(new D.e(w).i("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(w).i("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.a([E.aca(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.nej(d),!1),E.kj(B.d(new D.e(w).i("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.nek(d),!1),E.BA(!1,B.d(new D.e(w).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ndx(d))],y.p),400,x)},
$S:z+2}
A.nej.prototype={
$0(){B.aC(this.a,!1).aO(null)
return null},
$S:0}
A.nek.prototype={
$0(){B.aC(this.a,!1).aO(!1)
return null},
$S:0}
A.ndx.prototype={
$0(){B.aC(this.a,!1).aO(!0)
return null},
$S:0}
A.nfx.prototype={
$0(){return this.a.bo(this.b)},
$S:0}
A.nfJ.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=p.c
o.toString
x=y.w
o=B.V(o,C.a2,x).w.a.a<600?16:24
w=Math.floor(Math.max(0,Math.min(e.b-2*o,r.b)))
o=p.c
o.toString
o=B.V(o,C.a2,x).w.a.a<600?16:24
v=p.c
v.toString
if(B.V(v,C.a2,x).w.a.a<600)v=8
else{v=p.c
v.toString
v=B.V(v,C.a2,x).w.a.a<600?16:24}u=r.c
if(u){t=p.c
t.toString
t=B.V(t,C.a2,x).w.a.a<600?16:24}else t=0
s=p.c
s.toString
if(B.V(s,C.a2,x).w.a.a<600)p=16
else{p=p.c
p.toString
p=B.V(p,C.a2,x).w.a.a<600?16:24}x=B.V(d,C.b_,x).w
u=u?C.aR:C.L
return I.a7(new B.a6(u,q,q,new B.u(w,q,r.d.$1(w),q),q),C.l,q,C.t,q,q,new B.ak(o,v,t,p+x.r.d),q,q,q,!1,C.y)},
$S:z+9}
A.nbB.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a,r=s.c
r.toString
x=y.w
r=B.V(r,C.a2,x).w.a.a<600?16:24
w=Math.floor(Math.max(0,Math.min(e.b-2*r,u.b)))
r=s.c
r.toString
r=B.V(r,C.a2,x).w.a.a<600?16:24
v=u.c
if(v){s=s.c
s.toString
s=B.V(s,C.a2,x).w.a.a<600?16:24}else s=0
x=v?C.H:C.B
return new B.n(new B.ak(r,0,s,0),new B.a6(x,t,t,new B.u(w,t,new B.a6(C.aK,t,t,u.d,t),t),t),t)},
$S:139}
A.nd9.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Settings",g="Add entry",f="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",e="\u8a18\u9332\u3092\u8ffd\u52a0",d="Eintrag hinzuf\xfcgen",a0="Fieldwork Studio",a1=this.a,a2=a1.a.c
if(!a2.f){a2=a2.b.b
x=B.d(new D.e(a2).i("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return H.ek(!0,B.P(I.a7(E.acg(B.a([E.BA(!1,B.d(new D.e(a2).i("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i,new A.nbQ(a1))],y.p),F.eI_,i,x,K.ai2),C.l,i,C.t,i,i,new B.L(24,24,24,24),i,i,i,!1,C.y),i,i),!0,!1,C.I,!0,!0)}w=a2.aP("maya")
a2=y.w
x=B.V(a3,C.a2,a2).w.a.a
if(x<600)x=U.bu
else x=x<1024?U.cL:U.bZ
v=x===U.bu
x=B.a([],y.V)
for(u=H.a1(B.a([new B.v(a1.z,S.aL),new B.v(a1.Q,S.bx),new B.v(a1.as,S.bx),new B.v(a1.at,S.aL)],y.U),0,y.b),t=J.S(u.a),u=u.b,s=new H.a2(t,u);s.B();){r=s.c
r=r>=0?new B.v(u+r,t.gF()):B.N(B.Z())
q=r.a
p=r.b
r=a1.a.c.b.b
x.push(new E.ack(p.a,new B.K(new D.e(r).gkC()[q].a,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.K(new D.e(r).gkC()[q].b,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),p.b))}u=a1.a.c
t=u.dx
s=B.a([],y.E)
for(o=0;o<5;++o){n=G.bI[o]
r=n.a
m=F.aQo[r]
A:{if(G.fb===n&&v){r=new D.e(a1.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Stunden")
break A}if(G.lS===n&&v){r=new D.e(a1.a.c.b.b).i(h,"\u0627\u0644\u0636\u0628\u0637","\u8a2d\u5b9a","Optionen")
break A}l=new D.e(a1.a.c.b.b)
r=[l.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),l.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),l.i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),l.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),l.i(h,"\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][r]
break A}s.push(new E.aIj(new E.iY(m,i,i,i,i),r))}r=a1.a.c
m=r.r
r=r.ch==null&&r.Q==null
a2=B.V(a3,C.a2,a2).w.a.a
if(a2<600)a2=U.bu
else a2=a2<1024?U.cL:U.bZ
l=a1.a
if(a2===U.bZ){a2=A.mCi(a1)
a2=E.BA(!1,B.d(new D.e(l.c.b.b).i(g,f,e,d),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),K.wZ,!1,i,a2)}else{a2=l.c.b.b
l=new D.e(a2).i(g,f,e,d)
a2=new D.e(a2).i(g,f,e,d)
l=E.dbc(E.Jg(!1,K.wZ,A.mCi(a1),i,a2,!1),l)
a2=l}l=A.bCf(w)
k=B.d(w,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
j=a1.a.c
k=E.Az(new AD.aUI(4,18,new E.Jd(l,24,i,i),i),new A.nbR(a1),!1,B.d(new D.e(j.b.b).i(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),k,i)
switch(j.r.a){case 0:l=A.qb9(a1)
break
case 1:l=A.q73(a1)
break
case 2:l=A.q1o(a1)
break
case 3:l=A.q7Y(a1)
break
case 4:l=A.q7K(a1)
break
default:l=i}return E.p35(new E.bj2(s,m.a,new A.nbS(a1),new A0.ff(l,i),i,F.eE4,a2,k,r,i),u.gqu(),t,x)},
$S:145}
A.nbQ.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.e0(G.bj)
return null},
$S:0}
A.nbS.prototype={
$1(d){return this.a.bo(G.bI[d])},
$S:2}
A.nbR.prototype={
$0(){return this.a.bo(G.lS)},
$S:0}
A.nmW.prototype={
$1(d){return d.length!==0},
$S:20}
A.nmE.prototype={
$1(d){return(d.length===0?C.dh:new B.hU(d)).gag(0).toUpperCase()},
$S:12}
A.kyX.prototype={
$1(d){return d.a===this.a.c},
$S:113}
A.lOO.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.gfS(),s=t.b,r=B.V(d,v,y.w).w,q=s.d
if(q==null){q=B.R(d,C.z)
q=q==null?v:q.gR()
if(q==null)q=C.x}else q=new B.c3(q)
q=r.q9(!0,q)
r=E.oHv(s.r,s.f,C.ac)
x=E.oHv(s.r,s.f,C.K)
w=v
switch(s.a.a){case 0:break
case 1:w=C.ac
break
case 2:w=C.K
break}return B.fS(E.p2A(w,new A.lON(u,s),x,!1,new A.cBf(t,u.e),new B.lH(s.b.b,v,v),v,N.ie,r,"Stint"),q)},
$S:347}
A.lON.prototype={
$2(d,e){var x,w,v,u=this.a,t=B.av(y.cl,y.aI)
for(x=[!1,!0],w=0;w<2;++w){v=x[w]
t.a3(0,new B.cM(C.d1,!v,!1,!1,v,C.aS),new A.lOL(u))}e.toString
return new M.hS(this.b,Ay.Fw(new At.hn(t,e,null),new A.lOM(u)),null)},
$S:z+34}
A.lOM.prototype={
$0(){var x=this.a.e.gaH()
return x==null?null:x.iG()},
$S:0}
A.lOL.prototype={
$0(){var x=this.a.e.gaH()
return x==null?null:x.hx()},
$S:0};(function installTearOffs(){var x=a._instance_0u,w=a.installInstanceTearOff,v=a._instance_1u
var u
x(u=A.ccR.prototype,"gj0","ce",8)
w(u,"gl_",0,0,null,["$1","$0"],["ds","l0"],38,0,0)
v(u,"gcF9","cFa",50)
x(u=A.bBG.prototype,"giN","en",8)
v(u,"gkA","d4",49)
x(u,"giv","hx",3)
x(u,"glm","iG",3)})();(function inheritance(){var x=a.inheritMany
x(B.k,[A.ccz,A.b5d,A.b3a,A.b1C,A.c2v,A.cBf])
x(B.l,[A.ccR,A.eJ4,A.cmX,A.cd7,A.bBG,A.exH])
x(B.dY,[A.jcz,A.jcA,A.jbX,A.jjS,A.jjd,A.ji7,A.jia,A.n5A,A.n5s,A.n42,A.n44,A.kHx,A.kHa,A.kFA,A.kDq,A.kBX,A.muq,A.mua,A.mu7,A.msM,A.mra,A.mpI,A.mpb,A.mlz,A.mlA,A.ml_,A.mkg,A.nj6,A.mAQ,A.mEK,A.jmT,A.mTU,A.mTI,A.mR6,A.mR7,A.mR8,A.mUQ,A.n8x,A.n8y,A.j2w,A.nfJ,A.nbB,A.nd9,A.lOO,A.lON])
x(B.d6,[A.jeC,A.jeD,A.jbW,A.jdX,A.jhY,A.jhZ,A.jeJ,A.jeK,A.ji_,A.ji8,A.ji0,A.ji3,A.ji5,A.ji6,A.ji9,A.jeI,A.n43,A.kI2,A.kII,A.kHU,A.kFE,A.kFD,A.kFB,A.kFC,A.kEV,A.kAF,A.kzB,A.kzs,A.kDC,A.kBU,A.kBW,A.kAN,A.kEr,A.lek,A.lea,A.leb,A.mvv,A.mvm,A.muG,A.mt2,A.mt1,A.mt_,A.mt0,A.mp0,A.mnw,A.mr3,A.mpO,A.mr5,A.mpN,A.mr6,A.mpM,A.mr7,A.mpL,A.mr8,A.mpK,A.msh,A.mr9,A.mdS,A.meO,A.meP,A.moo,A.msB,A.msC,A.mlI,A.mir,A.mh2,A.mis,A.mh1,A.mit,A.mh0,A.miv,A.mh_,A.miw,A.mgZ,A.mix,A.mgY,A.miy,A.mgX,A.mkB,A.mjI,A.mkA,A.mjJ,A.nrX,A.nrY,A.nrp,A.mHb,A.mH1,A.mAG,A.mAz,A.mAy,A.mHv,A.mCa,A.mC9,A.mGK,A.mzY,A.mzK,A.mzX,A.mEF,A.mEG,A.mEH,A.mEI,A.mEJ,A.mEL,A.mG2,A.mEM,A.krO,A.jmM,A.jmN,A.jmO,A.mZ8,A.mTV,A.mTW,A.mTZ,A.mR5,A.mQS,A.mPH,A.n8r,A.neR,A.nez,A.nbS,A.nmW,A.nmE,A.kyX])
x(B.dX,[A.jdj,A.jdk,A.jbd,A.jdz,A.ji2,A.ji4,A.jff,A.n6i,A.n6D,A.kAg,A.kzC,A.kBV,A.kAM,A.kAO,A.kE6,A.mnl,A.mmR,A.mr4,A.mpJ,A.mdT,A.mdU,A.md5,A.mdV,A.meQ,A.mex,A.meR,A.meS,A.moK,A.moy,A.mo_,A.mop,A.mn_,A.mjk,A.mkh,A.mki,A.nrq,A.mH2,A.mAP,A.mAR,A.mCq,A.mBH,A.mCE,A.mGB,A.mGC,A.mA6,A.mzL,A.mCT,A.mCS,A.mDT,A.mDS,A.krF,A.jmh,A.jmg,A.jmf,A.mYw,A.mTX,A.mTG,A.mTH,A.mS0,A.mSC,A.mUR,A.mUS,A.mPI,A.nej,A.nek,A.ndx,A.nfx,A.nbQ,A.nbR,A.lOM,A.lOL])
x(B.i,[A.dQo,A.ce4,A.chd,A.ctV,A.bqI,A.coL,A.eJL,A.dHQ,A.a_i,A.AP,A.JT,A.bw4])})()
B.cA(b.typeUniverse,JSON.parse('{"ccz":{"k":[],"b":[]},"b5d":{"k":[],"b":[]},"bqI":{"i":[],"b":[]},"b3a":{"k":[],"b":[]},"b1C":{"k":[],"b":[]},"cd7":{"l":["b1C"]},"bBG":{"l":["cBf"]},"AP":{"i":[],"b":[]},"c2v":{"k":[],"b":[]},"cBf":{"k":[],"b":[]},"ccR":{"l":["ccz"]},"dQo":{"i":[],"b":[]},"ce4":{"i":[],"b":[]},"eJ4":{"l":["b5d"]},"chd":{"i":[],"b":[]},"ctV":{"i":[],"b":[]},"cmX":{"l":["b3a<1>"]},"coL":{"i":[],"b":[]},"eJL":{"i":[],"b":[]},"dHQ":{"i":[],"b":[]},"a_i":{"i":[],"b":[]},"JT":{"i":[],"b":[]},"bw4":{"i":[],"b":[]},"exH":{"l":["c2v"]}}'))
var y=(function rtii(){var x=B.M
return{h:x("eZ"),k:x("aW"),D:x("e8"),J:x("o<fW>"),L:x("o<dJ>"),B:x("o<Je>"),r:x("o<XQ>"),j:x("o<St>"),E:x("o<aIj>"),x:x("o<XS>"),v:x("o<CK<m>>"),M:x("o<CK<e3>>"),Q:x("o<CK<e4>>"),Z:x("o<acf>"),g:x("o<OA>"),T:x("o<aci>"),q:x("o<w0<ev>>"),F:x("o<w0<ez>>"),V:x("o<ack>"),e:x("o<cB>"),c:x("o<dj>"),C:x("o<eo>"),U:x("o<+(dN<l<k>>,k2)>"),K:x("o<+glyph,label,run(kk,m,~())>"),s:x("o<m>"),Y:x("o<h8>"),p:x("o<b>"),n:x("dJ"),d:x("ar<fw>"),z:x("ar<l<k>>"),f:x("ar<cd7>"),t:x("ar<bBG>"),a:x("U<m>"),w:x("eY"),W:x("Su<ev>"),o:x("Su<ez>"),m:x("CK<m>"),P:x("CK<e3>"),a3:x("CK<e4>"),b0:x("DZ"),R:x("w0<ev>"),u:x("w0<ez>"),A:x("aIy<m>"),b:x("+(dN<l<k>>,k2)"),_:x("+date,end,id,note,project,start(aW,w,m,+(m,m,m,m),m,w)"),cl:x("h7"),aa:x("ei"),I:x("fn<aW>"),N:x("m"),bA:x("qk"),G:x("bA"),cL:x("e3"),b3:x("e4"),aF:x("mo<m>"),O:x("ax<m>"),bw:x("aT<m>"),l:x("b"),y:x("z"),i:x("q"),S:x("w"),X:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){var x=a.makeConstList
F.cyq=new B.ak(0,0,0,8)
F.czt=new B.ak(16,18,16,12)
F.ahY=new E.kk("M3 6h.5M8 6h13M3 12h.5M8 12h13M3 18h.5M8 18h13",!1)
F.a28=new E.kk("M3 6a1 1 0 0 1 1-1h5l2 2h9a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1Z",!1)
F.eHt=new E.kk("M3 7h3m5 0h10M3 17h10m5 0h3M11 7a2.5 2.5 0 1 1-5 0 2.5 2.5 0 1 1 5 0M18 17a2.5 2.5 0 1 1-5 0 2.5 2.5 0 1 1 5 0",!1)
F.aQo=x([K.b37,F.ahY,F.a28,K.Ps,F.eHt],B.M("o<kk>"))
F.eE4=new B.n(B1.oE,Az.QT,null)
F.b32=new E.kk("M6 3h8l5 5v13H6ZM14 3v5h5M9 13h6M9 17h6",!1)
F.b33=new E.kk("M4 5h16v14H4ZM4 16l5-5 5 5 2-2 4 4M17 9a1.5 1.5 0 1 1-3 0 1.5 1.5 0 1 1 3 0",!1)
F.eHu=new E.kk("M10 2h4M12 14V9M20 14a8 8 0 1 1-16 0 8 8 0 1 1 16 0",!1)
F.eHx=new E.kk("M3 6h18v14H3ZM9 6V3h6v3M3 11q9 4 18 0M12 12v3",!1)
F.b38=new E.kk("M10 4H5a1 1 0 0 0-1 1v14a1 1 0 0 0 1 1h5M15 8l4 4-4 4M19 12H9",!0)
F.eHJ=new E.kk("M15 6v12a3 3 0 1 0 3-3H6a3 3 0 1 0 3 3V6a3 3 0 1 0-3 3h12a3 3 0 1 0-3-3",!1)
F.eHK=new E.kk("M3 6h18M9 6V3h6v3M6 6l1 15h10l1-15M10 10v7m4-7v7",!1)
F.eHM=new E.kk("M20 12a8 8 0 1 1-2.34-5.66M20 3v4h-4",!1)
F.eHO=new E.iY(K.b39,null,null,null,null)
F.eHw=new E.kk("M6 3h8l5 5v13H6ZM14 3v5h5",!1)
F.eHQ=new E.iY(F.eHw,null,null,null,null)
F.eHI=new E.kk("M5 3h11l3 3v14a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1ZM8 3v5h7V3M8 21v-7h8v7",!1)
F.b3f=new E.iY(F.eHI,null,null,null,null)
F.eHs=new E.kk("M7 4v16l13-8Z",!1)
F.eHT=new E.iY(F.eHs,null,null,null,null)
F.eHU=new E.iY(K.b34,null,null,null,null)
F.b3g=new E.iY(K.Ps,null,null,null,null)
F.eHV=new E.iY(K.Pt,null,null,null,null)
F.eHW=new E.iY(F.a28,null,null,null,null)
F.eHG=new E.kk("M3 5h18M6 12h12m-9 7h6",!1)
F.eHX=new E.iY(F.eHG,null,null,null,null)
F.eHE=new E.kk("M6 6h12v12H6Z",!1)
F.eHY=new E.iY(F.eHE,null,null,null,null)
F.b3h=new E.iY(K.a27,null,null,null,null)
F.eHv=new E.kk("M4 5h16v11H9l-5 4Z",!1)
F.eHZ=new E.iY(F.eHv,null,null,null,null)
F.b3i=new E.iY(F.ahY,null,null,null,null)
F.eI_=new E.iY(F.b38,null,null,null,null)
F.eHL=new E.kk("M3 3l18 18M17.5 18H7a4 4 0 0 1-.6-8A6 6 0 0 1 9 6.3M13 6a6 6 0 0 1 4.6 4.4A4 4 0 0 1 20.8 16",!1)
F.eI0=new E.iY(F.eHL,null,null,null,null)
F.eHB=new E.kk("M4 11V9a3 3 0 0 1 3-3h13m-3-3 3 3-3 3M20 13v2a3 3 0 0 1-3 3H4m3-3-3 3 3 3",!1)
F.eI3=new E.iY(F.eHB,null,null,null,null)
F.eIm=new E.aIs(null,26,null)
F.eIo=new E.ace(24,null,null)
F.fPI=new A.JT(24,F.b3g,null)
F.fPO=new A.JT(40,F.b3i,AV.pM)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"qRF","pGo",()=>{var w,v=B.a([],B.M("o<ec>"))
for(w=0;w<6;++w)v.push(K.afj[w].gQK())
return v})
x($,"qOk","pEO",()=>{var w,v,u,t,s=B.a([],B.M("o<pq>"))
for(w=$.pGo(),v=w.length,u=0;u<w.length;w.length===v||(0,B.A)(w),++u){t=w[u]
s.push(M.wP(t.a,C.d.gag(t.c),t.b))}return s})})()};
(a=>{a["DnM06mHTf/gSphW6SMi+DcqNdhs="]=a.current})($__dart_deferred_initializers__);