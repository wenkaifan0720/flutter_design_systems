((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A7,Y,A8,Aw,Ax,Ay,H,Az,A9,AA,A3,AB,AC,Z,AD,W,D,AE,AF,A={
qbg(d){var x=null
return H.ek(!1,Ar.mD(B.J(x,x,x,B.lL(C.l,x,d.r,C.cX,B.mx(),new A.kPP(d),x,x,C.et,!1,x,C.ew),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),new A.kP8(d),y.H),!0,!1,C.J,!0,!0)},
pmD(d){var x="Projects",w="\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639",v="Projekte",u=d.a.c,t=u.b.b,s=new D.e(t).i(x,w,"\u30d7\u30ed\u30b8\u30a7\u30af\u30c8",v)
u=u.z
return new E.a4H(B.a([new E.OY(new D.e(t).i(x,w,"\u30d7\u30ed\u30b8\u30a7\u30af\u30c8",v),null),new E.OY(new D.e(t).i("Team","\u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0","Team"),null)],y.g),u.a,new A.kLZ(d),s,null)},
pmV(d){var x=null,w=B.d(new D.e(d.a.c.b.b).i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),v=d.c
v.toString
v=B.U(v,C.a2,y.w).w.a.a<600?16:24
return new E.a4D(w,x,B.a([d.gfK()],y.p),!0,v,x)},
plP(d,e){return B.h(B.a([A.pmV(d),I.P(H.ek(!0,d.vS(new A.kHG(d,e)),!0,!1,C.J,!0,!1),1)],y.p),C.k,null,C.b,C.j,0,C.c)},
plm(d,e,f){var x,w,v,u,t,s=d.a.c
s=new D.e(s.b.b).qr(As.v4(s,e.a))
x=B.a([],y.p)
for(w=e.r,v=w.length,u=0;u<v;++u){t=w[u]
x.push(new E.Ju(A.bDz(d.a.c.aN(t)),32,null,null))}return E.pbu(x,f,s,32)},
qai(d,e,f){return new H.bZ(E.pbH(new A.kGt(d,e),f),new H.ay("person-"+e,y.O))},
pmc(d,e,f){return new B.aX(new A.kKr(d,e,f),null,d.gfp(),null)},
qaR(d){return B.h(B.a([A.pmV(d),I.P(H.ek(!0,d.B4(new A.kLv(d),1136),!0,!1,C.J,!0,!1),1)],y.p),C.k,null,C.b,C.j,0,C.c)},
qa3(d,e){var x,w=d.a.c.fd(e)
A:{if(w!=null){x=d.a.c.b.b
x=new D.e(x).mC(D.am(w.b,x))
break A}x=new D.e(d.a.c.b.b).i("No timer running","\u0644\u0627 \u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u306f\u6b62\u307e\u3063\u3066\u3044\u307e\u3059","Kein Timer l\xe4uft")
break A}return x},
poA(d){var x,w,v,u,t=null,s=V.wm(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=new D.e(s).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(s).ap(r)
w=q===0
v=w?t:new D.e(d.a.c.b.b).ap(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=S.eb
break A}u=S.fi
break A}s=A.oFB(v,w?t:new D.e(d.a.c.b.b).i("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),t,x,u,s)
x=d.a.c.b.b
v=new D.e(x).i("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).ap(p)
return B.a([s,A.oFB(t,t,new D.e(d.a.c.b.b).qp(o),v,t,x)],y.Z)},
qcJ(d){var x,w,v,u=null,t=d.a.c.glC().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).i("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).qP(x.gr_(),t)
x=A.oFB(u,u,new D.e(d.a.c.b.b).i("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x)
break A}return x},
pnD(d,e,f){var x,w=null,v=d.c
v.toString
v=E.dU(v)
x=d.c
x.toString
x=B.a([B.J(w,w,w,B.d(e,w,w,w,w,w,w,w,w,w,v.b.e.v(E.dU(x).a.e),w,w,w,w,w),!1,w,w,w,w,w,!1,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.n,w),T.av],y.p)
C.d.D(x,f)
return new E.SS(B.h(x,C.k,w,C.b,C.j,0,C.c),L.b5,w)},
qcR(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=V.wl(d.a.c),t=d.a.c,s=t.b.b
return A.pnD(d,new D.e(s).i(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),B.a([new E.bZn(u.c,u.a,u.b,new D.e(s).i(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new A.llF(d),V.v5(t),null)],y.p))},
pnY(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e="Estimate and actual time",d="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",a0="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",a1="Gesch\xe4tzte und tats\xe4chliche Zeit",a2=a3.c
a2.toString
a2=E.dU(a2)
x=a3.c
x.toString
w=a2.b.r.v(E.dU(x).a.f)
x=new D.e(a3.a.c.b.b).i(e,d,a0,a1)
a2=y.p
v=B.a([],a2)
u=a3.a.c.glC().length
t=a3.a
if(u===0)v.push(B.d(new D.e(t.c.b.b).i("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),f,f,f,f,f,f,f,f,f,w,f,f,f,f,f))
else{u=t.c
t=u.b.b
s=B.d(new D.e(t).i("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit."),f,f,f,f,f,f,f,f,f,w,f,f,f,f,f)
t=new D.e(t).i(e,d,a0,a1)
u=V.wk(u)
r=B.a([],y.c)
for(q=V.wj(a3.a.c),p=q.length,o=y.e,n=0;n<q.length;q.length===p||(0,B.A)(q),++n){m=q[n]
l=B.a([],o)
for(k=m.b,j=k.length,i=0;i<k.length;k.length===j||(0,B.A)(k),++i){h=k[i]
g=h.b
if(g!=null)l.push(new P.cB(h.a/60,g/60))}r.push(new P.dj(m.a,l))}C.d.D(v,B.a([s,T.av,E.pbQ(new A.llv(a3),new A.llw(a3),a4,t,u,r)],a2))}return A.pnD(a3,x,v)},
qh_(d){var x=null
return Ar.mD(H.ek(!1,B.J(x,x,x,B.lL(C.l,x,d.f,C.cX,B.mx(),new A.mCV(d),x,x,C.et,!1,x,C.ew),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),!0,!1,C.J,!0,!0),new A.mD3(d),y.H)},
pqn(d){return new A.muW(d)},
pqR(d){var x
d.e.fT(L.dx)
x=d.a.c
new A.mwB().$1(x.c)
x.O()},
mmM(d){var x=0,w=B.ak(y.H)
var $async$mmM=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:x=2
return B.aa(d.bP(),$async$mmM)
case 2:if(f&&d.c!=null)d.a.c.nR()
return B.ai(null,w)}})
return B.aj($async$mmM,w)},
qfQ(d){return new A.mur(d)},
qgd(d){return new A.mv6(d)},
mx5(d,e){var x=0,w=B.ak(y.H),v,u
var $async$mx5=B.al(function(f,g){if(f===1)return B.ah(g,w)
for(;;)switch(x){case 0:x=e===G.dP&&d.a.c.ch!=null?3:4
break
case 3:x=5
return B.aa(d.bP(),$async$mx5)
case 5:if(!g||d.c==null){x=1
break}d.a.c.ef(null)
case 4:u=d.a.c
u.y=e
u.O()
case 1:return B.ai(v,w)}})
return B.aj($async$mx5,w)},
qgz(a1,a2,a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Aufgaben",f=a1.a.c,e=f.c,d=f.gjd(),a0=J.fL(a1.a.c.ax.a[7])&&e.goj()
f=a1.a.c
x=y.p
w=B.a([a1.tm(F.eJh,new D.e(f.b.b).i("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren"),f.ge3(),!0),a1.gfK()],x)
f=a1.a.c.b.b
f=E.pbR(a1.e,new D.e(f).i("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.myE(a1),new D.e(f).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"))
v=A.qfw(a1,a3)
u=a1.a.c
t=u.e
s=t?K.a2A:K.PX
u=u.b.b
f=B.a([f,Ah.v3(v,h,h,6,E.km(B.d(t?new D.e(u).i("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(u).i("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),new E.j0(s,h,h,h,h),!1,h,new A.myF(a1),!1),8)],x)
if(a3){v=new D.e(a1.a.c.b.b).i("View","\u0637\u0631\u064a\u0642\u0629 \u0627\u0644\u0639\u0631\u0636","\u8868\u793a","Ansicht")
u=B.a([],y.F)
for(t=y.u,r=0;r<2;++r){q=Aa.k0[r]
s=new D.e(a1.a.c.b.b)
u.push(new E.wb(q,[s.i("List","\u0642\u0627\u0626\u0645\u0629","\u30ea\u30b9\u30c8","Liste"),s.i("Table","\u062c\u062f\u0648\u0644","\u8868","Tabelle")][q.a],t))}f.push(new B.a6(C.C,h,h,new E.SV(u,a1.a.c.y,A.qgd(a1),!1,v,h,y.o),h))}if(e.gj2()>0){v=B.a([],x)
u=e.a
if(u!==G.fV)v.push(E.pby(new D.e(a1.a.c.b.b).uA(u),new A.myG(a1),!0))
for(u=e.d,u=u.gaR(u);u.B();){t=u.gF()
v.push(new E.a4E(a1.a.c.bl(t),!0,new A.myH(a1,t),h))}for(u=e.e,u=u.gaR(u);u.B();){t=u.gF()
v.push(new E.a4E(a1.a.c.aN(t),!0,new A.myI(a1,t),h))}for(u=e.f,u=u.gaR(u);u.B();){t=u.gF()
s=new D.e(a1.a.c.b.b)
v.push(new E.a4E([s.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),s.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),s.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][t.a],!0,new A.myJ(a1,t),h))}f.push(Al.i4(L.D,v,L.ar,C.w,8,8))}v=a1.a.c
if(v.e){u=y.N
v=E.hv1(new D.e(v.b.b).p_(Z.fp(v.d,u).a.a),h,K.b43)
t=a1.a.c
s=t.b.b
p=new D.e(s).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
t=B.a([a1.tm(F.aiw,new D.e(s).i("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),t.goZ(),!0)],x)
for(s=A.pq2(a1,Z.fp(a1.a.c.d,u)),o=y.aF,r=0;r<3;++r){n=s[r]
m=n.b
l=a1.a.c
k=B.nc(u)
k.D(0,l.d)
l=new Z.mv(k,o).gaf(0)===0?h:n.c
t.push(new E.aJB(m,new E.bk2(new E.j0(n.a,h,h,h,h),m,l,h,!1,!0,h),h))}f.push(I.b3(L.D,B.a([v,E.pbX(t,p)],x),L.ay,C.w,L.D,6,8,h))}v=a0?K.a2D:K.PX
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
if(a0){p=A.pqn(a1)
s.push(E.km(B.d(new D.e(a1.a.c.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,p,!1))}i=E.acZ(s,new E.j0(v,h,h,h,h),u,t,h)
v=new A.mzS()
u=a1.a.c
if(u.at!==N.cW)return a1.tU(new D.e(u.b.b).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",g),E.oFA(a1.vS(new A.myK(v,f,a1,i)),u.ge3()),w)
t=new D.e(u.b.b).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",g)
x=B.a([E.oFA(new H.a4(new A.myL(a1,v,f,d,i,a2),h),u.ge3())],x)
if(!a1.a.c.e){f=a1.c
f.toString
v=y.w
f=B.U(f,C.a2,v).w.a.a<600?16:24
u=a1.c
u.toString
if(B.U(u,C.a2,v).w.a.a<600)u=16
else{u=a1.c
u.toString
u=B.U(u,C.a2,v).w.a.a<600?16:24}s=a1.c
s.toString
x.push(new B.d_(h,h,f,u+B.U(s,C.b_,v).w.r.d,h,h,E.pbF(K.xe,B.d(new D.e(a1.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),A.qfQ(a1)),h))}return a1.tU(t,new B.ab(C.L,h,C.Y,C.l,x,h),w)},
qeX(d,e){var x,w,v,u,t,s=null,r=e.a,q=y.N,p=B.ck([r],q),o=d.a.c
if(o.e)x=Z.fp(o.d,q).a.k(0,r)
else{q=o.ch
x=(q==null?s:q.c.a)===r}w=d.a.c.aN(e.e)
r=d.a.c.e?new B.fm(!0,B.cG(E.bk0(!1,s,new A.mlq(),s,!1,x),!0,s),s):new E.Ju(A.bDz(w),40,s,s)
q=D.am(e.b,d.a.c.b.b)
o=d.c
o.toString
o=B.O(o,C.z)
o=o==null?s:o.gP()
q=B.d(q,s,s,(o==null?C.x:o).W(15)/15>=1.2?4:s,s,s,s,s,s,s,s,s,s,s,s,s)
v=d.a.c.bl(e.d)
u=d.a.c.b.b
o=u===G.a5?"\u060c ":" \xb7 "
u=B.d(v+o+new D.e(u).fz(e.f),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
o=d.a.c.e?s:new AZ.JU(A.qgs(d,e),s)
t=E.AH(new B.a_(!0,new A.Kb(24,r,s),s),new A.mlr(d,e),x,u,q,o)
r=d.a.c
if(r.e)t=new B.cL(B.J(s,s,x,t,!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.n,s),s)
r=r.b.b
q=e.y?new D.e(r).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(r).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
return E.pbT(new AY.z_(t,s),B.a([new Av.eq(q,s,new A.mls(d,p,e),!1,s),new Av.eq(new D.e(r).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),s,new A.mlt(d,p),!0,s)],y.C))},
pq2(d,e){var x,w,v,u=e.gf9(e)&&J.mY(d.a.c.ax.a[7],new A.mmm(e)).cN(0,new A.mmn()),t=d.a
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
return B.a([new B.PP(K.PX,x,new A.mmo(d,e,u)),new B.PP(F.a2C,new D.e(w).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.mmp(d,e)),new B.PP(F.eJf,new D.e(w).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.mmq(d,e))],y.K)},
qgs(d,e){var x,w,v,u,t,s,r,q=null,p="Task actions",o="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",n="Aufgabenaktionen",m=d.a.c.b.b,l=new D.e(m).i(p,o,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",n),k=m===G.a5?"\u060c ":" \xb7 ",j=e.a
m=new D.e(m).i(p,o,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",n)
x=y.x
w=B.a([],x)
for(v=A.pq2(d,B.ck([j],y.N)),u=0;u<3;++u){t=v[u]
s=B.a([],x)
r=t.b
if(r===new D.e(d.a.c.b.b).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"))s.push(new E.Yn("",q,q,!1,!0))
s.push(new E.Yn(r,t.c,q,r===new D.e(d.a.c.b.b).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),!1))
C.d.D(w,s)}return new E.bZu(w,new A.mwM(l+k+j),m,q)},
bBd(d,e,f){var x=0,w=B.ak(y.H),v,u,t
var $async$bBd=B.al(function(g,h){if(g===1)return B.ah(h,w)
for(;;)switch(x){case 0:u=d.a.c.ch
t=e.k(0,u==null?null:u.c.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.aa(d.bP(),$async$bBd)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ai(v,w)}})
return B.aj($async$bBd,w)},
pqF(d,e){return A.bBd(d,e,new A.mwk(d,e))},
eFz(d,e){var x=0,w=B.ak(y.H),v,u,t
var $async$eFz=B.al(function(f,g){if(f===1)return B.ah(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.aa(A.nze(null,new A.mvZ(d),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$eFz)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.aa(A.bBd(d,e,new A.mw_(d,e,u)),$async$eFz)
case 5:case 4:return B.ai(null,w)}})
return B.aj($async$eFz,w)},
qgJ(d){var x=null,w=d.a.c.gfF(),v=d.a.c,u=v.e,t=y.p
u=B.a([E.pbz(new A.mAb(d),w,new A.mAc(),d.gkG(),new D.e(v.b.b).i("Select every row on this page","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0635\u0641\u0648\u0641 \u0647\u0630\u0647 \u0627\u0644\u0635\u0641\u062d\u0629","\u3053\u306e\u30da\u30fc\u30b8\u306e\u884c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Zeilen dieser Seite ausw\xe4hlen"),u,y.G)],t)
if(d.a.c.gfF().giB()>1){w=d.a.c
v=new D.e(w.b.b).i("Pages","\u0627\u0644\u0635\u0641\u062d\u0627\u062a","\u30da\u30fc\u30b8","Seiten")
C.d.D(u,B.a([Q.m,new B.a6(C.C,x,x,new E.a4G(w.gfF().r,d.a.c.gfF().giB(),d.a.c.gfF().grT(),v,x),x)],t))}return B.h(u,C.k,x,C.b,C.j,0,C.c)},
qfw(d,e){var x=d.a.c,w=new A.mth(x.c,d)
if(!e)return w.$1(A.qfY(d))
return new E.bZB(new A.mt8(w),new A.mt9(d),new D.e(x.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),520,null)},
pqd(d,e,a0,a1){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Labels",j="Assignee",i="Zust\xe4ndig",h=new D.e(d.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt"),g=y.s,f=B.a([],g)
for(x=0;x<3;++x)f.push(G.bo[x].a)
w=y.N
v=E.hv8(l,l,d.a.c.gkY(),h,new A.mq0(a0),f,e.d,w)
f=d.c
f.toString
f=B.O(f,C.z)
h=f==null?l:f.gP()
h=(h==null?C.x:h).W(15)
f=new D.e(d.a.c.b.b).i("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
u=e.a
t=B.a([],y.Q)
for(s=y.a3,x=0;x<3;++x){r=G.hg[x]
q=new D.e(d.a.c.b.b)
t.push(new E.CX(r,[q.i("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),q.i("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),q.i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][r.a],s))}f=E.hwQ(t,f,new A.mq1(a0),u,y.b3)
u=new D.e(d.a.c.b.b).i("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
t=e.b
s=B.a([],y.M)
for(q=y.P,x=0;x<3;++x){r=N.hx[x]
p=new D.e(d.a.c.b.b)
s.push(new E.CX(r,[p.i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),p.i("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),p.i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][r.a],q))}q=y.p
t=B.a([f,E.hwQ(s,u,new A.mq2(a0),t,y.cL)],q)
u=d.c
u.toString
u=B.O(u,C.z)
f=u==null?l:u.gP()
f=(f==null?C.x:f).W(15)
u=d.a
if(a1){u=u.c.b.b
u=B.h(B.a([v,E.hv8(l,l,new D.e(u).gll(),new D.e(u).i(k,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",k),new A.mq4(a0),G.bT,e.f,y.n)],q),C.k,l,C.b,C.j,12,C.c)
s=new D.e(d.a.c.b.b).i(j,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",i)
g=B.a([],g)
for(x=0;x<5;++x)g.push(G.aY[x].a)
g=B.a([u,E.hv8(l,l,d.a.c.gjb(),s,new A.mq5(a0),g,e.e,w)],q)}else{u=u.c.b.b
s=new D.e(u).i(j,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",i)
u=new D.e(u).i("Anyone","\u0623\u064a \u0634\u062e\u0635","\u5168\u54e1","Alle")
p=B.a([],g)
for(x=0;x<5;++x)p.push(G.aY[x].a)
o=d.a.c
g=B.a([],g)
for(x=0;x<5;++x){n=G.aY[x].a
if(e.e.k(0,n))g.push(n)}g=E.oFD(o.gjb(),u,s,new A.mq6(a0),p,g,w)
w=d.a.c.b.b
u=new D.e(w).i(k,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",k)
s=new D.e(w).i("Any label","\u0623\u064a \u0648\u0633\u0645","\u3059\u3079\u3066\u306e\u30e9\u30d9\u30eb","Alle Labels")
p=B.a([],y.L)
for(x=0;x<3;++x){m=G.bT[x]
if(e.f.k(0,m))p.push(m)}g=B.a([v,B.h(B.a([g,E.oFD(new D.e(w).gll(),s,u,new A.mq7(a0),G.bT,p,y.n)],q),C.k,l,C.b,C.j,12,C.c)],q)}return B.h(B.a([new X.hk(t,160*(h/15),10,l),Q.m,new X.hk(g,160*(f/15),10,l)],q),C.k,l,C.b,C.f,0,C.c)},
mqJ(d){var x=0,w=B.ak(y.H),v,u,t
var $async$mqJ=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:u=d.a.c.c.nj()
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.aa(A.nze(new A.ms9(d,u),new A.msa(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$mqJ)
case 2:return B.ai(null,w)}})
return B.aj($async$mqJ,w)},
qfY(d){return new A.muA(d)},
ptD(d){return new H.a4(new A.nrj(d),null)},
nze(d,e,f,g,h,i){var x,w,v,u=null
if(B.U(g,C.a2,y.w).w.a.a<600){x=B.aE(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.nAb(x,i))
return E.pHS(e,g,v==null?C.aq:v,w,i)}return E.eVv(new A.nAc(d,h,e,f,i),g,i)},
qhU(d){var x=new D.e(d.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),w=B.a([d.gfK()],y.p)
return d.tU(x,d.vS(new A.mOK(d)),w)},
prg(d){var x=null,w=d.a.c,v=new D.e(w.b.b).qZ(w.ay)
w=d.a.c.b.b
return I.D(B.a([d.Ji(K.Kf,new D.e(w).i("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche"),new A.mIn(d)),Af.dZ,I.P(B.J(x,x,x,new B.a_(!0,new H.a4(new A.mIo(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),1),Af.dZ,d.Ji(K.ze,new D.e(w).i("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"),new A.mIp(d))],y.p),C.i,x,C.b,C.j,0,x,x)},
prd(d){var x,w,v,u,t,s,r,q,p=null,o=d.a.c,n=o.ay,m=o.fI(n)
o=d.a.c
x=o.b.e
w=As.vM(o)
o=d.c
o.toString
v=E.dU(o).b
o=d.c
o.toString
u=E.dU(o).a
o=d.a.c.b.b
t=new D.e(o).gob()
s=E.pbG(p,p,p,w.b,p,new D.e(o).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme"),new D.e(o).pW(m,x),160,w.a,t)
t=v.r
o=u.f
r=y.p
q=B.h(B.a([B.d(new D.e(d.a.c.b.b).i("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),p,p,p,p,p,p,p,p,p,t.v(o),p,p,p,p,p),AU.iK,B.d(new D.e(d.a.c.b.b).ap(x),p,p,p,p,p,p,p,p,p,v.b.v(u.e),p,p,p,p,p),Ae.bq,B.d(new D.e(d.a.c.b.b).pz(m,x),p,p,p,p,p,p,p,p,p,t.v(o),p,p,p,p,p)],r),C.v,p,C.b,C.j,0,C.c)
o=B.a([],r)
t=d.c
t.toString
t=B.O(t,C.z)
t=t==null?p:t.gP()
if((t==null?C.x:t).W(15)/15>=1.2)C.d.D(o,B.a([B.R(s,p,p),T.av,q],r))
else o.push(I.D(B.a([s,A6.eJ,I.P(q,1)],r),C.i,p,C.b,C.j,0,p,p))
if(d.a.c.mN(n).length!==0)C.d.D(o,B.a([W.jk,K.b3L,W.jk,A.qi7(d,n)],r))
o.push(Q.m)
t=A.mJR(d)
o.push(E.BL(!1,B.d(new D.e(d.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),K.xe,!1,p,t))
return new E.SS(B.h(o,C.k,p,C.b,C.j,0,C.c),L.b5,p)},
pra(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=a6.a.c,a4=a3.ay,a5=a3.mN(a4)
if(a5.length===0)return E.acZ(C.aq,F.b4_,a2,B.d(new D.e(a6.a.c.b.b).i("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),a2)
x=new A.mIe(a6,a4)
a3=a6.a.c.oP(a4,a7)
w=y.p
v=B.a([],w)
for(u=a6.a.c.nN(a4),t=u.length,s=y.w,r=y.b0,q=0;q<u.length;u.length===t||(0,B.A)(u),++q){p=u[q]
o=a6.c
o.toString
o=B.U(o,C.z,s)
o=o==null?a2:o.w
o=o==null?a2:o.gP()
o=(o==null?C.x:o).W(15)
n=a6.a
o=o/15>=1.2?new D.e(n.c.b.b).nM(p)+"\n"+B.aJ(x.$1(p)):new D.e(n.c.b.b).nM(p)
n=a6.c
n.toString
n=B.U(n,C.z,s)
n=n==null?a2:n.w
n=n==null?a2:n.gP()
if((n==null?C.x:n).W(15)/15>=1.2)n=a2
else{n=x.$1(p)
m=a6.c.q(r)
m=m==null?a2:m.w
if(m==null)m=$.eW0()
l=a6.c.q(r)
l=l==null?a2:l.w
if(l==null)l=$.eW0()
l=new B.K(n,a2,m.b.e.v(l.a.f),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2)
n=l}m=B.a([],w)
for(l=C.d.gaR(a5),k=new B.m8(l,new A.mI6(p));k.B();){j=l.gF().a
i=j[4]
h=a6.a.c.b.b
g=D.am(j[3],h)
h=new D.e(h).h8(j[5])
f=new D.e(a6.a.c.b.b).h8(j[1])
e=a6.a.c
d=e.b.b===G.a5?"\u060c ":" \xb7 "
e=e.bl(j[4])
a0=a6.c
a0.toString
a0=B.U(a0,C.z,s)
a0=a0==null?a2:a0.w
a0=a0==null?a2:a0.gP()
a0=(a0==null?C.x:a0).W(15)/15>=1.2?"\n"+new D.e(a6.a.c.b.b).ap(j[1]-j[5]):""
a1=a6.c
a1.toString
a1=B.U(a1,C.z,s)
a1=a1==null?a2:a1.w
a1=a1==null?a2:a1.gP()
j=(a1==null?C.x:a1).W(15)/15>=1.2?a2:new B.n(AO.pq,new B.K(new D.e(a6.a.c.b.b).ap(j[1]-j[5]),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),a2)
m.push(new E.OX(new B.K(g,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),new B.K(h+"\u2013"+f+d+e+a0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),new A.Kb(24,new A.bxd(i,a2),a2),j,a2,!1,a2))}v.push(new E.aJo(new B.K(o,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),B.h(m,C.k,a2,C.b,C.j,0,C.c),n,p,a2))}return E.pbr(v,a3,AW.e2,!0,new A.mI7(a6,a4),y.k)},
qi7(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Hours logged",j="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",i="\u8a18\u9332\u3057\u305f\u6642\u9593",h="Erfasste Stunden",g=y.k,f=J.lr(7,g)
for(x=0;x<7;++x)f[x]=B.S(B.ag(e),B.ao(e),B.aB(e)+x,0,0,0,0)
w=d.a.c.hr(e)
v=y.s
u=B.a([],v)
for(g=H.a1(f,0,g),t=J.T(g.a),g=g.b,s=new H.a2(t,g);s.B();){r=s.c
r=r>=0?new B.v(g+r,t.gF()):B.N(B.Z())
q=d.a.c.b.b
u.push(new D.e(q).gcC()[B.b_(r.b)-1]+" "+new D.e(q).ap(w[r.a]))}g=d.a.c.b.b
t=new D.e(g).i(k,j,i,h)
g=C.d.an(u,new D.e(g).i(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=f[p]
u=d.a.c.b.b
v.push(u===G.a5?G.cl[B.b_(o)-1]:new D.e(u).gcC()[B.b_(o)-1])}u=new D.e(d.a.c.b.b).i(k,j,i,h)
s=B.a([],y.e)
for(r=H.a1(w,0,y.S),q=J.T(r.a),r=r.b,n=new H.a2(q,r);n.B();){m=n.c
m=m>=0?new B.v(r+m,q.gF()):B.N(B.Z())
s.push(new P.cB(m.a,m.b/60))}u=B.a([new P.dj(u,s)],y.c)
s=new D.e(d.a.c.b.b).i(k,j,i,h)
r=d.c
r.toString
r=B.O(r,C.z)
r=r==null?l:r.gP()
return B.J(l,l,l,new B.a_(!0,E.pbv(v,new A.mP3(d),160*C.h.E((r==null?C.x:r).W(15)/15,1,1.6),s,u),l),!1,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,t,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.n,g)},
mJ1(d){var x=0,w=B.ak(y.H),v,u,t
var $async$mJ1=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:u=new B.ar(null,y.f)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.aa(A.nze(new A.mJI(u,d),new A.mJJ(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$mJ1)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.eVw(t,B.d(new D.e(d.a.c.b.b).i("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ai(null,w)}})
return B.aj($async$mJ1,w)},
mJR(d){return new A.mJZ(d)},
qhv(d){return new A.mKc(d)},
mNM(d){var x=0,w=B.ak(y.H),v
var $async$mNM=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.aa(E.eVv(new A.mOi(d),v,y.y),$async$mNM)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.e_(G.bk)}return B.ai(null,w)}})
return B.aj($async$mNM,w)},
oJQ(d,e,f,g,h,i,j){var x,w,v,u=null,t=B.d(e,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),s=d.c
s.toString
s=B.O(s,C.z)
s=s==null?u:s.gP()
s=(s==null?C.x:s).W(15)/15>=1.2?B.d(f.$1(i),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u):u
x=d.c
x.toString
x=B.O(x,C.z)
x=x==null?u:x.gP()
if((x==null?C.x:x).W(15)/15>=1.2)x=u
else{x=f.$1(i)
w=d.c
w.toString
w=E.dU(w)
v=d.c
v.toString
v=B.d(x,u,u,u,u,u,u,u,u,u,w.b.e.v(E.dU(v).a.f),u,u,u,u,u)
x=v}return E.AH(u,new A.mHF(i,d,e,h,f,g,j),!1,s,t,x)},
qhG(a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="Weekly target",d="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a0="Wochenziel",a1=a3.a.c.b,a2=a3.c
a2.toString
a2=E.dU(a2)
x=a3.a.c.aN("maya")
w=new D.e(a3.a.c.b.b).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
v=A.bDz(x)
u=B.d(x,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
t=a3.a.c.b.b
u=E.AH(new A.Kb(24,new E.Ju(v,40,g,g),g),g,!1,B.d(new D.e(t).i(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),u,g)
a2=a2.a.at
t=B.d(new D.e(t).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,B.bU(g,g,a2,g,g,g,g,g,g,g,g,g,g,g,g,g,g,!0,g,g,g,g,g,g,g,g),g,g,g,g,g)
v=y.p
t=B.a([u,E.AH(new A.Kb(24,new E.j0(F.b3S,g,a2,g,g),g),A.qhv(a3),!1,g,t,g)],v)
a2=a3.a.c.b.b
u=new D.e(a2).i("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a2=A.oJQ(a3,new D.e(a2).i("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(a2).gBy(),new A.mMd(a1),N.iP,a1.a,y.h)
s=new D.e(a3.a.c.b.b).i("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
r=a1.d
if(r==null)r=0
r=B.a([a2,A.oJQ(a3,s,new A.mMe(a3),new A.mMf(a1),Ax.z5,r,y.i),A.oJQ(a3,new D.e(a3.a.c.b.b).i("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.mMg(),new A.mMh(a1),G.ij,a1.b,y.aa)],v)
s=a3.a.c.b.b
a2=new D.e(s).i(e,d,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a0)
q=a1.e
q=B.a([new B.n(new B.L(8,8,8,8),E.pbP(new A.mMi(a3),5,60,5,new A.mMj(a1),new D.e(s).i(e,d,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a0),q/60),g)],v)
s=new D.e(a3.a.c.b.b).i("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
p=B.a([],v)
for(o=a3.a.c.b.b,o=[new B.v(new D.e(o).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),C.fD),new B.v(new D.e(o).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),C.d1)],n=0;n<2;++n){m=o[n]
l=m.b
k=a3.c
k.toString
j=R.eN()
j=A1.j4(k,new B.cM(l,!R.eN(),!1,!1,j,C.aS),!0)
k=R.eN()?"\u2318":"Ctrl"
i=l.a
h=B.oE8(i)
i=h==null?C.ahi.u(0,i):h
if(i==null)i=""
i=B.a([new E.aJr(k,g),new E.aJr(i,g)],v)
p.push(new E.OX(new B.K(m.a,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g,new B.dk(new B.h2(g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,j,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,C.n,g,g,g,g),!1,!1,g,!0,!1,new I.b6(C.w,C.b,C.f,C.i,g,C.c,g,4,i,g),g),g,!1,g))}o=a3.a.c.b.b
m=new D.e(o).i("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
o=B.a([new B.n(new B.L(6,6,6,6),I.D(B.a([F.b40,Ab.aB,I.P(B.d(new D.e(o).i("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),1)],v),C.v,g,C.b,C.j,0,g,g),g)],v)
k=new D.e(a3.a.c.b.b).i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")
v=B.a([a3.gfK()],v)
return a3.tU(k,a3.vS(new A.mMk(new A.mNB(),new A.AY(w,t,g),new A.AY(m,o,g),new A.AY(u,r,g),new A.AY(a2,q,g),new A.AY(s,p,g),a3)),v)},
ql5(d){var x=d.a.c.b.b,w=new D.e(x).i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute")
x=B.a([d.tm(K.a2B,new D.e(x).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),d.giR(),!0),new H.bZ(d.gfK(),d.at)],y.p)
return d.tU(w,d.vS(new A.n6k(d)),x)},
qkn(b4,b5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2=null,b3=b4.c
b3.toString
b3=B.O(b3,C.z)
b3=b3==null?b2:b3.gP()
x=b5>=560*((b3==null?C.x:b3).W(15)/15)
w=x?Math.floor((b5-16)/2):b5
v=b4.a.c.gnW()
b3=b4.a.c
u=b3.b.b
t=new D.e(u).i("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
b3=B.fx(v.length===0?E.AH(b2,b2,!1,b2,B.d(new D.e(u).i("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2):E.pbO(new A.n0L(b4),v,new A.n0M(b4),b3.gqn(),y.G),N.hE,b2,b2)
u=b4.a.c.b.b
s=B.d(new D.e(u).i("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
u=v.length===0?b2:new D.e(u).oT(new B.aT(v,new A.n0N(),B.aO(v).m("aT<1>")).gaf(0),v.length)
u=u==null?b2:B.d(u,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
r=y.p
s=B.a([b3,E.AH(F.fRS,new A.n0O(b4),!1,u,s,b2)],r)
q=b4.a.c.goc()
u=new D.e(b4.a.c.b.b).i("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
b3=B.a([],r)
if(q.length===0)b3.push(E.AH(b2,b2,!1,b2,B.d(new D.e(b4.a.c.b.b).i("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2))
for(p=H.a1(q,0,y._),o=J.T(p.a),p=p.b,n=new H.a2(o,p),m=y.w,l=y.O;n.B();){k=n.c
k=k>=0?new B.v(p+k,o.gF()):B.N(B.Z())
j=k.b
i=j.a
h=i[4]
g=b4.a.c.b.b
f=D.am(i[3],g)
g=new D.e(g).nA(j)
e=b4.c
e.toString
e=B.U(e,C.z,m)
e=e==null?b2:e.w
e=e==null?b2:e.gP()
if((e==null?C.x:e).W(15)/15>=1.2)e="\n"
else e=b4.a.c.b.b===G.a5?"\u060c ":" \xb7 "
b3.push(new E.OX(new B.K(f,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.K(g+e+b4.a.c.bl(i[4]),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.Kb(24,new A.bxd(h,b2),new H.ay("today-blocks-lead-"+k.a,l)),b2,b2,!1,b2))}b3.push(E.AH(F.fRM,new A.n0P(b4),!1,b2,B.d(new D.e(b4.a.c.b.b).i("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2))
d=new A.AY(u,b3,Y.ox)
a0=b4.a.c.gn3()
b3=new D.e(b4.a.c.b.b).i("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
u=B.a([],r)
if(a0.length===0)u.push(E.AH(b2,b2,!1,b2,B.d(new D.e(b4.a.c.b.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2))
for(p=a0.length,a1=0;a1<a0.length;a0.length===p||(0,B.A)(a0),++a1){a2=a0[a1]
o=b4.a.c.b.b
n=D.am(a2.b,o)
o=new D.e(o).gcC()[B.b_(a2.f)-1]
k=b4.c
k.toString
k=B.U(k,C.z,m)
k=k==null?b2:k.w
k=k==null?b2:k.gP()
if((k==null?C.x:k).W(15)/15>=1.2)k="\n"
else k=b4.a.c.b.b===G.a5?"\u060c ":" \xb7 "
u.push(new E.OX(new B.K(n,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.K(o+k+b4.a.c.bl(a2.d),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.Kb(24,F.eJq,new H.ay("today-later-lead-"+a2.a,l)),b2,new A.n0A(b4,a2),!1,b2))}a3=new A.AY(b3,u,Y.oy)
b3=new D.e(b4.a.c.b.b).i("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
u=B.a([],r)
for(a1=0;a1<5;++a1){a4=G.aY[a1]
p=a4.a
o=a4.b
n=A.bDz(D.am(o,b4.a.c.b.b))
m=b4.a.c
o=D.am(o,m.b.b)
a5=m.fd(p)
A:{if(a5!=null){m=b4.a.c.b.b
m=D.am(a5.b,m)
break A}m=new D.e(b4.a.c.b.b).i("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}u.push(new E.OX(new B.K(o,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.K(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.Kb(40,new E.Ju(n,40,b2,new H.ay("today-team-lead-"+p,l)),b2),b2,b2,!1,b2))}p=b4.c
p.toString
p=B.O(p,C.z)
p=p==null?b2:p.gP()
p=(p==null?C.x:p).W(1)
o=b4.a.c.i6(G.ej)
a6=new M.fl(new A.n0B(b4,p>=1.6),b4.a.c.a.f.$0(),o,b2,y.I)
o=b4.c
o.toString
a7=E.dU(o).b
o=b4.c
o.toString
a8=E.dU(o).a
o=b4.a.c.b.b
p=$.cK()
n=new D.e(o).gcC()[B.b_(p)-1]
m=o===G.a5?"\u060c ":" \xb7 "
p=B.d(n+m+new D.e(o).fz(p),b2,b2,b2,b2,b2,b2,b2,b2,b2,a7.r.v(a8.f),b2,b2,b2,b2,b2)
o=new D.e(b4.a.c.b.b).i("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
n=x?a7.a:a7.b
a9=B.h(B.a([p,Ae.bq,B.J(b2,b2,b2,B.d(o,b2,b2,b2,b2,b2,b2,b2,b2,b2,n.v(a8.e),b2,b2,b2,b2,b2),!1,b2,b2,b2,b2,b2,!1,b2,!1,b2,b2,!0,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,C.n,b2)],r),C.v,b2,C.b,C.j,0,C.c)
b0=new H.bZ(A.qk9(b4,w),b4.z)
b1=new H.bZ(A.qkw(b4,w),b4.as)
if(!x)return B.h(B.a([a9,Q.m,b0,Q.m,b1,O.b0,B.fx(new H.bZ(new A.AY(t,s,A5.lf),b4.Q),b2,b2,b2),O.b0,d,O.b0,new A.AY(b3,u,Y.lJ),O.b0,a6,O.b0,a3],r),C.k,b2,C.b,C.j,0,C.c)
p=new A.n0R(w)
b3=B.a([a9,O.b0,p.$2(b0,b1),A3.na,p.$2(new A.a_O(t,b2),new A.a_O(b3,b2))],r)
t=b4.Q
if(v.length!==0)b3.push(new X.hk(B.a([new H.bZ(E.bk3(s,b2,A5.lf),t),E.bk3(u,b2,Y.lJ)],r),0,16,b2))
else b3.push(p.$3$level(new H.bZ(E.bk3(s,b2,A5.lf),t),E.bk3(u,b2,Y.lJ),!1))
b3.push(A3.na)
b3.push(I.D(B.a([new B.u(w,b2,B.h(B.a([d,A3.na,a3],r),C.k,b2,C.b,C.j,0,C.c),b2),A6.eJ,new B.u(w,b2,a6,b2)],r),C.v,b2,C.b,C.j,0,b2,b2))
return new B.a6(C.L,b2,b2,new B.u(w*2+16,b2,B.h(b3,C.k,b2,C.b,C.j,0,C.c),b2),b2)},
qk9(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.ax.a[8],j=l.fd("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gji()
v=B.aO(w).m("aT<1>")
u=B.aL(new B.aT(w,new A.mYU(k),v),v.m("b2.E"))
w=d.c
w.toString
t=E.dU(w).a
w=d.c
w.toString
s=E.dU(w).b
r=B.hw(d.a.c.ax.a[0])
w=new A.mYG(d,k,s,x,t)
if(x){v=d.a.c.bl(j.d)
q=d.c
q.toString
q=B.O(q,C.z)
q=q==null?m:q.gP()
if((q==null?C.x:q).W(15)/15>=1.2)q="\n"
else q=d.a.c.b.b===G.a5?"\u060c ":" \xb7 "
p=v+q+new D.e(d.a.c.b.b).p6(k.a)}else{if(r!=null){v=r.a
v=v[1]===G.lK&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
v=new D.e(v.b.b).le(r,v.aN(r.a[3]))
p=v}else{v=u.length===0?new D.e(d.a.c.b.b).i("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."):m
p=v}}v=d.a
v=x?new D.e(v.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(v.c.b.b).i("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
q=s.r
v=B.d(v,AQ.mG,m,m,m,m,m,m,m,m,q.za(x?t.Q:t.f,0.8),m,m,m,m,m)
o=d.a
if(x){o=o.c.b.b
o=D.am(j.b,o)}else o=new D.e(o.c.b.b).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
n=y.p
o=B.a([v,A2.eK,B.d(o,N.jK,m,m,m,m,m,m,m,m,s.d.v(t.e),m,m,m,m,m)],n)
if(p!=null)o.push(B.d(p,m,m,m,m,m,m,m,m,m,q.v(t.f),m,m,m,m,m))
if(x){v=d.a.c.i6(G.ej)
o.push(new M.fl(new A.mYV(d,s,t),d.a.c.a.f.$0(),v,m,y.I))}v=B.h(o,C.k,m,C.b,C.j,0,C.c)
q=d.a
if(l)l=w.$1(q.c.a.f.$0())
else{l=q.c.i6(C.eq)
l=new M.fl(new A.mYW(w),d.a.c.a.f.$0(),l,m,y.I)}return new H.a4(new A.mYX(x,d,u,new A.mZP(d,u,x),e,new E.SS(B.h(B.a([v,new B.n(AM.ed,l,m)],n),C.k,m,C.cv,C.j,0,C.c),L.b5,AP.mb)),N.jp)},
qkw(d,e){var x,w,v,u=$.cK(),t=B.S(B.ag(u),B.ao(u),B.aB(u)+(1-B.b_(u)),0,0,0,0),s=d.a.c.fI(t),r=d.a.c.hr(t)
u=d.a.c
x=new D.e(u.b.b).cF(u.gji().length)
w=new D.e(d.a.c.b.b).ap(s)
v=Math.floor((e-8)/2)
u=d.a.c.b.b
return new H.a4(new A.n1I(e,d,new A.cqm(new D.e(u).i("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),x,new A.n1J(d),A7.vY),new A.cqm(new D.e(u).i("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),w,new A.n1K(d),A7.vZ),v,new A.eLX(new D.e(u),r,null)),null)},
qjK(d,e){var x,w,v,u,t,s,r,q=null,p=d.a.c,o=p.ax.a[8]
o=o==null?q:o.b
x=e.a
w=D.am(e.b,p.b.b)
p=y.O
v=e.y
if(v){u=d.c
u.toString
u=B.bU(q,q,E.dU(u).a.f,q,C.l8,q,q,q,q,q,q,q,q,q,q,q,q,!0,q,q,q,q,q,q,q,q)}else u=q
u=B.d(w,q,q,q,q,q,q,q,q,q,u,q,q,q,q,q)
t=B.d(d.a.c.bl(e.d),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
s=B.cG(E.bk0(!1,q,new A.mXr(),q,!1,v),!0,q)
if(o===x){o=new D.e(d.a.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")
r=d.c
r.toString
o=B.J(q,q,q,new E.j0(F.eJ_,q,E.dU(r).a.Q,q,AS.le),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,o,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.n,q)}else o=q
return new B.cL(B.J(q,q,v,E.AH(new A.Kb(24,new B.a_(!0,new B.fm(!0,s,q),q),new H.ay("today-plan-lead-"+x,p)),new A.mXs(d,e),!1,t,u,o),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.n,q),new H.ay("plan-"+x,p))},
bDz(d){var x=y.bw
x=B.Et(new B.aT(B.a(d.split(" "),y.s),new A.nva(),x),2,x.m("b2.E"))
return B.uS(x,new A.nuT(),B.as(x).m("b2.E"),y.N).ku(0)},
ool(d){var x=0,w=B.ak(y.l),v
var $async$ool=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:x=3
return B.aa(AN.ww(B.bO(["packages/polariscope_ui/Archivo",B.a(["packages/polariscope_ui/assets/fonts/Archivo.ttf"],y.s)],y.N,y.a)),$async$ool)
case 3:v=new A.c3J(d,null)
x=1
break
case 1:return B.ai(v,w)}})
return B.aj($async$ool,w)},
cdV:function cdV(d,e,f){this.c=d
this.d=e
this.a=f},
cec:function cec(){var _=this
_.e=_.d=$
_.c=_.a=null},
jh3:function jh3(){},
jh4:function jh4(d){this.a=d},
jj6:function jj6(d){this.a=d},
jj7:function jj7(d){this.a=d},
jhO:function jhO(d,e){this.a=d
this.b=e},
jhP:function jhP(d,e,f){this.a=d
this.b=e
this.c=f},
jgq:function jgq(d,e){this.a=d
this.b=e},
jgr:function jgr(d,e,f){this.a=d
this.b=e
this.c=f},
jfI:function jfI(d,e){this.a=d
this.b=e},
jir:function jir(d,e,f){this.a=d
this.b=e
this.c=f},
ji3:function ji3(d,e){this.a=d
this.b=e},
jom:function jom(d,e){this.a=d
this.b=e},
jnI:function jnI(d,e,f){this.a=d
this.b=e
this.c=f},
jms:function jms(d,e){this.a=d
this.b=e},
jmt:function jmt(d,e){this.a=d
this.b=e},
jmC:function jmC(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
jjd:function jjd(d,e){this.a=d
this.b=e},
jje:function jje(d,e){this.a=d
this.b=e},
jmu:function jmu(d,e){this.a=d
this.b=e},
jmD:function jmD(d,e){this.a=d
this.b=e},
jmv:function jmv(d,e){this.a=d
this.b=e},
jmx:function jmx(d,e){this.a=d
this.b=e},
jmy:function jmy(d,e){this.a=d
this.b=e},
jmz:function jmz(d,e){this.a=d
this.b=e},
jmA:function jmA(d,e){this.a=d
this.b=e},
jmB:function jmB(d){this.a=d},
jmF:function jmF(d){this.a=d},
jmE:function jmE(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
jjK:function jjK(d,e){this.a=d
this.b=e},
jjc:function jjc(d){this.a=d},
dSh:function dSh(d,e){this.c=d
this.a=e},
cfr:function cfr(d,e,f){this.c=d
this.d=e
this.a=f},
b6f:function b6f(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
eLg:function eLg(){this.d=$
this.c=this.a=null},
ndN:function ndN(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
nev:function nev(d,e,f){this.a=d
this.b=e
this.c=f},
neR:function neR(d){this.a=d},
ndF:function ndF(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
ncf:function ncf(d,e){this.a=d
this.b=e},
ncg:function ncg(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
nch:function nch(d,e){this.a=d
this.b=e},
ciD:function ciD(d,e){this.c=d
this.a=e},
kP8:function kP8(d){this.a=d},
kPP:function kPP(d){this.a=d},
kP_:function kP_(d){this.a=d},
kOC:function kOC(d){this.a=d},
kOf:function kOf(d){this.a=d},
kMJ:function kMJ(d){this.a=d},
kMI:function kMI(d,e){this.a=d
this.b=e},
kMG:function kMG(){},
kMF:function kMF(d,e){this.a=d
this.b=e},
kMH:function kMH(d){this.a=d},
kLZ:function kLZ(d){this.a=d},
kHG:function kHG(d,e){this.a=d
this.b=e},
kHh:function kHh(d,e){this.a=d
this.b=e},
kGC:function kGC(d){this.a=d},
kGD:function kGD(d,e){this.a=d
this.b=e},
kGt:function kGt(d,e){this.a=d
this.b=e},
kKr:function kKr(d,e,f){this.a=d
this.b=e
this.c=f},
kKD:function kKD(){},
kIV:function kIV(d,e){this.a=d
this.b=e},
kIY:function kIY(d){this.a=d},
kIW:function kIW(d){this.a=d},
kIX:function kIX(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
kHN:function kHN(d,e){this.a=d
this.b=e},
kHO:function kHO(d){this.a=d},
kHP:function kHP(d,e){this.a=d
this.b=e},
kLv:function kLv(d){this.a=d},
kLa:function kLa(d){this.a=d},
llF:function llF(d){this.a=d},
llv:function llv(d){this.a=d},
llw:function llw(d){this.a=d},
mD3:function mD3(d){this.a=d},
mCV:function mCV(d){this.a=d},
mCe:function mCe(d){this.a=d},
mC_:function mC_(d){this.a=d},
mBL:function mBL(d){this.a=d},
mAD:function mAD(d){this.a=d},
mAC:function mAC(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
mAA:function mAA(){},
mBI:function mBI(d,e){this.a=d
this.b=e},
mAm:function mAm(d,e){this.a=d
this.b=e},
mAB:function mAB(d){this.a=d},
muW:function muW(d){this.a=d},
mwB:function mwB(){},
mur:function mur(d){this.a=d},
mv6:function mv6(d){this.a=d},
myE:function myE(d){this.a=d},
mxo:function mxo(d){this.a=d},
myF:function myF(d){this.a=d},
myG:function myG(d){this.a=d},
mxn:function mxn(){},
myH:function myH(d,e){this.a=d
this.b=e},
mxm:function mxm(d){this.a=d},
myI:function myI(d,e){this.a=d
this.b=e},
mxl:function mxl(d){this.a=d},
myJ:function myJ(d,e){this.a=d
this.b=e},
mxk:function mxk(d){this.a=d},
mzS:function mzS(){},
myK:function myK(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
mxj:function mxj(d){this.a=d},
myL:function myL(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
mxi:function mxi(d,e){this.a=d
this.b=e},
mlq:function mlq(){},
mlr:function mlr(d,e){this.a=d
this.b=e},
mls:function mls(d,e,f){this.a=d
this.b=e
this.c=f},
mkE:function mkE(d,e,f){this.a=d
this.b=e
this.c=f},
mlt:function mlt(d,e){this.a=d
this.b=e},
mmm:function mmm(d){this.a=d},
mmn:function mmn(){},
mmo:function mmo(d,e,f){this.a=d
this.b=e
this.c=f},
mm5:function mm5(d,e,f){this.a=d
this.b=e
this.c=f},
mmp:function mmp(d,e){this.a=d
this.b=e},
mmq:function mmq(d,e){this.a=d
this.b=e},
mwM:function mwM(d){this.a=d},
mwk:function mwk(d,e){this.a=d
this.b=e},
mw8:function mw8(d,e){this.a=d
this.b=e},
mvZ:function mvZ(d){this.a=d},
mvA:function mvA(d,e){this.a=d
this.b=e},
mw_:function mw_(d,e,f){this.a=d
this.b=e
this.c=f},
mAb:function mAb(d){this.a=d},
mAc:function mAc(){},
mth:function mth(d,e){this.a=d
this.b=e},
mt8:function mt8(d){this.a=d},
mt9:function mt9(d){this.a=d},
msz:function msz(d){this.a=d},
mq0:function mq0(d){this.a=d},
moC:function moC(d){this.a=d},
mq1:function mq1(d){this.a=d},
moB:function moB(d){this.a=d},
mq2:function mq2(d){this.a=d},
moA:function moA(d){this.a=d},
mq4:function mq4(d){this.a=d},
moz:function moz(d){this.a=d},
mq5:function mq5(d){this.a=d},
moy:function moy(d){this.a=d},
mq6:function mq6(d){this.a=d},
mox:function mox(d){this.a=d},
mq7:function mq7(d){this.a=d},
mow:function mow(d){this.a=d},
muA:function muA(d){this.a=d},
msa:function msa(d,e){this.a=d
this.b=e},
mrQ:function mrQ(d,e){this.a=d
this.b=e},
mrh:function mrh(d,e){this.a=d
this.b=e},
mqU:function mqU(d,e){this.a=d
this.b=e},
ms9:function ms9(d,e){this.a=d
this.b=e},
mrR:function mrR(d,e){this.a=d
this.b=e},
mrS:function mrS(d,e,f){this.a=d
this.b=e
this.c=f},
mri:function mri(d){this.a=d},
nrj:function nrj(d){this.a=d},
cvK:function cvK(d,e,f){this.c=d
this.d=e
this.a=f},
brS:function brS(d,e,f){this.c=d
this.e=e
this.a=f},
nAb:function nAb(d,e){this.a=d
this.b=e},
nAc:function nAc(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
nzE:function nzE(d,e){this.a=d
this.b=e},
nzF:function nzF(d){this.a=d},
mOK:function mOK(d){this.a=d},
mOA:function mOA(d){this.a=d},
mOB:function mOB(d,e,f){this.a=d
this.b=e
this.c=f},
mIn:function mIn(d){this.a=d},
mIo:function mIo(d,e){this.a=d
this.b=e},
mIp:function mIp(d){this.a=d},
mIe:function mIe(d,e){this.a=d
this.b=e},
mI7:function mI7(d,e){this.a=d
this.b=e},
mI6:function mI6(d){this.a=d},
mP3:function mP3(d){this.a=d},
mJZ:function mJZ(d){this.a=d},
mJJ:function mJJ(d,e){this.a=d
this.b=e},
mJI:function mJI(d,e){this.a=d
this.b=e},
mJf:function mJf(d,e){this.a=d
this.b=e},
mKc:function mKc(d){this.a=d},
mOi:function mOi(d){this.a=d},
mO9:function mO9(d){this.a=d},
mOa:function mOa(d){this.a=d},
mHF:function mHF(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
mHw:function mHw(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
mHi:function mHi(d,e){this.a=d
this.b=e},
mHv:function mHv(d,e,f){this.a=d
this.b=e
this.c=f},
mHj:function mHj(d,e){this.a=d
this.b=e},
mMd:function mMd(d){this.a=d},
mKr:function mKr(d,e){this.a=d
this.b=e},
mMe:function mMe(d){this.a=d},
mMf:function mMf(d){this.a=d},
mKq:function mKq(d,e){this.a=d
this.b=e},
mMg:function mMg(){},
mMh:function mMh(d){this.a=d},
mLr:function mLr(d,e){this.a=d
this.b=e},
mMi:function mMi(d){this.a=d},
mMj:function mMj(d){this.a=d},
mLq:function mLq(d,e){this.a=d
this.b=e},
mNB:function mNB(){},
mMk:function mMk(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
b4e:function b4e(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
cow:function cow(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
kyN:function kyN(d){this.a=d},
kyE:function kyE(d,e){this.a=d
this.b=e},
b2F:function b2F(d,e){this.c=d
this.a=e},
cet:function cet(){this.d=$
this.c=this.a=null},
jrn:function jrn(d){this.a=d},
jrg:function jrg(d){this.a=d},
jqM:function jqM(d,e){this.a=d
this.b=e},
jrh:function jrh(d){this.a=d},
jqL:function jqL(d,e){this.a=d
this.b=e},
jri:function jri(d){this.a=d},
jqK:function jqK(d,e){this.a=d
this.b=e},
n6k:function n6k(d){this.a=d},
n5I:function n5I(d,e){this.a=d
this.b=e},
n0M:function n0M(d){this.a=d},
n0L:function n0L(d){this.a=d},
n0N:function n0N(){},
n0O:function n0O(d){this.a=d},
n0P:function n0P(d){this.a=d},
n0A:function n0A(d,e){this.a=d
this.b=e},
n0B:function n0B(d,e){this.a=d
this.b=e},
n0R:function n0R(d){this.a=d},
mYU:function mYU(d){this.a=d},
mZP:function mZP(d,e,f){this.a=d
this.b=e
this.c=f},
n_q:function n_q(d,e){this.a=d
this.b=e},
mYG:function mYG(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mYV:function mYV(d,e,f){this.a=d
this.b=e
this.c=f},
mYW:function mYW(d){this.a=d},
mYX:function mYX(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
n1J:function n1J(d){this.a=d},
n1K:function n1K(d){this.a=d},
n1I:function n1I(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
mXs:function mXs(d,e){this.a=d
this.b=e},
mXr:function mXr(){},
cqm:function cqm(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
eLX:function eLX(d,e,f){this.c=d
this.d=e
this.a=f},
ngL:function ngL(){},
ngM:function ngM(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
ngF:function ngF(d,e,f){this.a=d
this.b=e
this.c=f},
dJI:function dJI(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
j6R:function j6R(d,e){this.a=d
this.b=e},
bCZ:function bCZ(d,e,f,g,h,i,j){var _=this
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
nn3:function nn3(){},
nmM:function nmM(d){this.a=d},
nmx:function nmx(d){this.a=d},
nmy:function nmy(d){this.a=d},
nlL:function nlL(d){this.a=d},
nnK:function nnK(d,e){this.a=d
this.b=e},
nnW:function nnW(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
njP:function njP(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
nln:function nln(d){this.a=d},
nk3:function nk3(d){this.a=d},
nk5:function nk5(d){this.a=d},
nk4:function nk4(d){this.a=d},
nva:function nva(){},
nuT:function nuT(){},
a_O:function a_O(d,e){this.c=d
this.a=e},
AY:function AY(d,e,f){this.c=d
this.d=e
this.a=f},
Kb:function Kb(d,e,f){this.c=d
this.d=e
this.a=f},
bxd:function bxd(d,e){this.c=d
this.a=e},
kFW:function kFW(d){this.a=d},
c3J:function c3J(d,e){this.c=d
this.a=e},
ezR:function ezR(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
lWk:function lWk(d){this.a=d},
lWj:function lWj(d,e){this.a=d
this.b=e},
lWi:function lWi(d){this.a=d},
lWh:function lWh(d){this.a=d},
cD7:function cD7(d,e){this.c=d
this.a=e},
oFB(d,e,f,g,h,i){return new E.acY(g,i,d,h,!0,e,f,null)}},F,E,K,A_,AG,A0,Aa,AH,AI,AJ,AK,A1,R,G,M,Q,N,T,Ab,AL,AM,Ac,Ad,O,Ae,Af,AN,AO,Ag,Ah,X,AP,AQ,Ai,AR,AS,AT,Aj,A4,Ak,AU,A5,AV,AW,Al,AX,Am,AY,AZ,B_,An,B0,B1,Ao,V,Ap,B2,B3,Aq,Ar,As,At,B4,Au,P,S,B5,U,I,L,B6,A6,B7,Av,B8,B9,A2,Ba
J=c[1]
B=c[0]
C=c[2]
A7=c[1015]
Y=c[1014]
A8=c[234]
Aw=c[185]
Ax=c[1018]
Ay=c[191]
H=c[389]
Az=c[1029]
A9=c[188]
AA=c[745]
A3=c[701]
AB=c[423]
AC=c[398]
Z=c[388]
AD=c[126]
W=c[700]
D=c[261]
AE=c[1149]
AF=c[869]
A=a.updateHolder(c[53],A)
F=c[1161]
E=c[83]
K=c[892]
A_=c[372]
AG=c[203]
A0=c[252]
Aa=c[942]
AH=c[268]
AI=c[380]
AJ=c[208]
AK=c[947]
A1=c[288]
R=c[207]
G=c[939]
M=c[256]
Q=c[427]
N=c[950]
T=c[412]
Ab=c[469]
AL=c[243]
AM=c[900]
Ac=c[473]
Ad=c[600]
O=c[413]
Ae=c[513]
Af=c[568]
AN=c[359]
AO=c[1008]
Ag=c[235]
Ah=c[196]
X=c[225]
AP=c[986]
AQ=c[984]
Ai=c[985]
AR=c[641]
AS=c[958]
AT=c[355]
Aj=c[351]
A4=c[399]
Ak=c[233]
AU=c[613]
A5=c[956]
AV=c[1016]
AW=c[980]
Al=c[327]
AX=c[280]
Am=c[553]
AY=c[204]
AZ=c[168]
B_=c[242]
An=c[347]
B0=c[667]
B1=c[244]
Ao=c[241]
V=c[240]
Ap=c[953]
B2=c[612]
B3=c[1143]
Aq=c[305]
Ar=c[259]
As=c[251]
At=c[378]
B4=c[941]
Au=c[584]
P=c[363]
S=c[392]
B5=c[354]
U=c[406]
I=c[386]
L=c[403]
B6=c[176]
A6=c[548]
B7=c[1001]
Av=c[291]
B8=c[994]
B9=c[996]
A2=c[751]
Ba=c[1056]
A.cdV.prototype={
p(){return new A.cec()}}
A.cec.prototype={
gey(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.am(x.ch.c.b,w)
v=this.d=new I.cv(new B.dQ(w,C.cT,C.bK),$.a5())}return v},
gjh(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.am(x.ch.c.c,w)
v=this.e=new I.cv(new B.dQ(w,C.cT,C.bK),$.a5())}return v},
l(){var x=this.gey(),w=$.a5()
x.k1$=w
x.id$=0
x=this.gjh()
x.k1$=w
x.id$=0
this.R()},
cH7(){var x=this,w=null,v=x.a
if(v.c.a.c.oy(v.d).length===0)return E.acZ(C.aq,F.eJu,w,B.d(new D.e(x.a.c.a.c.b.b).i("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w)
v=x.a
return new A0.th(v.c.a.c,v.d,new A.jh3(),new A.jh4(x),new B.a71(20,4,12),w)},
cHc(){return new B_.tp(new A.jj6(this),new A.jj7(this),null)},
ce(){var x=0,w=B.ak(y.H),v=this
var $async$ce=B.al(function(d,e){if(d===1)return B.ah(e,w)
for(;;)switch(x){case 0:x=2
return B.aa(v.a.c.bP(),$async$ce)
case 2:if(e&&v.c!=null)v.a.c.a.c.ef(null)
return B.ai(null,w)}})
return B.aj($async$ce,w)},
dt(d){return this.daD(d)},
l4(){return this.dt(null)},
daD(d){var x=0,w=B.ak(y.H),v,u=this,t
var $async$dt=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:x=3
return B.aa(u.a.c.bP(),$async$dt)
case 3:if(!f||u.c==null){x=1
break}t=u.a
if(d==null)t.c.a.c.e_(G.eR)
else t.c.a.c.q6(d)
case 1:return B.ai(v,w)}})
return B.aj($async$dt,w)},
cH8(d,e){var x,w,v=this,u=null,t=B.a([],y.p),s=d.r,r=v.a,q=d.c
if(s==null){s=D.am(q,r.c.a.c.b.b)
r=D.mc(q.a[0])===G.ei?F.b3M:F.b3N
x=v.c
x.toString
t.push(E.oFw(1.3333333333333333,B.R(new E.j0(r,20,E.dU(x).a.f,u,u),u,u),s))}else{r=D.am(q,r.c.a.c.b.b)
t.push(E.oFw(1.3333333333333333,AT.w4(C.I,u,!1,Ac.iZ,u,!1,u,s,u,u),r))}s=d.w
r=s<1
if(r)t.push(F.eJU)
x=v.a.c.a.c.b.b
q=B.d(D.am(q,x),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
if(r)s=new D.e(x).qw(s)
else{s=new D.e(x).jM(d.d)
x=v.a.c.a.c
w=x.b.b===G.a5?"\u060c ":" \xb7 "
x=s+w+x.aN(d.e)
s=x}s=B.d(s,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=r?E.Jx(!0,K.a2E,new A.jhO(v,d),u,new D.e(v.a.c.a.c.b.b).i("Cancel upload","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0641\u0639","\u30a2\u30c3\u30d7\u30ed\u30fc\u30c9\u3092\u4e2d\u6b62","Hochladen abbrechen"),!0):u
r=r?u:new A.jhP(v,e,d)
return E.AH(new B.a_(!0,new B.u(48,u,new B.ab(C.I,u,C.Y,C.l,t,u),u),u),r,!1,s,q,x)},
cH6(d,e){var x,w,v,u,t,s=this,r=null,q=s.a.c.a.c.pb(d.a),p=B.a([],y.J)
for(x=q.length,w=0;w<q.length;q.length===x||(0,B.A)(q),++w){v=q[w]
if(!(v.w<1))p.push(v)}x=y.p
u=B.a([new M.qC(new A.jgq(s,d),new A.jgr(s,e,d),r)],x)
if(q.length!==0){x=B.a([],x)
for(t=q.length,w=0;w<q.length;q.length===t||(0,B.A)(q),++w)x.push(s.cH8(q[w],p))
u.push(E.bk3(x,r,r))}return B.h(u,C.k,r,C.b,C.j,8,C.c)},
cHb(d,e){var x=this.c
x.toString
return E.eVv(new A.jir(this,d,e),x,y.H)},
cHa(d){var x,w,v=this,u=null,t=v.a.c.a.c.jT(d.a)
if(t==null||v.c==null)return
x=v.a.c.ger()
w=v.c
w.toString
x=$.aC.CW$.x.u(0,x.c)
if(x==null)x=w
w=v.a.c.a.c.b.b
E.eVw(x,B.d(new D.e(w).po(D.am(d.c,w)),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(new D.e(v.a.c.a.c.b.b).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.ji3(v,t))},
h(d){return new B.aX(new A.jom(this,d),null,this.a.c.a.c,null)}}
A.dSh.prototype={
h(d){var x=null,w=E.dU(d).a
return new B5.oM(x,new B.af(new B.at(w.b,x,new B.cj(new B.aD(w.w,1,C.P,-1),C.q,C.q,C.q),x,x,x,x,C.W),C.S,new B.n(new B.L(0,8,0,8+Math.ceil(B.U(d,C.b_,y.w).w.r.d)),this.c,x),x),x)}}
A.cfr.prototype={
h(d){return E.Ym(this.d,!0,null,null,null,this.c)}}
A.b6f.prototype={
p(){return new A.eLg()},
kg(d){return this.f.$1(d)}}
A.eLg.prototype={
ge0(){var x=this.d
return x===$?this.d=An.n1(this.a.e):x},
l(){var x=this.ge0(),w=x.c
w.k1$=$.a5()
w.id$=0
x.cs()
this.R()},
bjm(d){var x,w,v,u,t,s,r=null,q=this.c
q.toString
x=E.dU(q)
q=this.a.c.b.b
w=d.c
v=D.am(w,q)
w=D.mc(w.a[0])===G.ei?F.b3M:F.b3N
u=x.a.f
t=M.vX(d)
s=q===G.a5?"\u060c ":" \xb7 "
return B.J(r,r,r,new B1.rU(d,B.R(B.h(B.a([new E.j0(w,40,u,r,r),B.d(t+s+new D.e(q).i("No preview","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0639\u0627\u064a\u0646\u0629","\u30d7\u30ec\u30d3\u30e5\u30fc\u306a\u3057","Keine Vorschau"),r,r,r,r,r,r,r,r,r,x.b.r.v(u),r,r,r,r,r)],y.p),C.i,r,C.b,C.f,8,C.c),r,r),Ac.id,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,d.r!=null,r,r,r,r,r,v,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.n,r)},
h(d){var x,w,v,u=this,t=u.a,s=t.c,r=s.b.b,q=t.d
t=y.w
x=B.U(d,C.a2,t).w.a.a<600
w=x?Ao.nI(d,360,96,720):Math.max(Ao.nI(d,360,96,720),Math.min(480,B.U(d,C.a2,t).w.a.a-96))
v=E.dU(d)
t=u.ge0()
return new V.uk(t,u.a.d.length,new B.aX(new A.ndN(u,q,new D.e(r),x,w,v,s,d),null,t,null),null)}}
A.ciD.prototype={
h(d){return new B.a_(!0,new B.fm(!0,At.pc(this.c,Ba.Cl),null),null)}}
A.cvK.prototype={
h(d){var x=null
if(!this.c)return this.d
return new B.af(new B.at(x,x,new B.j6(C.q,C.q,new B.aD(E.dU(d).a.w,1,C.P,-1),C.q),x,x,x,x,C.W),C.cJ,this.d,x)}}
A.brS.prototype={
h(d){return new B.n(new B.L(0,this.c?0:6,0,0),new E.SS(this.e,Au.b4,null),null)}}
A.b4e.prototype={
p(){return new A.cow(this.$ti.m("cow<1>"))}}
A.cow.prototype={
h(d){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c,m=y.p,l=B.a([],m)
for(x=p.$ti,w=H.a1(p.a.d,0,x.c),v=J.T(w.a),w=w.b,u=new H.a2(v,w),x=x.m("Yo<1>");u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.N(B.Z())
s=t.b
r=B.a([],m)
if(t.a>0)r.push(A2.eK)
q=p.d
if(q===$)q=p.d=p.a.f
r.push(new E.Yo(s,q,new A.kyN(p),o,new B.K(p.a.e.$1(s),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,x))
C.d.D(l,r)}return B.J(o,o,o,B.h(l,C.v,o,C.b,C.f,0,C.c),!0,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.n,o)}}
A.b2F.prototype={
p(){return new A.cet()}}
A.cet.prototype={
gcj(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.ay
w=$.cK()
v=M.uH(x.j(0,B.S(B.ag(w),B.ao(w),B.aB(w)+(1-B.b_(w)),0,0,0,0))?w:u.a.c.ay)
u.d!==$&&B.aF()
u.d=v
t=v}return t},
l(){var x=this.gcj()
x.k1$=$.a5()
x.id$=0
this.R()},
h(d){return new B.aX(new A.jrn(this),null,this.gcj(),null)}}
A.cqm.prototype={
h(d){var x=null,w=E.dU(d),v=w.a,u=this.c,t=this.d,s=w.b,r=B.d(u,x,x,2,x,x,x,x,x,x,s.r.v(v.f),x,x,x,x,x)
return new E.SS(B.J(x,x,x,E.AH(x,this.e,!1,B.d(t,x,x,2,x,x,x,x,x,x,s.b.v(v.e),x,x,x,x,x),r,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,u+", "+t,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),Au.b4,x)}}
A.eLX.prototype={
h(d){var x=null,w=E.dU(d),v=w.a,u=$.cK(),t=B.S(B.ag(u),B.ao(u),B.aB(u)+(1-B.b_(u)),0,0,0,0),s=C.p.cl(C.d.aT(this.d,480,new A.ngL())+479,480)*480,r=w.b.r
return new E.SS(B.h(B.a([B.d(this.c.ap(s),x,x,x,x,x,x,x,x,x,r.v(v.f),x,x,x,x,x),A2.eK,I.P(new H.a4(new A.ngM(this,t,r,s,v),x),1)],y.p),C.k,x,C.b,C.j,0,C.c),AA.nR,Aa.jL)}}
A.dJI.prototype={
h(d){return new H.a4(new A.j6R(this,E.dU(d).a),null)}}
A.bCZ.prototype={
ger(){var x=this.d
return x===$?this.d=AG.BH(new A.nn3()):x},
ghW(){var x,w=this,v=w.w
if(v===$){x=AJ.AI(w.a.c,AK.q0)
w.w!==$&&B.aF()
w.w=x
v=x}return v},
gfp(){var x=this.x
return x===$?this.x=M.vr(this.a.c):x},
l(){var x=this,w=x.e,v=$.a5()
w.k1$=v
w.id$=0
x.ghW().l()
w=x.gfp()
w.k1$=v
w.id$=0
x.R()},
bP(){var x=0,w=B.ak(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$bP=B.al(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.ch
if((p==null?null:p.ghN())!==!0){v=!0
x=1
break}if(r.y){v=!1
x=1
break}r.y=!0
u=3
p=r.c
p.toString
x=6
return B.aa(E.eVv(new A.nmM(r),p,y.y),$async$bP)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jO()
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
case 5:case 1:return B.ai(v,w)
case 2:return B.ah(t.at(-1),w)}})
return B.aj($async$bP,w)},
bo(d){return this.bBI(d)},
bBI(d){var x=0,w=B.ak(y.H),v,u=this,t
var $async$bo=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:x=3
return B.aa(u.bP(),$async$bo)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.ch!=null?4:5
break
case 4:t.ef(null)
x=6
return B.aa($.aC.gpm(),$async$bo)
case 6:case 5:if(u.c!=null)u.a.c.e_(d)
case 1:return B.ai(v,w)}})
return B.aj($async$bo,w)},
eo(){var x=0,w=B.ak(y.H),v=this,u
var $async$eo=B.al(function(d,e){if(d===1)return B.ah(e,w)
for(;;)switch(x){case 0:x=2
return B.aa(v.bo(G.bk),$async$eo)
case 2:if(v.c!=null&&v.a.c.r===G.bk){u=v.a.c
u.e_(G.bk)
u.dx=0
u.O()}return B.ai(null,w)}})
return B.aj($async$eo,w)},
d2(d){return this.d6l(d)},
d6l(d){var x=0,w=B.ak(y.H),v=this,u,t
var $async$d2=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:u=v.a.c.ch
u=u==null?null:u.c.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.aa(v.bP(),$async$d2)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.ef(d)
return B.ai(null,w)}})
return B.aj($async$d2,w)},
hB(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.y)if(v.r===G.cw){v=v.ch
v=(v==null?w:v.ghN())===!0&&x.a.c.jO()}else v=u
else v=u
else v=u
if(v){AL.xd()
v=x.ger()
u=x.c
u.toString
v=$.aC.CW$.x.u(0,v.c)
if(v==null)v=u
E.eVw(v,B.d(new D.e(x.a.c.b.b).i("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
iK(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.y)return
x=q.c
x.toString
o=new D.e(o.b.b).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.B)
for(v=0;v<5;++v){u=G.bJ[v]
t=new D.e(q.a.c.b.b)
s=u.a
w.push(new E.Jv([t.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),t.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],new A.nnK(q,u),new E.j0(F.aR2[s],p,p,p,p),p,C.am,p))}w.push(new E.Jv(new D.e(q.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.mJR(q),K.xe,p,C.am,p))
w.push(new E.Jv(new D.e(q.a.c.b.b).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.giR(),F.b40,p,C.am,p))
t=q.a.c
if(t.ch!=null){t=new D.e(t.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=R.eN()
w.push(new E.Jv(t,q.gir(),F.b3Z,p,C.am,A1.j4(s,new B.cM(C.d1,!R.eN(),!1,!1,r,C.aS),!0)))}E.cK1(x,w,o)},
tm(d,e,f,g){var x=null
return E.dd7(E.Jx(g,new E.j0(d,x,x,x,x),f,x,e,!1),e)},
Ji(d,e,f){return this.tm(d,e,f,!1)},
gfK(){var x,w,v,u=this,t="Commands",s=u.c
s.toString
s=B.U(s,C.a2,y.w).w
x=u.gln()
w=u.a
if(s.a.a<600)s=u.tm(K.a2D,new D.e(w.c.b.b).i(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),x,!0)
else{s=new D.e(w.c.b.b).i(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=R.eN()
x=u.tm(F.eJe,s+"  "+A1.j4(w,new B.cM(C.fD,!R.eN(),!1,!1,v,C.aS),!0),x,!0)
s=x}return s},
tU(d,e,f){var x=null,w=B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),v=this.c
v.toString
v=B.U(v,C.a2,y.w).w.a.a<600?16:24
return H.ek(!0,B.h(B.a([new E.a4D(w,x,f,!0,v,x),I.P(e,1)],y.p),C.k,x,C.b,C.j,0,C.c),!0,!1,C.J,!0,!0)},
YX(d,e){return this.tU(d,e,C.aq)},
apy(d,e,f){return new H.a4(new A.nnW(this,f,e,d),null)},
vS(d){return this.apy(d,!1,1136)},
B4(d,e){return this.apy(d,!1,e)},
cR0(d,e,f){return new H.a4(new A.njP(this,f,e,d),null)},
iu(d){var x,w,v,u,t=null,s=this.a.c
switch(s.at.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).i("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).i("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.acZ(B.a([E.km(B.d(P.W(v).gio(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,!1,t,s.ge3(),!1)],y.p),F.eJw,x,w,K.PZ)
s=w
break
case 0:s=new D.e(s.b.b).i("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=y.p
w=B.a([],x)
for(u=0;u<4;++u){v=B.a([],x)
if(u>0)v.push(T.av)
v.push(F.eJS)
C.d.D(w,v)}s=B.J(t,t,t,B.h(w,C.k,t,C.b,C.j,0,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.n,t)
break
default:s=t}return s},
h(d){return new B.aX(new A.nln(this),null,this.a.c,null)}}
A.a_O.prototype={
h(d){var x=null,w=E.dU(d)
return new B.n(F.czz,B.J(x,x,x,B.d(this.c,x,x,2,x,x,x,x,x,x,w.b.r.za(w.a.f,0.8),x,x,x,x,x),!1,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),x)}}
A.AY.prototype={
h(d){var x=null,w=B.a([],y.p),v=this.c
if(v!=null)w.push(new A.a_O(v,x))
w.push(E.bk3(this.d,x,x))
return B.h(w,C.k,x,C.b,C.j,0,C.c)}}
A.Kb.prototype={
h(d){var x=this.c
return new B.t(new B.B(x,1/0,x,1/0),B.R(this.d,1,1),null)}}
A.bxd.prototype={
h(d){var x,w=null,v=E.dU(d).a,u=C.p.a7(C.d.ej(G.bo,new A.kFW(this)),3)
A:{if(0===u){x=v.x
break A}if(1===u){x=v.z
break A}x=v.Q
break A}return new B.af(new B.at(x,w,w,B.b5(4),w,w,w,C.W),C.S,AF.a4k,w)}}
A.c3J.prototype={
p(){return new A.ezR(new B.ar(null,y.t))}}
A.ezR.prototype={
gfV(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pQ()
w=M.vK(x,v.a.c,$.pO9())
w.dq()
v.d!==$&&B.aF()
v.d=w
u=w}return u},
l(){this.gfV().l()
this.R()},
h(d){return new B.aX(new A.lWk(this),null,this.gfV().b,null)}}
A.cD7.prototype={
p(){var x=null,w=y.d,v=y.z
return new A.bCZ(new I.cv(L.bz,$.a5()),new B.ar(x,w),new B.ar(x,w),new B.ar(x,v),new B.ar(x,v),new B.ar(x,v),new B.ar(x,v))}}
var z=a.updateTypes(["~(fd)","z(br)","Jw(c)","~()","~(eB?)","lM<~>(eG)","a4(c,b?)","a4F<~>(b(c))","be<~>()","ez(c,B)","~(ST)","Jw(c,b?)","c8(c,b,hD)","aJl(c,+comment,opensDay,position(+at,id,person,status,task,text(aW,m,m,ei?,m,+(m,m,m,m)),z,jN))","b6(c,cv,~()?)","aJq(c,z)","j0(m{expanded!z})","V<cB>(V<q>)","b6f(c)","AY()","kX<m>(c,B)","kV<a8?>(c,b?)","be<~>(eC)","aJx()","Ai(c,B)","brS(c,w)","eO(c,B)","aJB(c,cS)","K(c,br,cN<br>)","w(cN<br>)","b(c,cS)","ez(c,b?)","~(e5)","~(e4)","hV(c,b?)","~(V<dK>)","f9(c)","~(~(fd))","be<~>([m?])","~(ex)","b2F(c)","~(f2)","m(el)","~(el)","m(q,fE)","m(br)","b(c,br)","AY(c,ik<aW>)","b6(c,B)","be<~>(br)","~(fW)","ad1(b)","~(Y<dK>)"])
A.jh3.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,E.dU(d).b.r.v(E.dU(d).a.f),C.a1,x,x,x,x)},
$S:74}
A.jh4.prototype={
$2(d,e){var x=e.a.a,w=x[2],v=w==="maya"?S.cd:S.fh,u=this.a.a.c.a.c,t=u.b.b
t=D.am(x[5],t)
w=u.aN(w)
u=x[0]
return E.dcO(null,e.c,w,v,x[3],t,u)},
$S:z+13}
A.jj6.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mz(x.d,d)},
$S:1}
A.jj7.prototype={
$3(d,e,f){var x=null,w=this.a
return I.D(B.a([I.P(E.OZ(C.am,!1,e,!0,x,x,x,new D.e(w.a.c.a.c.b.b).i("Write a comment","\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627","\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f","Kommentar schreiben"),x,x,x,4,1,!1,x,x,x,x,x),1),E.BL(!1,B.d(new D.e(w.a.c.a.c.b.b).i("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,f)],y.p),C.cA,x,C.b,C.j,8,x,x)},
$S:z+14}
A.jhO.prototype={
$0(){return this.a.a.c.a.c.jT(this.b.a)},
$S:0}
A.jhP.prototype={
$0(){var x=this.b
return this.a.cHb(x,C.d.dV(x,this.c))},
$S:0}
A.jgq.prototype={
$1(d){return this.a.a.c.a.c.mg(this.b.a,d)},
$S:97}
A.jgr.prototype={
$2(d,e){var x=this.a,w=x.a.c.a.c.b.b,v=new D.e(w).i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),u=new D.e(w).i("Add files","\u0625\u0636\u0627\u0641\u0629 \u0645\u0644\u0641\u0627\u062a","\u30d5\u30a1\u30a4\u30eb\u3092\u8ffd\u52a0","Dateien hinzuf\xfcgen")
w=!this.b?new D.e(w).i("Drop files here, or add them from your device.","\u0623\u0641\u0644\u062a \u0627\u0644\u0645\u0644\u0641\u0627\u062a \u0647\u0646\u0627 \u0623\u0648 \u0623\u0636\u0641\u0647\u0627 \u0645\u0646 \u062c\u0647\u0627\u0632\u0643.","\u3053\u3053\u306b\u30d5\u30a1\u30a4\u30eb\u3092\u30c9\u30ed\u30c3\u30d7\u3059\u308b\u304b\u3001\u30c7\u30d0\u30a4\u30b9\u304b\u3089\u8ffd\u52a0\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Dateien hier ablegen oder vom Ger\xe4t hinzuf\xfcgen."):new D.e(w).i("Proofs and photos from the site.","\u0646\u0645\u0627\u0630\u062c \u0648\u0635\u0648\u0631 \u0645\u0646 \u0627\u0644\u0645\u0648\u0642\u0639.","\u6821\u6b63\u5237\u308a\u3084\u73fe\u5730\u306e\u5199\u771f\u306a\u3069\u3002","Korrekturen und Fotos vom Ort.")
return E.pbE(u,e,C.am,v,w,new A.jfI(x,this.c),null)},
$S:z+15}
A.jfI.prototype={
$0(){return this.a.a.c.a.c.nt(this.b.a)},
$S:0}
A.jir.prototype={
$1(d){var x=this.a
return new A.b6f(x.a.c.a.c,this.b,this.c,x.gcH9(),null)},
$S:z+18}
A.ji3.prototype={
$0(){var x=this.a.a.c.a.c,w=x.a
w.px(this.b)
x.ax=w.gfA()
x.O()
return null},
$S:0}
A.jom.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.ch
if(v==null||v.c.a!==w.d)return C.ae
return new B.aX(new A.jnI(x,v,this.b),null,v,null)},
$S:11}
A.jnI.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=this,a3=null,a4="Priority",a5="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a6="Priorit\xe4t",a7=a2.b,a8=a7.c,a9=a7.d?a7.jE(new D.e(a2.a.a.c.a.c.b.b)):C.dN,b0=a2.a,b1=b0.a.c.c
b1.toString
b1=B.O(b1,C.z)
b1=b1==null?a3:b1.gP()
b1=(b1==null?C.x:b1).W(15)
x=a7.b
w=!x
v=w&&b0.a.c.a.c.x===G.fW
u=B.U(b2,C.a2,y.w).w.a.a>=600
t=E.hv1(a8.a,a3,K.PY)
s=new D.e(b0.a.c.a.c.b.b).i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
s=E.OZ(C.am,!1,b0.gey(),!0,a9.u(0,"title"),a3,a3,a3,a3,s,a3,1,a3,!1,new A.jms(b0,a7),a3,a3,a3,a3)
r=new D.e(b0.a.c.a.c.b.b).i("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
r=E.OZ(C.am,!1,b0.gjh(),!0,a3,a3,a3,a3,a3,r,a3,7,3,!1,new A.jmt(b0,a7),a3,a3,a3,a3)
q=new D.e(b0.a.c.a.c.b.b).i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.S(2020,1,1,0,0,0,0)
o=B.S(2040,12,31,0,0,0,0)
o=E.pbA($.cK(),a9.u(0,"due"),p,q,o,a7.grr(),a8.f)
q=new D.e(b0.a.c.a.c.b.b).i("Estimate (minutes)","\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642","\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09","Sch\xe4tzung (Minuten)")
q=E.pbN(a9.u(0,"estimate"),q,480,5,new A.jmu(a7,a8),a3,5,a8.r)
p=b0.a.c.a.c.b.b
n=new D.e(p).i(a4,a5,"\u512a\u5148\u5ea6",a6)
p=new D.e(p).i(a4,a5,"\u512a\u5148\u5ea6",a6)
m=B.a([],y.q)
for(l=y.R,k=0;k<3;++k){j=G.iQ[k]
i=new D.e(b0.a.c.a.c.b.b)
m.push(new E.wb(j,[i.i("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),i.i("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),i.i("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][j.a],l))}l=new D.e(b0.a.c.a.c.b.b).i("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
i=y.p
h=B.a([],i)
for(g=a8.x,k=0;k<3;++k){f=G.bT[k]
e=new D.e(b0.a.c.a.c.b.b)
h.push(new E.a4E([e.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),e.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),e.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][f.a],g.k(0,f),new A.jmv(a7,f),a3))}h=Al.i4(L.D,h,L.ar,C.w,8,8)
g=a8.y
e=b0.a.c.a.c.b.b
d=a8.z
e=B.a([new B.cL(B.J(a3,a3,g,E.AH(a3,new A.jmx(a7,a8),!1,a3,B.d(new D.e(e).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new A.ciD(E.bk0(!1,a3,new A.jmy(a7,a8),a3,!1,g),a3)),!1,a3,a3,a3,a3,a3,!1,a3,!1,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.n,a3),a3),new B.cL(B.J(a3,a3,a3,E.AH(a3,new A.jmz(a7,a8),!1,a3,B.d(new D.e(e).i("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new A.ciD(E.pbV(a3,new A.jmA(a7,a8),d),a3)),!1,a3,a3,a3,a3,a3,!1,a3,!1,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,d,a3,a3,C.n,a3),a3)],i)
if(d){g=a8.Q
e.push(new B.n(F.cAF,E.oFE(a3,new D.e(b0.a.c.a.c.b.b).i("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),new A.jmB(a7),new P.eB(C.p.cl(g,60),C.p.a7(g,60),0)),a3))}b1=B.a([new B.a6(C.C,a3,a3,t,a3),s,r,new H.a4(new A.jmC(b0,b1/15,a8,a9,a7),a3),o,q,new A.cfr(n,new E.SV(m,a8.w,new A.jmD(a7,a8),!0,p,a3,y.W),a3),new A.cfr(l,h,a3),new A.AY(a3,e,a3)],i)
if(w){w=a7.a
t=b0.cH6(w,!u)
a0=b0.a.c.a.c.a.f.$0()
a1=b0.a.c.a.c.pA(w.a,a0)
s=b0.a.c.a.c
r=new D.e(s.b.b).i("Created by","\u0623\u0646\u0634\u0623\u0647\u0627","\u4f5c\u6210\u8005","Erstellt von")
s=B.d(s.aN(w.as),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
q=b0.a.c.a.c.b.b
p=new D.e(q).i("Created","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0625\u0646\u0634\u0627\u0621","\u4f5c\u6210\u65e5\u6642","Erstellt")
q=B.d(new D.e(q).hQ(w.at,a0),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
o=b0.a.c.a.c.b.b
n=new D.e(o).i("Last edited","\u0622\u062e\u0631 \u062a\u0639\u062f\u064a\u0644","\u6700\u7d42\u66f4\u65b0","Zuletzt bearbeitet")
w=B.d(new D.e(o).hQ(w.ax,a0),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
o=b0.a.c.a.c.b.b
m=new D.e(o).i("Time tracked","\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Zeit")
C.d.D(b1,B.a([t,E.pbD(B.a([new E.SU(r,s),new E.SU(p,q),new E.SU(n,w),new E.SU(m,B.d(a1===0?new D.e(o).i("None yet","\u0644\u0627 \u0634\u064a\u0621 \u0628\u0639\u062f","\u307e\u3060\u3042\u308a\u307e\u305b\u3093","Noch keine"):new D.e(o).ap(a1),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))],y.j))],i))}w=b0.a
w=B.d(x?new D.e(w.c.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe"):new D.e(w.c.a.c.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
t=E.Jx(!0,K.aiA,b0.gj_(),a3,P.W(b2).gdF(),!1)
s=b0.a.c
b1=I.P(s.apy(new A.jmE(b0,a7,u,a2.c,a8,v,b1),u,640),1)
if(v)a7=b0.cHc()
else{x=s.c
x.toString
r=R.eN()
r=A1.j4(x,new B.cM(C.d1,!R.eN(),!1,!1,r,C.aS),!0)
a7=a7.ghN()?b0.a.c.gir():a3
r=E.dd7(E.BL(!1,B.d(new D.e(b0.a.c.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),F.b3Z,!1,a3,a7),r)
a7=r}return I.ko(!1,B.h(B.a([new E.a4D(w,t,C.aq,!0,20,a3),b1,new A.dSh(s.cR0(a7,u,640),a3)],i),C.k,a3,C.b,C.j,0,C.c),new A.jmF(b0),y.X)},
$S:z+21}
A.jms.prototype={
$1(d){return this.b.py(d,this.a.a.c.a.c.b.b)},
$S:1}
A.jmt.prototype={
$1(d){return this.b.pu(d,this.a.a.c.a.c.b.b)},
$S:1}
A.jmC.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=this,m=null,l=e.b
if(l>=560&&n.b<1.2)l=(l-10)/2
x=n.a
w=new D.e(x.a.c.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
v=n.c
u=y.s
t=B.a([],u)
for(s=0;s<3;++s)t.push(G.bo[s].a)
r=n.d
q=n.e
p=y.N
t=E.oFt(x.a.c.a.c.gkY(),r.u(0,"project"),m,w,new A.jjd(q,v),t,!0,v.d,p)
w=x.a.c.a.c.b.b
o=new D.e(w).i("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
w=new D.e(w).i("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
u=B.a([],u)
for(s=0;s<5;++s)u.push(G.aY[s].a)
return I.b3(L.D,B.a([new B.u(l,m,t,m),new B.u(l,m,E.oFt(x.a.c.a.c.gjb(),r.u(0,"assignee"),w,o,new A.jje(q,v),u,!0,v.e,p),m)],y.p),L.ar,C.w,L.D,12,10,m)},
$S:z+26}
A.jjd.prototype={
$1(d){var x=this.a
x.c=this.b.pi(d)
x.O()
return null},
$S:1}
A.jje.prototype={
$1(d){var x=this.a
x.c=this.b.pf(d)
x.O()
return null},
$S:1}
A.jmu.prototype={
$1(d){var x
if(d!=null){x=this.a
x.c=this.b.pg(C.h.a1(d))
x.O()}},
$S:103}
A.jmD.prototype={
$1(d){var x=this.a
x.c=this.b.ph(d)
x.O()
return null},
$S:z+39}
A.jmv.prototype={
$1(d){return this.a.nB(this.b)},
$S:3}
A.jmx.prototype={
$0(){var x=this.a,w=this.b
x.c=w.nv(!w.y)
x.O()
return null},
$S:0}
A.jmy.prototype={
$1(d){var x=this.a
x.c=this.b.nv(d===!0)
x.O()
return null},
$S:26}
A.jmz.prototype={
$0(){var x=this.a,w=this.b
x.c=w.nL(!w.z)
x.O()
return null},
$S:0}
A.jmA.prototype={
$1(d){var x=this.a
x.c=this.b.nL(d)
x.O()
return null},
$S:3}
A.jmB.prototype={
$1(d){var x
if(d!=null){x=this.a
x.c=x.c.pj(d.a*60+d.b)
x.O()}},
$S:z+4}
A.jmF.prototype={
$2(d,e){if(!d)this.a.ce()},
$S:49}
A.jmE.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=y.p,n=B.a([],o),m=q.b,l=!m.b
if(l&&q.c){x=q.d.q(y.D).w===C.B?5:-5
w=q.a
v=w.a.c.a.c
u=v.b.b
t=new D.e(u).i("Breadcrumb","\u0645\u0633\u0627\u0631 \u0627\u0644\u062a\u0646\u0642\u0644","\u30d1\u30f3\u304f\u305a\u30ea\u30b9\u30c8","Navigationspfad")
s=m.a
C.d.D(n,B.a([B.em(new E.bZ9(B.a([new E.Yl(new D.e(u).i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),w.gl3()),new E.Yl(v.bl(s.d),new A.jjK(w,m)),new E.Yl(D.am(s.b,w.a.c.a.c.b.b),p)],y.r),t,p),new B.p(x,0),!0),T.av],o))}if(l){m=q.a
l=m.a.c.a.c
x=l.b.b
w=new D.e(x).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
v=new D.e(x).i("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details")
x=new D.e(x).i("Comments","\u0627\u0644\u062a\u0639\u0644\u064a\u0642\u0627\u062a","\u30b3\u30e1\u30f3\u30c8","Kommentare")
r=l.pB(q.e.a)
A:{if(0===r){l=p
break A}l=E.hv1(new D.e(m.a.c.a.c.b.b).cF(r),new D.e(m.a.c.a.c.b.b).q5(r),K.PZ)
break A}n.push(new E.a4H(B.a([new E.OY(v,p),new E.OY(x,l)],y.g),m.a.c.a.c.x.a,new A.jjc(m),w,p))}n.push(Q.m)
if(q.f)n.push(q.a.cH7())
else for(m=H.a1(q.r,0,y.l),l=J.T(m.a),m=m.b,x=new H.a2(l,m);x.B();){w=x.c
w=w>=0?new B.v(m+w,l.gF()):B.N(B.Z())
v=B.a([],o)
if(w.a>0)v.push(Q.m)
v.push(w.b)
C.d.D(n,v)}return B.h(n,C.k,p,C.b,C.j,0,C.c)},
$S:203}
A.jjK.prototype={
$0(){return this.a.dt(this.b.a.d)},
$S:0}
A.jjc.prototype={
$1(d){return this.a.a.c.a.c.rW(B8.mp[d])},
$S:2}
A.ndN.prototype={
$2(a4,a5){var x,w,v=this,u=null,t="Remove file",s="\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0644\u0641",r="Datei entfernen",q="Schlie\xdfen",p=v.b,o=v.a,n=p[C.p.E(o.ge0().b,0,p.length-1)],m=new A.nev(o,a4,n),l=new A.neR(a4),k=v.c,j=E.km(B.d(k.i(t,s,"\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664",r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!0,u,m,!1),i=E.BL(!1,B.d(k.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b",q),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!1,u,l),h=v.d,g=v.e,f=v.f,e=k.jM(n.d),d=k.a,a0=d===G.a5,a1=a0?"\u060c ":" \xb7 ",a2=v.r,a3=a2.aN(n.e)
a2=a2.a.f.$0()
a0=a0?"\u060c ":" \xb7 "
x=y.p
f=B.a([new H.a4(new A.ndF(o,h,p,k,g,f),u),B.d(e+a1+(a3+a0+k.hQ(n.f,a2)),u,u,u,u,u,u,u,u,u,f.b.r.v(f.a.f),u,u,u,u,u)],x)
if(h)f.push(new B.n(B2.ek,I.D(B.a([I.P(j,1),I.P(i,1)],x),C.i,u,C.b,C.j,8,u,u),u))
w=B.h(f,C.k,u,C.b,C.f,10,C.c)
p=h?400:g+44
d=B.d(D.am(n.c,d),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
o=v.w
g=B.U(o,C.a2,y.w).w
o=B.O(o,C.z)
o=o==null?u:o.gP()
o=Math.max(160,g.a.b-80-(o==null?C.x:o).W(184))
g=I.a7(w,C.l,u,C.t,u,u,u,u,u,u,!1,C.y)
m=h?C.aq:B.a([E.km(B.d(k.i(t,s,"\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664",r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!0,u,m,!1),E.BL(!1,B.d(k.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b",q),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!1,u,l)],x)
return new E.Jw(d,new B.t(new B.B(0,1/0,0,o),g,u),m,p,u)},
$S:z+11}
A.nev.prototype={
$0(){B.aE(this.b,!1).aP(null)
this.a.a.kg(this.c)},
$S:0}
A.neR.prototype={
$0(){B.aE(this.a,!1).aP(null)
return null},
$S:0}
A.ndF.prototype={
$2(d,e){var x,w,v=this,u=null,t="Attachments",s="\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a",r=v.a,q=v.c,p=v.d,o=v.e
if(v.b)r=An.nr(!1,u,C.l,r.ge0(),u,0,new A.ncf(r,q),q.length,u,new A.ncg(e,o,p,v.f),!1,B0.hn,u,p.i(t,s,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),u,C.J,1)
else{x=r.ge0()
w=q.length
p=E.pbx(x,Math.min(e.b,o)*3/4,new A.nch(r,q),w,p.i(t,s,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"))
r=p}return r},
$S:8}
A.ncf.prototype={
$2(d,e){return this.a.bjm(this.b[e])},
$S:55}
A.ncg.prototype={
$3(d,e,f){var x=this,w=null,v=x.a.b,u=B.a([new B.u(w,Math.min(v,x.b)*3/4,e,w)],y.p),t=f.b,s=f.a
if(t*48<=v)u.push(E.oFy(f.f,s,t))
else{v=x.d
u.push(B.d(x.c.qj(s+1,t),w,w,w,w,w,w,w,w,w,v.b.r.v(v.a.f),C.a1,w,w,w,w))}return B.h(u,C.i,w,C.b,C.f,8,C.c)},
$S:z+12}
A.nch.prototype={
$2(d,e){return this.a.bjm(this.b[e])},
$S:55}
A.kP8.prototype={
$1(d){var x=this.a.r.gaL()
return x==null?null:x.hd()},
$S:53}
A.kPP.prototype={
$1(d){return A_.nB(!1,new A.kP_(this.a),C.aa,null,C.aa,A_.nZ(),y.H)},
$S:z+5}
A.kP_.prototype={
$3(d,e,f){var x=this.a
return new B.aX(new A.kOC(x),null,x.a.c,null)},
$S:93}
A.kOC.prototype={
$2(d,e){return new H.a4(new A.kOf(this.a),null)},
$S:z+6}
A.kOf.prototype={
$2(d,e){var x,w=this.a,v=w.a.c
if(v.z===G.h2)return A.qaR(w)
x=e.b>=840
return Ag.mQ(new A.kMF(x,w),new A.kMG(),new A.kMH(w),new A.kMI(w,x),400,new A.kMJ(w),v.Q,x,y.N)},
$S:8}
A.kMJ.prototype={
$1(d){var x
if(d==null){x=this.a.a.c
x.Q=null
x.O()}},
$S:39}
A.kMI.prototype={
$1(d){var x=this.b,w=this.a
return new A.cvK(x,x?new A0.fg(A.plP(w,!0),null):A.plP(w,!1),null)},
$S:7}
A.kMG.prototype={
$1(d){return E.hww(d,null,y.H)},
$S:z+7}
A.kMF.prototype={
$2(d,e){var x=this.b
return this.a?new A0.fg(A.pmc(x,e,!1),null):A.pmc(x,e,!0)},
$S:48}
A.kMH.prototype={
$1(d){var x,w,v=null,u=this.a,t=B.d(new D.e(u.a.c.b.b).i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),s=u.c
s.toString
s=B.U(s,C.a2,y.w).w.a.a<600?16:24
u=u.a.c
x=u.at
u=u.b.b
w=B.d(new D.e(u).i("Choose a project","\u0627\u062e\u062a\u0631 \u0645\u0634\u0631\u0648\u0639\u064b\u0627","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3092\u9078\u629e","Projekt ausw\xe4hlen"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return B.h(B.a([new E.a4D(t,v,C.aq,!0,s,v),I.P(H.ek(!0,A.ptD(Aq.jn(E.acZ(C.aq,F.eJr,B.d(new D.e(u).i("Its stage, budget and hours show here.","\u062a\u0638\u0647\u0631 \u0647\u0646\u0627 \u0645\u0631\u062d\u0644\u062a\u0647 \u0648\u0645\u064a\u0632\u0627\u0646\u064a\u062a\u0647 \u0648\u0633\u0627\u0639\u0627\u062a\u0647.","\u9032\u884c\u6bb5\u968e\u30fb\u4e88\u7b97\u30fb\u4f5c\u696d\u6642\u9593\u304c\u3053\u3053\u306b\u8868\u793a\u3055\u308c\u307e\u3059\u3002","Hier stehen Phase, Budget und Stunden."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w,v),!1,!1,!1,!1,x===N.cW)),!0,!1,C.J,!0,!1),1)],y.p),C.k,v,C.b,C.j,0,C.c)},
$S:156}
A.kLZ.prototype={
$1(d){var x=this.a.a.c
x.z=B9.mT[d]
x.O()
return null},
$S:2}
A.kHG.prototype={
$1(d){var x=this.a
return B.h(B.a([A.pmD(x),x.iu(new A.kHh(this.b,x))],y.p),C.k,null,C.b,C.j,16,C.c)},
$S:203}
A.kHh.prototype={
$0(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=null
if(this.a){x=this.b
w=x.ghW()
x=new E.aJC(w.b,w.guq(),new A.kGC(x),w.gu5(),new D.e(x.a.c.b.b).i("Projects by client","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639 \u062d\u0633\u0628 \u0627\u0644\u0639\u0645\u064a\u0644","\u30af\u30e9\u30a4\u30a2\u30f3\u30c8\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte nach Kunden"),f,y.A)}else{x=y.p
w=B.a([],x)
for(v=this.b,u=M.tf(v.a.c),t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.A)(u),++r){q=u[r].a
p=B.a([],x)
for(o=M.pW(v.a.c,q),n=o.length,m=0;m<o.length;o.length===n||(0,B.A)(o),++m){l=o[m]
k=l.a
j=v.a.c.bl(k)
i=v.a.c
h=i.b.b
g=new D.e(h)
k=B.a([[g.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),g.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit"),g.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),g.i("Delivered","\u062a\u0645 \u0627\u0644\u062a\u0633\u0644\u064a\u0645","\u7d0d\u54c1\u6e08\u307f","Ausgeliefert")][l.c.a],new D.e(h).jj(M.ks(i,k),l.f)],s)
if(h===G.a5)i="\u060c "
else i=" \xb7\xa0"
p.push(new E.OX(new B.K(j,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f),new B.K(C.d.an(k,i),f,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f),f,A.plm(v,l,3),new A.kGD(v,l),!1,f))}w.push(new A.AY(M.kL(v.a.c,q),p,f))}x=B.h(w,C.k,f,C.b,C.j,24,C.c)}return x},
$S:29}
A.kGC.prototype={
$2$expanded(d,e){var x=null
return new E.j0(J.fL(this.a.ghW().b.a.$1(d))?F.eJ2:F.a2C,x,x,x,x)},
$S:z+16}
A.kGD.prototype={
$0(){var x=this.a.a.c
x.Q=this.b.a
x.O()
return null},
$S:0}
A.kGt.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=this.b,m=o.c
m.toString
x=E.dU(m)
w=x.b
v=o.a.c.fd(n)
m=w.d
u=B.d(o.a.c.aN(n),p,p,p,p,p,p,p,p,p,m,p,p,p,p,p)
t=o.a.c.b.b
s=N.ee.u(0,n)
s.toString
r=w.f
q=x.a.f
t=B.d(D.am(s,t),p,p,p,p,p,p,p,p,p,r.v(q),p,p,p,p,p)
s=o.a
if(v==null)s=new D.e(s.c.b.b).i("No timer running","\u0644\u0627 \u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u306f\u6b62\u307e\u3063\u3066\u3044\u307e\u3059","Kein Timer l\xe4uft")
else{s=s.c.b.b
s=new D.e(s).mC(D.am(v.b,s))}m=B.d(s,p,p,p,p,p,p,p,p,p,m,p,p,p,p,p)
o=o.a.c
return B.h(B.a([u,t,m,B.d(new D.e(o.b.b).yC(M.JT(o,n)),p,p,p,p,p,p,p,p,p,r.v(q),p,p,p,p,p)],y.p),C.v,p,C.b,C.f,4,C.c)},
$S:7}
A.kKr.prototype={
$2(a2,a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Hours used",e="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062a\u062e\u062f\u0645\u0629",d="Verbrauchte Stunden",a0=this.a,a1=this.b
if(a0.a.c.ax.a[5].u(0,a1)==null)return C.ae
x=M.pV(a0.a.c,a1)
w=M.ks(a0.a.c,a1)
v=E.dU(a2)
u=v.b
t=v.a
s=x.c.gjK()
r=V.x0(a0.a.c,a1)
q=y.w
p=B.U(a2,C.a2,q).w
o=a0.gfp()
n=o.pF(a1)
m=a0.a.c.b.b
l=new D.e(m).i("Budget","\u0627\u0644\u0645\u064a\u0632\u0627\u0646\u064a\u0629","\u4e88\u7b97","Budget")
m=B.d(new D.e(m).i("h","\u0633\u0627\u0639\u0629","\u6642\u9593","h"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
k=E.OZ(C.am,!1,n,!0,o.ch,g,g,g,L.dG,l,g,1,g,!1,o.gpO(),g,g,g,m)
m=B.d(new D.e(a0.a.c.b.b).i(f,e,"\u4f7f\u7528\u3057\u305f\u6642\u9593",d),g,g,g,g,g,g,g,g,g,u.f.tw(t.f,K.OI),g,g,g,g,g)
o=x.f
l=new D.e(a0.a.c.b.b).jj(w,o)
n=a0.c
n.toString
j=y.p
n=I.b3(L.dV,B.a([m,B.d(l,g,g,g,g,g,g,g,g,g,E.dU(n).b.f,g,g,g,g,g)],j),L.ar,C.w,L.D,0,8,g)
l=Math.min(w,o)
m=a0.a.c.b.b
i=B.h(B.a([new B.a_(!0,n,g),E.pbL(o*0.9/60,o/60,0,new D.e(m).i(f,e,"\u4f7f\u7528\u3057\u305f\u6642\u9593",d),new D.e(m).jj(w,o),l/60)],j),C.k,g,C.b,C.j,8,C.c)
l=new D.e(a0.a.c.b.b).i("Dates","\u0627\u0644\u062a\u0648\u0627\u0631\u064a\u062e","\u671f\u9593","Zeitraum")
o=B.S(2026,1,1,0,0,0,0)
m=B.S(2027,12,31,0,0,0,0)
h=E.pbB($.cK(),o,l,m,new A.kIV(a0,a1),new E.ST(x.d,x.e))
m=B.d(a0.a.c.bl(a1),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
o=a0.c
o.toString
q=B.U(o,C.a2,q).w.a.a<600?16:24
o=this.c
if(o){n=a0.c
n.toString
n=E.Jx(!0,K.aiA,new A.kIW(a0),g,P.W(n).gdF(),!1)}else n=g
l=B.a([],j)
if(o)l.push(a0.gfK())
return I.ko(!1,B.h(B.a([new E.a4D(m,n,l,!1,q,g),I.P(H.ek(!0,a0.B4(new A.kIX(a0,x,u,t,s,a1,p.a.a>=600,k,h,i,r,w,new A.kKD()),720),!0,!1,C.J,!0,!1),1)],j),C.k,g,C.b,C.j,0,C.c),new A.kIY(a0),y.X)},
$S:11}
A.kKD.prototype={
$1(d){var x,w,v,u,t=B.a([],y.e)
for(x=H.a1(d,0,y.i),w=J.T(x.a),x=x.b,v=new H.a2(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.N(B.Z())
t.push(new P.cB(u.a,u.b))}return t},
$S:z+17}
A.kIV.prototype={
$1(d){return this.a.a.c.p0(this.b,d.a,d.b)},
$S:z+10}
A.kIY.prototype={
$2(d,e){var x
if(!d){x=this.a.a.c
x.Q=null
x.O()}},
$S:49}
A.kIW.prototype={
$0(){var x=this.a.a.c
x.Q=null
x.O()
return null},
$S:0}
A.kIX.prototype={
$1(a0){var x,w,v,u,t,s,r,q,p,o=this,n=null,m="Hours to date",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u062d\u062a\u0649 \u0627\u0644\u0622\u0646",k="Stunden bisher",j=o.a,i=o.b,h=o.c,g=y.p,f=I.D(B.a([I.P(B.d(M.kL(j.a.c,i.b),n,n,n,n,n,n,n,n,n,h.f.v(o.d.f),n,n,n,n,n),1),A.plm(j,i,4)],g),C.i,n,C.b,C.j,16,n,n),e=y.s,d=B.a([],e)
for(x=0;x<4;++x){w=G.lz[x]
v=new D.e(j.a.c.b.b)
d.push([v.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),v.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit"),v.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),v.i("Delivered","\u062a\u0645 \u0627\u0644\u062a\u0633\u0644\u064a\u0645","\u7d0d\u54c1\u6e08\u307f","Ausgeliefert")][w.a])}f=B.a([f,new E.bkc(d,i.c.a,n)],g)
d=o.e
if(d!=null)f.push(new B.a6(C.C,n,n,E.km(B.d(new D.e(j.a.c.b.b).pt(d),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),F.eJj,!1,n,new A.kHN(j,o.f),!1),n))
f=B.a([B.h(f,C.k,n,C.b,C.j,16,C.c)],g)
d=o.w
v=o.x
u=o.y
if(o.r)f.push(B.h(B.a([I.D(B.a([I.P(d,1),I.P(v,1)],g),C.v,n,C.b,C.j,24,n,n),u],g),C.k,n,C.b,C.j,16,C.c))
else f.push(B.h(B.a([d,v,u],g),C.k,n,C.b,C.j,16,C.c))
d=j.a.c.b.b
v=o.z
u=v.c
t=o.as
f.push(B.h(B.a([new A.a_O(new D.e(d).i(m,l,"\u3053\u308c\u307e\u3067\u306e\u6642\u9593",k),n),E.pbt(u,new A.kHO(j),220,new D.e(d).i(m,l,"\u3053\u308c\u307e\u3067\u306e\u6642\u9593",k),new D.e(d).ID(o.Q,i.f,u.length),B.a([new P.dj(new D.e(j.a.c.b.b).i("Budget","\u0627\u0644\u0645\u064a\u0632\u0627\u0646\u064a\u0629","\u4e88\u7b97","Budget"),t.$1(v.a)),new P.dj(new D.e(j.a.c.b.b).i("Hours","\u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u4f5c\u696d\u6642\u9593","Stunden"),t.$1(v.b))],y.c),S.eI)],g),C.k,n,C.b,C.j,16,C.c))
v=new D.e(j.a.c.b.b).i("Team","\u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0","Team")
t=B.a([],g)
for(i=H.a1(i.r,0,y.N),d=J.T(i.a),i=i.b,u=new H.a2(d,i),h=h.d;u.B();){s=u.c
s=s>=0?new B.v(i+s,d.gF()):B.N(B.Z())
r=s.b
q=A.bDz(j.a.c.aN(r))
p=j.a
if(s.a===0){s=p.c
p=s.b.b
s=B.a([s.aN(r),new D.e(j.a.c.b.b).i("Lead","\u0627\u0644\u0645\u0633\u0624\u0648\u0644","\u30ea\u30fc\u30c0\u30fc","Leitung")],e)
if(p===G.a5)p="\u060c "
else p=" \xb7\xa0"
p=C.d.an(s,p)
s=p}else s=p.c.aN(r)
t.push(A.qai(j,r,new I.b6(C.w,C.b,C.f,C.i,n,C.c,n,8,B.a([new B.a_(!0,new E.Ju(q,32,n,n),n),new I.au(1,C.Q,new B.K(s,n,h,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n)],g),n)))}f.push(B.h(B.a([new A.a_O(v,n),I.b3(L.D,t,L.ar,C.w,L.D,8,24,n)],g),C.k,n,C.b,C.j,16,C.c))
i=j.a.c
e=i.b.b
d=o.f
f.push(B.h(B.a([new A.a_O(new D.e(e).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n),B.d(new D.e(e).pv(M.vL(i,d)),n,n,n,n,n,n,n,n,n,h,n,n,n,n,n),new B.a6(C.C,n,n,E.km(B.d(new D.e(j.a.c.b.b).i("Show tasks","\u0639\u0631\u0636 \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u8868\u793a","Aufgaben anzeigen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),F.b41,!1,n,new A.kHP(j,d),!1),n)],g),C.k,n,C.b,C.j,16,C.c))
return B.h(f,C.k,n,C.b,C.j,24,C.c)},
$S:203}
A.kHN.prototype={
$0(){return this.a.a.c.pa(this.b)},
$S:0}
A.kHO.prototype={
$1(d){return new D.e(this.a.a.c.b.b).tj(C.h.a1(d*60))},
$S:5}
A.kHP.prototype={
$0(){return this.a.a.c.p5(this.b)},
$S:0}
A.kLv.prototype={
$1(d){var x=this.a
return B.h(B.a([A.pmD(x),x.iu(new A.kLa(x))],y.p),C.k,null,C.b,C.j,16,C.c)},
$S:203}
A.kLa.prototype={
$0(){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=B.a([],y.p)
for(x=this.a,w=y.s,v=0;v<5;++v){u=G.aY[v].a
t=A.bDz(x.a.c.aN(u))
s=x.a.c.aN(u)
r=x.a.c.b.b
q=N.ee.u(0,u)
q.toString
q=D.am(q,r)
p=x.a.c
o=new D.e(p.b.b)
if(u==="maya"){n=$.cK()
n=p.fI(B.S(B.ag(n),B.ao(n),B.aB(n)+(1-B.b_(n)),0,0,0,0))
p=n}else{p=N.hJ.u(0,u)
if(p==null)p=0}p=B.a([q,o.i(o.ap(p)+" this week",o.ap(p)+" \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031"+o.ap(p),o.ap(p)+" diese Woche")],w)
if(r===G.a5)r="\u060c "
else r=" \xb7\xa0"
l.push(new E.OX(new B.K(s,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),new B.K(C.d.an(B.a([C.d.an(p,r),A.qa3(x,u)],w),"\n"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),new B.a_(!0,new E.Ju(t,36,m,m),m),m,m,!1,m))}return new A.AY(m,l,m)},
$S:z+19}
A.llF.prototype={
$1(d){return new D.e(this.a.a.c.b.b).ap(C.h.a1(d))},
$S:5}
A.llv.prototype={
$1(d){return new D.e(this.a.a.c.b.b).ap(C.h.a1(d*60))},
$S:5}
A.llw.prototype={
$1(d){return new D.e(this.a.a.c.b.b).ap(C.h.a1(d*60))},
$S:5}
A.mD3.prototype={
$1(d){var x=this.a.f.gaL()
return x==null?null:x.hd()},
$S:53}
A.mCV.prototype={
$1(d){return A_.nB(!1,new A.mCe(this.a),C.aa,null,C.aa,A_.nZ(),y.H)},
$S:z+5}
A.mCe.prototype={
$3(d,e,f){var x=this.a
return new B.aX(new A.mC_(x),null,x.a.c,null)},
$S:93}
A.mC_.prototype={
$2(d,e){return new H.a4(new A.mBL(this.a),null)},
$S:z+6}
A.mBL.prototype={
$2(d,e){var x=e.b>=840,w=x&&this.a.a.c.y===G.dP,v=x&&!w,u=this.a,t=u.a.c.ch
t=t==null?null:t.c.a
return Ag.mQ(new A.mBI(u,v),new A.mAA(),new A.mAB(u),new A.mAC(u,v,x,w),464,new A.mAD(u),t,v,y.N)},
$S:z+20}
A.mAD.prototype={
$1(d){if(d==null)this.a.a.c.ef(null)},
$S:39}
A.mAC.prototype={
$1(d){var x=this,w=x.a,v=x.b
return w.ger().ri(new A.cvK(v,A.qgz(w,x.d,x.c),null),v)},
$S:7}
A.mAA.prototype={
$1(d){return E.hww(d,null,y.H)},
$S:z+7}
A.mBI.prototype={
$2(d,e){var x=this.a
return x.ger().ug(new H.a4(new A.mAm(e,x),null),this.b)},
$S:48}
A.mAm.prototype={
$2(d,e){var x
if(e.b<96)x=C.ae
else{x=this.a
x=new A.cdV(this.b,x,new H.ay(x,y.O))}return x},
$S:8}
A.mAB.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=new D.e(t.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
t=t.at===N.cW&&t.gjd().length!==0
x=u.a.c.b.b
w=B.d(new D.e(x).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return u.YX(s,A.ptD(Aq.jn(E.acZ(C.aq,F.eJl,B.d(new D.e(x).i("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w,v),!1,!1,!1,!1,t)))},
$S:7}
A.muW.prototype={
$0(){return A.pqR(this.a)},
$S:0}
A.mwB.prototype={
$1(d){return d.lr()},
$S:z+0}
A.mur.prototype={
$0(){return A.mmM(this.a)},
$S:9}
A.mv6.prototype={
$1(d){return A.mx5(this.a,d)},
$S:z+22}
A.myE.prototype={
$1(d){var x=this.a.a.c
new A.mxo(d).$1(x.c)
x.O()
return null},
$S:1}
A.mxo.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.myF.prototype={
$0(){return this.a.a.c.od()},
$S:0}
A.myG.prototype={
$1(d){var x=this.a.a.c
new A.mxn().$1(x.c)
x.O()
return null},
$S:3}
A.mxn.prototype={
$1(d){return d.a=G.fV},
$S:z+0}
A.myH.prototype={
$1(d){var x=this.a.a.c
new A.mxm(this.b).$1(x.c)
x.O()
return null},
$S:3}
A.mxm.prototype={
$1(d){var x=B.aV(d.d,y.N)
x.aw(0,this.a)
return d.d=x},
$S:z+0}
A.myI.prototype={
$1(d){var x=this.a.a.c
new A.mxl(this.b).$1(x.c)
x.O()
return null},
$S:3}
A.mxl.prototype={
$1(d){var x=B.aV(d.e,y.N)
x.aw(0,this.a)
return d.e=x},
$S:z+0}
A.myJ.prototype={
$1(d){var x=this.a.a.c
new A.mxk(this.b).$1(x.c)
x.O()
return null},
$S:3}
A.mxk.prototype={
$1(d){var x=B.aV(d.f,y.n)
x.aw(0,this.a)
return d.f=x},
$S:z+0}
A.mzS.prototype={
$1(d){var x,w,v,u,t,s=y.p,r=B.a([],s)
for(x=H.a1(d,0,y.l),w=J.T(x.a),x=x.b,v=new H.a2(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.N(B.Z())
t=B.a([],s)
if(u.a>0)t.push(W.jk)
t.push(u.b)
C.d.D(r,t)}return B.h(r,C.k,null,C.b,C.j,0,C.c)},
$S:73}
A.myK.prototype={
$1(d){var x=this,w=B.aL(x.b,y.l)
w.push(x.c.iu(new A.mxj(x.d)))
return x.a.$1(w)},
$S:68}
A.mxj.prototype={
$0(){return this.a},
$S:z+23}
A.myL.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=e.b,l=o.a,k=l.c
k.toString
x=y.w
w=Math.floor(Math.max(0,m-2*(B.U(k,C.a2,x).w.a.a<600?16:24)))
k=l.c
k.toString
k=B.U(k,C.a2,x).w.a.a<600?16:24
v=l.c
v.toString
if(B.U(v,C.a2,x).w.a.a<600)v=8
else{v=l.c
v.toString
v=B.U(v,C.a2,x).w.a.a<600?16:24}u=l.c
u.toString
u=B.U(u,C.a2,x).w.a.a<600?16:24
t=l.c
t.toString
if(B.U(t,C.a2,x).w.a.a<600)t=16
else{t=l.c
t.toString
t=B.U(t,C.a2,x).w.a.a<600?16:24}s=l.c
s.toString
x=B.U(s,C.b_,x).w
s=l.a.c.e?0:72
r=B.aL(o.c,y.l)
q=o.d
p=q.length
if(p===0)r.push(o.e)
else r.push(new A.a_O(new D.e(l.a.c.b.b).mq(p),n))
p=y.p
r=B.a([new A8.m5(o.b.$1(r),n)],p)
if(o.f&&q.length!==0)r.push(new A8.m5(A.qgJ(l),n))
else r.push(Aw.Mu(new A.mxi(q,l),q.length,n))
return I.uF(0,n,C.l,n,C.t,n,L.i1,n,n,n,!1,n,C.y,!1,B.a([new I.D6(new B.ae(k,v,m-u-w,t+x.r.d+s),new B6.Pl(r,n),n)],p))},
$S:z+24}
A.mxi.prototype={
$2(d,e){var x=this.a[e]
return new A.brS(e===0,A.qeX(this.b,x),new H.ay("task-well-row-"+x.a,y.O))},
$S:z+25}
A.mlq.prototype={
$1(d){},
$S:26}
A.mlr.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.lU(v.a):x.d2(v)},
$S:0}
A.mls.prototype={
$0(){var x=this.a,w=this.b
return A.bBd(x,w,new A.mkE(x,w,this.c))},
$S:0}
A.mkE.prototype={
$0(){return this.a.a.c.iN(this.b,!this.c.y)},
$S:0}
A.mlt.prototype={
$0(){return A.pqF(this.a,this.b)},
$S:0}
A.mmm.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.mmn.prototype={
$1(d){return d.y},
$S:z+1}
A.mmo.prototype={
$0(){var x=this.a,w=this.b
return A.bBd(x,w,new A.mm5(x,w,this.c))},
$S:0}
A.mm5.prototype={
$0(){return this.a.a.c.iN(this.b,!this.c)},
$S:0}
A.mmp.prototype={
$0(){return A.eFz(this.a,this.b)},
$S:0}
A.mmq.prototype={
$0(){return A.pqF(this.a,this.b)},
$S:0}
A.mwM.prototype={
$2(d,e){var x=this.a
return E.dd7(E.Jx(!0,F.eJp,e.e,null,x,!1),x)},
$S:z+27}
A.mwk.prototype={
$0(){var x=null,w=this.a,v=w.a.c.pR(this.b),u=w.ger(),t=w.c
t.toString
u=$.aC.CW$.x.u(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.eVw(u,B.d(new D.e(t).i("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.mw8(w,v))},
$S:0}
A.mw8.prototype={
$0(){var x=this.a.a.c,w=x.a
w.q0(this.b)
x.ax=w.gfA()
x.O()
return null},
$S:0}
A.mvZ.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bo[w]
t.push(new E.OX(new B.K(D.am(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.Kb(24,new A.bxd(v.a,u),u),u,new A.mvA(d,v),!1,u))}return B.h(t,C.k,u,C.b,C.f,0,C.c)},
$S:156}
A.mvA.prototype={
$0(){B.aE(this.a,!1).aP(this.b.a)
return null},
$S:0}
A.mw_.prototype={
$0(){return this.a.a.c.pc(this.b,this.c)},
$S:0}
A.mAb.prototype={
$3(d,e,f){var x=null
return B.d(this.a.a.c.gfF().vN(e,f.a),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)},
$S:z+28}
A.mAc.prototype={
$1(d){return d.a==="title"?3:2},
$S:z+29}
A.mth.prototype={
$1(d){var x=null,w=this.a,v=w.gj2(),u=this.b.a
if(v===0)w=new D.e(u.c.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{v=u.c.b.b
w=new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(v).cF(w.gj2())+")"}return E.km(B.d(w,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),F.eJs,!1,x,d,!1)},
$S:52}
A.mt8.prototype={
$2(d,e){return this.a.$1(e.e)},
$S:z+30}
A.mt9.prototype={
$2(d,e){var x=this.a
return new B.t(new B.B(0,1/0,0,C.h.E(B.U(d,C.a2,y.w).w.a.b-240,240,1/0)),new B.aX(new A.msz(x),null,x.a.c,null),null)},
$S:184}
A.msz.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.a.c
u=A.pqd(v,u.c,u.gi4(),!0)
x=A.pqn(v)
return I.a7(B.h(B.a([u,Q.m,new B.a6(C.C,w,w,E.acT(B.d(new D.e(v.a.c.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x,!1),w)],y.p),C.k,w,C.b,C.f,0,C.c),C.l,w,C.t,w,w,w,w,w,w,!1,C.y)},
$S:z+31}
A.mq0.prototype={
$1(d){return this.a.$1(new A.moC(d))},
$S:19}
A.moC.prototype={
$1(d){return d.d=this.a},
$S:z+0}
A.mq1.prototype={
$1(d){return this.a.$1(new A.moB(d))},
$S:z+32}
A.moB.prototype={
$1(d){return d.a=this.a},
$S:z+0}
A.mq2.prototype={
$1(d){return this.a.$1(new A.moA(d))},
$S:z+33}
A.moA.prototype={
$1(d){return d.b=this.a},
$S:z+0}
A.mq4.prototype={
$1(d){return this.a.$1(new A.moz(d))},
$S:z+52}
A.moz.prototype={
$1(d){return d.f=this.a},
$S:z+0}
A.mq5.prototype={
$1(d){return this.a.$1(new A.moy(d))},
$S:19}
A.moy.prototype={
$1(d){return d.e=this.a},
$S:z+0}
A.mq6.prototype={
$1(d){return this.a.$1(new A.mox(d))},
$S:67}
A.mox.prototype={
$1(d){return d.e=J.nJ(this.a)},
$S:z+0}
A.mq7.prototype={
$1(d){return this.a.$1(new A.mow(d))},
$S:z+35}
A.mow.prototype={
$1(d){return d.f=J.nJ(this.a)},
$S:z+0}
A.muA.prototype={
$0(){return A.mqJ(this.a)},
$S:9}
A.msa.prototype={
$1(d){return new AX.f9(new A.mrQ(this.a,this.b),null)},
$S:z+36}
A.mrQ.prototype={
$2(d,e){var x=this.b
return A.pqd(this.a,x,new A.mrh(e,x),!1)},
$S:174}
A.mrh.prototype={
$1(d){return this.a.$1(new A.mqU(d,this.b))},
$S:z+37}
A.mqU.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.ms9.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b
return B.a([E.acT(B.d(new D.e(v).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.mrR(w,d),!1),E.BL(!1,B.d(new D.e(v).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.mrS(w,this.b,d))],y.p)},
$S:215}
A.mrR.prototype={
$0(){A.pqR(this.a)
this.b.$0()},
$S:0}
A.mrS.prototype={
$0(){var x=this.a.a.c
new A.mri(this.b).$1(x.c)
x.O()
this.c.$0()},
$S:0}
A.mri.prototype={
$1(d){return d.kp(0,this.a)},
$S:z+0}
A.nrj.prototype={
$2(d,e){var x=null
return I.a7(new B.t(new B.B(0,1/0,e.d,1/0),B.R(this.a,x,x),x),C.l,x,C.t,x,x,x,x,x,x,!1,C.y)},
$S:z+9}
A.nAb.prototype={
$1(d){return this.a.aP(d)},
$0(){return this.$1(null)},
$S(){return this.b.m("~([0?])")}}
A.nAc.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.nzE(d,u.e))
if(r==null)r=C.aq
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cF(r)
if(v.gaf(r)>1)C.d.D(w,v.kp(r,v.gaf(r)-1))
w.push(E.acT(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.nzF(d),!1))
if(v.gf9(r))w.push(v.gb1(r))
return new E.Jw(s,x,w,400,t)},
$S:z+2}
A.nzE.prototype={
$1(d){B.aE(this.a,!1).aP(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.m("~([0?])")}}
A.nzF.prototype={
$0(){B.aE(this.a,!1).aP(null)
return null},
$S:0}
A.mOK.prototype={
$1(d){var x,w,v,u,t=null,s=d>=760,r=this.a,q=new D.e(r.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p=B.a([],y.g)
for(x=0;x<2;++x){w=Ap.f9[x]
v=new D.e(r.a.c.b.b)
p.push(new E.OY([v.i("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.i("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],t))}u=new E.a4H(p,r.a.c.w.a,new A.mOA(r),q,t)
q=y.p
p=B.a([],q)
if(s)p.push(I.D(B.a([I.P(u,1),Ad.kB,new B.u(320,t,A.prg(r),t)],q),C.i,t,C.b,C.j,0,t,t))
else C.d.D(p,B.a([u,Q.m,A.prg(r)],q))
p.push(Q.m)
p.push(r.iu(new A.mOB(r,d,s)))
return B.h(p,C.k,t,C.b,C.j,0,C.c)},
$S:203}
A.mOA.prototype={
$1(d){var x=this.a.a.c
x.w=Ap.f9[d]
x.O()
return null},
$S:2}
A.mOB.prototype={
$0(){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.a.c.w
A:{if(B4.Gu===o){x=A.qcJ(p)
w=A.qcR(p)
if(this.c){v=B.aL(A.poA(p),y.l)
if(x!=null)v.push(x)
u=p.c
u.toString
u=B.O(u,C.z)
u=u==null?q:u.gP()
u=(u==null?C.x:u).W(15)
t=p.c
t.toString
t=B.O(t,C.z)
t=t==null?q:t.gP()
t=(t==null?C.x:t).W(15)
s=y.p
s=B.a([new X.hk(v,150*(u/15),16,q),O.b0,new X.hk(B.a([w,A.pnY(p,264)],s),300*(t/15),16,q)],s)
p=s}else{v=A.poA(p)
u=p.c
u.toString
u=B.O(u,C.z)
u=u==null?q:u.gP()
t=y.p
u=B.a([new X.hk(v,150*((u==null?C.x:u).W(15)/15),16,q),O.b0,w,O.b0],t)
if(x!=null)C.d.D(u,B.a([x,O.b0],t))
u.push(A.pnY(p,220))
p=u}p=B.h(p,C.k,q,C.b,C.j,0,C.c)
break A}r=G.Gt===o
if(r&&this.c){p=I.D(B.a([I.P(A.prd(p),2),A6.eJ,I.P(A.pra(p,!0),3)],y.p),C.v,q,C.b,C.j,0,q,q)
break A}if(r){p=B.h(B.a([A.prd(p),O.b0,A.pra(p,!1)],y.p),C.k,q,C.b,C.j,0,C.c)
break A}p=q}return p},
$S:29}
A.mIn.prototype={
$0(){return this.a.a.c.jU(-1)},
$S:0}
A.mIo.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.c
s.toString
s=E.dU(s)
x=t.c
x.toString
w=s.b.e.v(E.dU(x).a.e)
t=t.a.c
v=new D.e(t.b.b).qx(t.ay,!0)
t=this.b
return B.d(A9.uA(d,t,w)<=e.b?t:C.A.kN(v," \u2013 "," \u2013\n"),u,u,u,u,u,u,u,u,u,w,C.a1,u,u,u,u)},
$S:108}
A.mIp.prototype={
$0(){return this.a.a.c.jU(1)},
$S:0}
A.mIe.prototype={
$1(d){var x=this.a.a.c
return new D.e(x.b.b).ap(x.hr(this.b)[B.b_(d)-1])},
$S:208}
A.mI7.prototype={
$1(d){var x=this.a.a.c
x.fx.a2(0,this.b,d)
x.O()
return null},
$S:125}
A.mI6.prototype={
$1(d){return d.a[0].j(0,this.a)},
$S:96}
A.mP3.prototype={
$1(d){return new D.e(this.a.a.c.b.b).ap(C.h.a1(d*60))},
$S:5}
A.mJZ.prototype={
$0(){return A.mJ1(this.a)},
$S:9}
A.mJJ.prototype={
$1(d){return new A.b2F(this.a.a.c,this.b)},
$S:z+40}
A.mJI.prototype={
$1(d){var x=null
return B.a([E.BL(!1,B.d(new D.e(this.b.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),K.xe,!1,x,new A.mJf(this.a,d))],y.p)},
$S:217}
A.mJf.prototype={
$0(){var x=this.a.gaL()
x=x==null?null:x.a.c.pM(x.gcj())
if(x===!0)this.b.$1(!0)},
$S:0}
A.mKc.prototype={
$0(){return A.mNM(this.a)},
$S:9}
A.mOi.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.Jw(B.d(new D.e(w).i("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,B.a([E.acT(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.mO9(d),!1),E.BL(!1,B.d(new D.e(w).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.mOa(d))],y.p),400,x)},
$S:z+2}
A.mO9.prototype={
$0(){B.aE(this.a,!1).aP(!1)
return null},
$S:0}
A.mOa.prototype={
$0(){B.aE(this.a,!1).aP(!0)
return null},
$S:0}
A.mHF.prototype={
$0(){return this.bAM()},
bAM(){var x=0,w=B.ak(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.al(function(d,e){if(d===1)return B.ah(e,w)
for(;;)switch(x){case 0:p={}
o=v.a
p.a=o
u=v.b
t=u.c
t.toString
s=v.c
r=v.r
x=2
return B.aa(A.nze(new A.mHv(p,u,r),new A.mHw(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ai(null,w)}})
return B.aj($async$$0,w)},
$S:9}
A.mHw.prototype={
$1(d){var x=this,w=x.f
return new A.b4e(x.b,x.c,x.d,x.e,new A.mHi(x.a,w),null,w.m("b4e<0>"))},
$S(){return this.f.m("b4e<0>(c)")}}
A.mHi.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.m("~(0)")}}
A.mHv.prototype={
$1(d){var x=null
return B.a([E.BL(!1,B.d(new D.e(this.b.a.c.b.b).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.mHj(this.a,d))],y.p)},
$S(){return this.c.m("V<b>(~([0?]))")}}
A.mHj.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.mMd.prototype={
$1(d){var x=this.a
new A.mKr(x,d).$0()
x.O()
return null},
$S:z+41}
A.mKr.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.mMe.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).i("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).tH(d)},
$S:5}
A.mMf.prototype={
$1(d){var x=this.a
new A.mKq(x,d).$0()
x.O()
return null},
$S:10}
A.mKq.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.mMg.prototype={
$1(d){return d.c},
$S:z+42}
A.mMh.prototype={
$1(d){var x=this.a
new A.mLr(x,d).$0()
x.O()
return null},
$S:z+43}
A.mLr.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.mMi.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).ap(C.h.a1(d*60))},
$S:z+44}
A.mMj.prototype={
$1(d){var x=this.a
new A.mLq(x,d).$0()
x.O()
return null},
$S:10}
A.mLq.prototype={
$0(){return this.a.e=C.h.a1(this.b*60)},
$S:0}
A.mNB.prototype={
$1(d){var x,w,v,u,t,s=y.p,r=B.a([],s)
for(x=H.a1(d,0,y.l),w=J.T(x.a),x=x.b,v=new H.a2(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.N(B.Z())
t=B.a([],s)
if(u.a>0)t.push(O.b0)
t.push(u.b)
C.d.D(r,t)}return B.h(r,C.k,null,C.b,C.j,0,C.c)},
$S:73}
A.mMk.prototype={
$1(d){var x=this,w=x.a,v=x.b,u=x.d,t=x.e,s=y.p
if(d>=760)w=I.D(B.a([I.P(w.$1(B.a([v,x.c],s)),1),Ad.kB,I.P(w.$1(B.a([u,t,x.f],s)),1)],s),C.v,null,C.b,C.j,0,null,null)
else{v=B.a([v,u,t],s)
u=x.r.c
u.toString
if(!(B.U(u,C.a2,y.w).w.a.a<600))v.push(x.f)
v.push(x.c)
w=w.$1(v)}return w},
$S:68}
A.kyN.prototype={
$1(d){var x
if(d==null)return
x=this.a
x.n(new A.kyE(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.m("~(1)")}}
A.kyE.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.jrn.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gcj(),p=q.f?q.jE(r):C.dN,o=r.i("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.pA(q.a,q.b),m=B.S(2020,1,1,0,0,0,0),l=B.S(2040,12,31,0,0,0,0)
n=E.pbC($.cK(),p.u(0,"start"),m,u,o,l,q.gqA(),n)
l=r.i("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
o=q.c
m=C.p.cl(o,60)
o=C.p.a7(o,60)
o=E.oFE(p.u(0,"end"),l,new A.jrg(t),new P.eB(m,o,0))
m=r.i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
l=B.a([],y.v)
for(x=y.m,w=0;w<3;++w){v=G.bo[w]
l.push(new E.CX(v.a,D.am(v.b,s),x))}s=E.hwQ(l,m,new A.jrh(t),q,y.N)
q=r.i("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
m=r.i("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,W.jk,o,W.jk,s,W.jk,E.OZ(C.am,!1,u,!0,p.u(0,"note"),u,u,m,u,q,u,5,2,!1,new A.jri(t),u,u,u,u)],y.p),C.k,u,C.b,C.f,0,C.c)},
$S:63}
A.jrg.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gcj()
new A.jqM(x,d).$0()
w.O()}},
$S:z+4}
A.jqM.prototype={
$0(){var x=this.b
return this.a.gcj().c=x.a*60+x.b},
$S:0}
A.jrh.prototype={
$1(d){var x=this.a,w=x.gcj()
new A.jqL(x,d).$0()
w.O()
return null},
$S:1}
A.jqL.prototype={
$0(){return this.a.gcj().d=this.b},
$S:0}
A.jri.prototype={
$1(d){var x=this.a,w=x.gcj()
new A.jqK(x,d).$0()
w.O()
return null},
$S:1}
A.jqK.prototype={
$0(){return this.a.gcj().e=this.b},
$S:0}
A.n6k.prototype={
$1(d){var x=this.a
return x.iu(new A.n5I(x,d))},
$S:68}
A.n5I.prototype={
$0(){return A.qkn(this.a,this.b)},
$S:29}
A.n0M.prototype={
$1(d){return D.am(d.b,this.a.a.c.b.b)},
$S:z+45}
A.n0L.prototype={
$2(d,e){return A.qjK(this.a,e)},
$S:z+46}
A.n0N.prototype={
$1(d){return d.y},
$S:z+1}
A.n0O.prototype={
$0(){return this.a.bo(G.cw)},
$S:0}
A.n0P.prototype={
$0(){return this.a.bo(G.eW)},
$S:0}
A.n0A.prototype={
$0(){return this.a.d2(this.b)},
$S:0}
A.n0B.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=this.a,l=new D.e(m.a.c.b.b).i("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),k=B.a([],y.p)
if(J.fB(m.a.c.ax.a[0]))k.push(E.AH(n,n,!1,n,B.d(new D.e(m.a.c.b.b).i("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n))
else{x=B.a([],y.T)
for(w=J.T(m.a.c.ax.a[0]),v=this.b,u=e.b;w.B();){t=w.gF()
s=m.a.c
r=s.b.b
q=t.a
s=new D.e(r).le(t,s.aN(q[3]))
if(v)r=n
else{r=m.a.c.b.b
p=q[0]
u.toString
p=new D.e(r).mT(p,u)
r=p}p=m.a
if(v){p=p.c.b.b
o=D.am(q[4],p)
q=q[0]
u.toString
q=o+"\n"+new D.e(p).mT(q,u)}else{p=p.c.b.b
p=D.am(q[4],p)
q=p}x.push(new E.ad0(s,q,r))}k.push(new B.n(C.ck,new E.bZQ(x,B7.ld),n))}return new A.AY(l,k,n)},
$S:z+47}
A.n0R.prototype={
$3$level(d,e,f){var x=f?A4.hO:A4.ob,w=this.a
w=B.bO([0,new Ak.ys(w),1,AE.Wy,2,new Ak.ys(w)],y.S,y.bA)
return Aj.n3(null,B.a([new Aj.hb(null,null,B.a([d,C.ae,e],y.p))],y.Y),w,A4.e8,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:197}
A.mYU.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.mZP.prototype={
$0(){var x,w,v,u,t,s,r,q,p,o,n,m=this.a,l=m.c
l.toString
x=new D.e(m.a.c.b.b).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
w=B.a([],y.B)
for(v=this.b,u=v.length,t=y.s,s=this.c,r=0;r<v.length;v.length===u||(0,B.A)(v),++r){q=v[r]
p=m.a.c
o=p.b.b
n=D.am(q.b,o)
o=s?new D.e(o).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(o).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
w.push(new E.Jv(n,new A.n_q(m,q),null,o,B.a([p.bl(q.d)],t),null))}return E.cK1(l,w,x)},
$S:0}
A.n_q.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oX(this.b.a)
x.ax=w.gfA()
x.O()
return null},
$S:0}
A.mYG.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.aa:d.dK(s.a)
x=new D.e(t).oH(s)
u=new D.e(u.a.c.b.b).pl(x)
t=w.e
t=w.d?t.e:t.f
return B.J(v,v,v,new B.a6(C.C,v,v,B.js(B.d(x,N.jM,v,1,v,v,v,v,v,v,w.c.a.cS(t,AC.ab),v,v,v,v,v),C.U),v),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.n,v)},
$S:98}
A.mYV.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.a.c,s=e.b
s.toString
x=t.qh(s)
A:{if(x!=null){t=x.b
s=x.a
w=C.h.E(t/s,0,1)
u=u.a.c.b.b
s=new B.n(AR.dW,B.h(B.a([new E.aJt(w,new D.e(u).i("Time against estimate","\u0627\u0644\u0648\u0642\u062a \u0645\u0642\u0627\u0628\u0644 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u306b\u5bfe\u3059\u308b\u6642\u9593","Zeit gegen\xfcber Sch\xe4tzung"),v),B.d(new D.e(u).pJ(t,s),v,v,v,v,v,v,v,v,v,this.b.r.v(this.c.f),v,v,v,v,v)],y.p),C.k,v,C.b,C.j,6,C.c),v)
u=s
break A}u=C.ae
break A}return u},
$S:128}
A.mYW.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:90}
A.mYX.prototype={
$2(d,e){var x,w,v,u,t=this,s=null
if(t.a){x=t.b.a.c
w=x.b.b
x=E.BL(!1,B.d(new D.e(w).i("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),F.eJt,!1,Ai.iu,x.gp7())
v=t.c.length===0?s:t.d
u=Ah.v3(x,s,s,6,E.km(B.d(new D.e(w).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),F.eJz,!1,Ai.iL,v,!1),8)}else{x=t.c.length===0?s:t.d
u=E.BL(!1,B.d(new D.e(t.b.a.c.b.b).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),F.eJo,!1,s,x)}x=e.d<1/0?C.ad:C.Q
return new B.u(t.e,s,B.h(B.a([new I.au(1,x,t.f,s),T.av,u],y.p),C.k,s,C.b,C.f,0,C.c),s)},
$S:33}
A.n1J.prototype={
$0(){return this.a.bo(G.cw)},
$S:0}
A.n1K.prototype={
$0(){return this.a.bo(G.eW)},
$S:0}
A.n1I.prototype={
$2(d,e){var x,w,v=this,u=null,t=v.a,s=y.p,r=B.a([],s),q=v.b,p=q.c
p.toString
p=B.O(p,C.z)
p=p==null?u:p.gP()
if((p==null?C.x:p).W(15)/15>=1.2){p=q.c
p.toString
p=B.O(p,C.z)
p=p==null?u:p.gP()
p=t/((p==null?C.x:p).W(15)/15)<300}else p=!1
x=v.c
w=v.d
if(p)r.push(B.h(B.a([x,T.av,w],s),C.k,u,C.b,C.j,0,C.c))
else{p=v.e
r.push(new AI.en(I.D(B.a([new B.u(p,u,x,u),Ab.aB,new B.u(p,u,w,u)],s),C.k,u,C.b,C.j,0,u,u),u))}r.push(T.av)
if(e.d<1/0)r.push(I.P(v.f,1))
else{s=q.c
s.toString
s=B.O(s,C.z)
s=s==null?u:s.gP()
r.push(new B.u(u,140*Math.min((s==null?C.x:s).W(15)/15,1.5),v.f,u))}return new B.u(t,u,B.h(r,C.k,u,C.b,C.j,0,C.c),u)},
$S:33}
A.mXs.prototype={
$0(){var x=this.b
return this.a.a.c.iN(B.a([x.a],y.s),!x.y)},
$S:0}
A.mXr.prototype={
$1(d){},
$S:26}
A.ngL.prototype={
$2(d,e){return d>e?d:e},
$S:43}
A.ngM.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=this,a1=null,a2=B.a([],y.s)
for(x=a0.a,w=x.c,v=a0.b,u=w.a===G.a5,t=0;t<7;++t){s=B.S(B.ag(v),B.ao(v),B.aB(v)+t,0,0,0,0)
a2.push(u?G.cl[B.b_(s)-1]:w.gcC()[B.b_(s)-1])}s=a0.c
r=C.d.c2(a2,new A.ngF(a3,s,a4.b/7))
a2=y.p
q=B.a([],a2)
for(x=H.a1(x.d,0,y.S),p=J.T(x.a),x=x.b,o=new H.a2(p,x),n=a0.e,m=n.f,l=y.O,k=a0.d,n=n.e;o.B();){j=o.c
j=j>=0?new B.v(x+j,p.gF()):B.N(B.Z())
t=j.a
i=j.b
j=B.S(B.ag(v),B.ao(v),B.aB(v)+t,0,0,0,0)
j=w.gcC()[B.b_(j)-1]
h=w.ap(i)
g=B.S(B.ag(v),B.ao(v),B.aB(v)+t,0,0,0,0)
f=$.cK()
g=g.a===f.a&&g.b===f.b&&g.c===f.c
if(r){e=B.S(B.ag(v),B.ao(v),B.aB(v)+t,0,0,0,0)
e=(u?G.cl[B.b_(e)-1]:w.gcC()[B.b_(e)-1])[0]}else{e=B.S(B.ag(v),B.ao(v),B.aB(v)+t,0,0,0,0)
e=u?G.cl[B.b_(e)-1]:w.gcC()[B.b_(e)-1]}d=B.S(B.ag(v),B.ao(v),B.aB(v)+t,0,0,0,0)
g=B.h(B.a([new I.bw(1,C.ad,new A.dJI(t,i/k,g,a1),a1),A2.eK,new B.K(e,a1,s.v(d.a===f.a&&d.b===f.b&&d.c===f.c?n:m),a1,C.a1,a1,a1,a1,a1,a1,1,a1,a1,a1,a1,a1,new H.ay("today-day-label-"+t,l))],a2),C.k,a1,C.b,C.j,0,C.c)
q.push(new I.bw(1,C.ad,new B.dk(new B.h2(a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,j+", "+h,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,C.n,a1,a1,a1,a1),!1,!1,a1,!0,!1,g,a1),a1))}return I.D(q,C.i,a1,C.b,C.j,0,a1,a1)},
$S:z+48}
A.ngF.prototype={
$1(d){return A9.uA(this.a,d,this.b)>this.c-2},
$S:20}
A.j6R.prototype={
$2(d,e){var x,w,v,u,t,s=null,r=C.h.E(e.b*0.45,6,18),q=e.d-1,p=this.a,o=q*C.h.E(p.d,0,1),n=o<2,m=B.a([],y.p)
for(x=this.b,w=x.w,v=0;v<4;++v)m.push(new B.ky(0,q*v/4,0,s,s,s,new B.aG(w,!0,Am.n9,s),s))
q=x.r
m.push(B.dA(0,new B.aG(q,!0,Am.n9,s),s,s,0,0,s,s))
w=n?3:1
if(!n)q=p.e?x.x:x.f
x=n?2:Math.min(r/2,4)
u=n?2:0
x=AH.A9(new B.an(u,u),new B.an(x,x))
u=n?4:r
t=n?4:o
m.push(new B.a6(AB.bj,s,s,new B.n(new B.L(0,0,0,w),new B.af(new B.at(q,s,s,x,s,s,s,C.W),C.S,new B.u(u,t,s,s),new H.ay("today-day-slot-"+p.c,y.O)),s),s))
return new B.ab(C.L,s,C.Y,C.l,m,s)},
$S:144}
A.nn3.prototype={
$1(d){return new E.ad1(d,null)},
$S:z+51}
A.nmM.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.Jw(B.d(new D.e(w).i("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(w).i("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.a([E.acT(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.nmx(d),!1),E.km(B.d(new D.e(w).i("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.nmy(d),!1),E.BL(!1,B.d(new D.e(w).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.nlL(d))],y.p),400,x)},
$S:z+2}
A.nmx.prototype={
$0(){B.aE(this.a,!1).aP(null)
return null},
$S:0}
A.nmy.prototype={
$0(){B.aE(this.a,!1).aP(!1)
return null},
$S:0}
A.nlL.prototype={
$0(){B.aE(this.a,!1).aP(!0)
return null},
$S:0}
A.nnK.prototype={
$0(){return this.a.bo(this.b)},
$S:0}
A.nnW.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=p.c
o.toString
x=y.w
o=B.U(o,C.a2,x).w.a.a<600?16:24
w=Math.floor(Math.max(0,Math.min(e.b-2*o,r.b)))
o=p.c
o.toString
o=B.U(o,C.a2,x).w.a.a<600?16:24
v=p.c
v.toString
if(B.U(v,C.a2,x).w.a.a<600)v=8
else{v=p.c
v.toString
v=B.U(v,C.a2,x).w.a.a<600?16:24}u=r.c
if(u){t=p.c
t.toString
t=B.U(t,C.a2,x).w.a.a<600?16:24}else t=0
s=p.c
s.toString
if(B.U(s,C.a2,x).w.a.a<600)p=16
else{p=p.c
p.toString
p=B.U(p,C.a2,x).w.a.a<600?16:24}x=B.U(d,C.b_,x).w
u=u?C.aR:C.L
return I.a7(new B.a6(u,q,q,new B.u(w,q,r.d.$1(w),q),q),C.l,q,C.t,q,q,new B.ae(o,v,t,p+x.r.d),q,q,q,!1,C.y)},
$S:z+9}
A.njP.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a,r=s.c
r.toString
x=y.w
r=B.U(r,C.a2,x).w.a.a<600?16:24
w=Math.floor(Math.max(0,Math.min(e.b-2*r,u.b)))
r=s.c
r.toString
r=B.U(r,C.a2,x).w.a.a<600?16:24
v=u.c
if(v){s=s.c
s.toString
s=B.U(s,C.a2,x).w.a.a<600?16:24}else s=0
x=v?C.I:C.C
return new B.n(new B.ae(r,0,s,0),new B.a6(x,t,t,new B.u(w,t,new B.a6(C.aL,t,t,u.d,t),t),t),t)},
$S:135}
A.nln.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Settings",g="Add entry",f="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",e="\u8a18\u9332\u3092\u8ffd\u52a0",d="Eintrag hinzuf\xfcgen",a0="Fieldwork Studio",a1=this.a,a2=a1.a.c
if(!a2.f){a2=a2.b.b
x=B.d(new D.e(a2).i("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return H.ek(!0,B.R(I.a7(E.acZ(B.a([E.BL(!1,B.d(new D.e(a2).i("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i,new A.nk3(a1))],y.p),F.eJv,i,x,K.aiB),C.l,i,C.t,i,i,new B.L(24,24,24,24),i,i,i,!1,C.y),i,i),!0,!1,C.J,!0,!0)}w=a2.aN("maya")
a2=y.w
x=B.U(a3,C.a2,a2).w.a.a
if(x<600)x=U.bv
else x=x<1024?U.cM:U.c_
v=x===U.bv
x=B.a([],y.V)
for(u=H.a1(B.a([new B.v(a1.z,S.aM),new B.v(a1.Q,S.by),new B.v(a1.as,S.by),new B.v(a1.at,S.aM)],y.U),0,y.b),t=J.T(u.a),u=u.b,s=new H.a2(t,u);s.B();){r=s.c
r=r>=0?new B.v(u+r,t.gF()):B.N(B.Z())
q=r.a
p=r.b
r=a1.a.c.b.b
x.push(new E.ad2(p.a,new B.K(new D.e(r).gkI()[q].a,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.K(new D.e(r).gkI()[q].b,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),p.b))}u=a1.a.c
t=u.dx
s=B.a([],y.E)
for(o=0;o<5;++o){n=G.bJ[o]
r=n.a
m=F.aR2[r]
A:{if(G.eW===n&&v){r=new D.e(a1.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Stunden")
break A}if(G.l1===n&&v){r=new D.e(a1.a.c.b.b).i(h,"\u0627\u0644\u0636\u0628\u0637","\u8a2d\u5b9a","Optionen")
break A}l=new D.e(a1.a.c.b.b)
r=[l.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),l.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),l.i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),l.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),l.i(h,"\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][r]
break A}s.push(new E.aJn(new E.j0(m,i,i,i,i),r))}r=a1.a.c
m=r.r
r=r.ch==null&&r.Q==null
a2=B.U(a3,C.a2,a2).w.a.a
if(a2<600)a2=U.bv
else a2=a2<1024?U.cM:U.c_
l=a1.a
if(a2===U.c_){a2=A.mJR(a1)
a2=E.BL(!1,B.d(new D.e(l.c.b.b).i(g,f,e,d),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),K.xe,!1,i,a2)}else{a2=l.c.b.b
l=new D.e(a2).i(g,f,e,d)
a2=new D.e(a2).i(g,f,e,d)
l=E.dd7(E.Jx(!1,K.xe,A.mJR(a1),i,a2,!1),l)
a2=l}l=A.bDz(w)
k=B.d(w,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
j=a1.a.c
k=E.AH(new AD.aVK(4,18,new E.Ju(l,24,i,i),i),new A.nk4(a1),!1,B.d(new D.e(j.b.b).i(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),k,i)
switch(j.r.a){case 0:l=A.ql5(a1)
break
case 1:l=A.qh_(a1)
break
case 2:l=A.qbg(a1)
break
case 3:l=A.qhU(a1)
break
case 4:l=A.qhG(a1)
break
default:l=i}return E.pbY(new E.bk8(s,m.a,new A.nk5(a1),new A0.fg(l,i),i,F.eFz,a2,k,r,i),u.gqC(),t,x)},
$S:147}
A.nk3.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.e_(G.bk)
return null},
$S:0}
A.nk5.prototype={
$1(d){return this.a.bo(G.bJ[d])},
$S:2}
A.nk4.prototype={
$0(){return this.a.bo(G.l1)},
$S:0}
A.nva.prototype={
$1(d){return d.length!==0},
$S:20}
A.nuT.prototype={
$1(d){return(d.length===0?C.dd:new B.hE(d)).gah(0).toUpperCase()},
$S:12}
A.kFW.prototype={
$1(d){return d.a===this.a.c},
$S:112}
A.lWk.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.gfV(),s=t.b,r=B.U(d,v,y.w).w,q=s.d
if(q==null){q=B.O(d,C.z)
q=q==null?v:q.gP()
if(q==null)q=C.x}else q=new B.c1(q)
q=r.qf(!0,q)
r=E.oQb(s.r,s.f,C.a8)
x=E.oQb(s.r,s.f,C.G)
w=v
switch(s.a.a){case 0:break
case 1:w=C.a8
break
case 2:w=C.G
break}return B.fJ(E.pbs(w,new A.lWj(u,s),x,!1,new A.cD7(t,u.e),new B.lJ(s.b.b,v,v),v,N.il,r,"Stint"),q)},
$S:364}
A.lWj.prototype={
$2(d,e){var x,w,v,u=this.a,t=B.av(y.cl,y.aI)
for(x=[!1,!0],w=0;w<2;++w){v=x[w]
t.a2(0,new B.cM(C.d1,!v,!1,!1,v,C.aS),new A.lWh(u))}e.toString
return new M.hV(this.b,Ay.FF(new At.hg(t,e,null),new A.lWi(u)),null)},
$S:z+34}
A.lWi.prototype={
$0(){var x=this.a.e.gaL()
return x==null?null:x.iK()},
$S:0}
A.lWh.prototype={
$0(){var x=this.a.e.gaL()
return x==null?null:x.hB()},
$S:0};(function installTearOffs(){var x=a._instance_0u,w=a.installInstanceTearOff,v=a._instance_1u
var u
x(u=A.cec.prototype,"gj_","ce",8)
w(u,"gl3",0,0,null,["$1","$0"],["dt","l4"],38,0,0)
v(u,"gcH9","cHa",50)
x(u=A.bCZ.prototype,"giR","eo",8)
v(u,"gkG","d2",49)
x(u,"gir","hB",3)
x(u,"gln","iK",3)})();(function inheritance(){var x=a.inheritMany
x(B.k,[A.cdV,A.b6f,A.b4e,A.b2F,A.c3J,A.cD7])
x(B.l,[A.cec,A.eLg,A.cow,A.cet,A.bCZ,A.ezR])
x(B.dX,[A.jh3,A.jh4,A.jgr,A.jom,A.jnI,A.jmC,A.jmF,A.ndN,A.ndF,A.ncf,A.nch,A.kOC,A.kOf,A.kMF,A.kKr,A.kIY,A.mC_,A.mBL,A.mBI,A.mAm,A.myL,A.mxi,A.mwM,A.mt8,A.mt9,A.msz,A.mrQ,A.nrj,A.mIo,A.mMi,A.jrn,A.n0L,A.n0B,A.mYV,A.mYW,A.mYX,A.n1I,A.ngL,A.ngM,A.j6R,A.nnW,A.njP,A.nln,A.lWk,A.lWj])
x(B.d7,[A.jj6,A.jj7,A.jgq,A.jir,A.jms,A.jmt,A.jjd,A.jje,A.jmu,A.jmD,A.jmv,A.jmy,A.jmA,A.jmB,A.jmE,A.jjc,A.ncg,A.kP8,A.kPP,A.kP_,A.kMJ,A.kMI,A.kMG,A.kMH,A.kLZ,A.kHG,A.kGC,A.kGt,A.kKD,A.kIV,A.kIX,A.kHO,A.kLv,A.llF,A.llv,A.llw,A.mD3,A.mCV,A.mCe,A.mAD,A.mAC,A.mAA,A.mAB,A.mwB,A.mv6,A.myE,A.mxo,A.myG,A.mxn,A.myH,A.mxm,A.myI,A.mxl,A.myJ,A.mxk,A.mzS,A.myK,A.mlq,A.mmm,A.mmn,A.mvZ,A.mAb,A.mAc,A.mth,A.mq0,A.moC,A.mq1,A.moB,A.mq2,A.moA,A.mq4,A.moz,A.mq5,A.moy,A.mq6,A.mox,A.mq7,A.mow,A.msa,A.mrh,A.ms9,A.mri,A.nAb,A.nAc,A.nzE,A.mOK,A.mOA,A.mIe,A.mI7,A.mI6,A.mP3,A.mJJ,A.mJI,A.mOi,A.mHw,A.mHi,A.mHv,A.mMd,A.mMe,A.mMf,A.mMg,A.mMh,A.mMj,A.mNB,A.mMk,A.kyN,A.jrg,A.jrh,A.jri,A.n6k,A.n0M,A.n0N,A.n0R,A.mYU,A.mYG,A.mXr,A.ngF,A.nn3,A.nmM,A.nk5,A.nva,A.nuT,A.kFW])
x(B.dY,[A.jhO,A.jhP,A.jfI,A.ji3,A.jmx,A.jmz,A.jjK,A.nev,A.neR,A.kHh,A.kGD,A.kIW,A.kHN,A.kHP,A.kLa,A.muW,A.mur,A.myF,A.mxj,A.mlr,A.mls,A.mkE,A.mlt,A.mmo,A.mm5,A.mmp,A.mmq,A.mwk,A.mw8,A.mvA,A.mw_,A.muA,A.mqU,A.mrR,A.mrS,A.nzF,A.mOB,A.mIn,A.mIp,A.mJZ,A.mJf,A.mKc,A.mO9,A.mOa,A.mHF,A.mHj,A.mKr,A.mKq,A.mLr,A.mLq,A.kyE,A.jqM,A.jqL,A.jqK,A.n5I,A.n0O,A.n0P,A.n0A,A.mZP,A.n_q,A.n1J,A.n1K,A.mXs,A.nmx,A.nmy,A.nlL,A.nnK,A.nk3,A.nk4,A.lWi,A.lWh])
x(B.i,[A.dSh,A.cfr,A.ciD,A.cvK,A.brS,A.cqm,A.eLX,A.dJI,A.a_O,A.AY,A.Kb,A.bxd])})()
B.cw(b.typeUniverse,JSON.parse('{"cdV":{"k":[],"b":[]},"b6f":{"k":[],"b":[]},"brS":{"i":[],"b":[]},"b4e":{"k":[],"b":[]},"b2F":{"k":[],"b":[]},"cet":{"l":["b2F"]},"bCZ":{"l":["cD7"]},"AY":{"i":[],"b":[]},"c3J":{"k":[],"b":[]},"cD7":{"k":[],"b":[]},"cec":{"l":["cdV"]},"dSh":{"i":[],"b":[]},"cfr":{"i":[],"b":[]},"eLg":{"l":["b6f"]},"ciD":{"i":[],"b":[]},"cvK":{"i":[],"b":[]},"cow":{"l":["b4e<1>"]},"cqm":{"i":[],"b":[]},"eLX":{"i":[],"b":[]},"dJI":{"i":[],"b":[]},"a_O":{"i":[],"b":[]},"Kb":{"i":[],"b":[]},"bxd":{"i":[],"b":[]},"ezR":{"l":["c3J"]}}'))
var y=(function rtii(){var x=B.M
return{h:x("f2"),k:x("aW"),D:x("e7"),J:x("o<fW>"),L:x("o<dK>"),B:x("o<Jv>"),r:x("o<Yl>"),j:x("o<SU>"),E:x("o<aJn>"),x:x("o<Yn>"),v:x("o<CX<m>>"),M:x("o<CX<e4>>"),Q:x("o<CX<e5>>"),Z:x("o<acY>"),g:x("o<OY>"),T:x("o<ad0>"),q:x("o<wb<ex>>"),F:x("o<wb<eC>>"),V:x("o<ad2>"),e:x("o<cB>"),c:x("o<dj>"),C:x("o<eq>"),U:x("o<+(dN<l<k>>,k5)>"),K:x("o<+glyph,label,run(kn,m,~())>"),s:x("o<m>"),Y:x("o<hb>"),p:x("o<b>"),n:x("dK"),d:x("ar<fD>"),z:x("ar<l<k>>"),f:x("ar<cet>"),t:x("ar<bCZ>"),a:x("V<m>"),w:x("f1"),W:x("SV<ex>"),o:x("SV<eC>"),m:x("CX<m>"),P:x("CX<e4>"),a3:x("CX<e5>"),b0:x("Ea"),R:x("wb<ex>"),u:x("wb<eC>"),A:x("aJC<m>"),b:x("+(dN<l<k>>,k5)"),_:x("+date,end,id,note,project,start(aW,w,m,+(m,m,m,m),m,w)"),cl:x("ha"),aa:x("el"),I:x("fl<aW>"),N:x("m"),bA:x("qq"),G:x("br"),cL:x("e4"),b3:x("e5"),aF:x("mv<m>"),O:x("ay<m>"),bw:x("aT<m>"),l:x("b"),y:x("z"),i:x("q"),S:x("w"),X:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){var x=a.makeConstList
F.czz=new B.ae(0,0,0,8)
F.cAF=new B.ae(16,18,16,12)
F.aiw=new E.kn("M3 6h.5M8 6h13M3 12h.5M8 12h13M3 18h.5M8 18h13",!1)
F.a2C=new E.kn("M3 6a1 1 0 0 1 1-1h5l2 2h9a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1Z",!1)
F.eIZ=new E.kn("M3 7h3m5 0h10M3 17h10m5 0h3M11 7a2.5 2.5 0 1 1-5 0 2.5 2.5 0 1 1 5 0M18 17a2.5 2.5 0 1 1-5 0 2.5 2.5 0 1 1 5 0",!1)
F.aR2=x([K.b3R,F.aiw,F.a2C,K.PV,F.eIZ],B.M("o<kn>"))
F.eFz=new B.n(B3.ok,Az.Rk,null)
F.b3M=new E.kn("M6 3h8l5 5v13H6ZM14 3v5h5M9 13h6M9 17h6",!1)
F.b3N=new E.kn("M4 5h16v14H4ZM4 16l5-5 5 5 2-2 4 4M17 9a1.5 1.5 0 1 1-3 0 1.5 1.5 0 1 1 3 0",!1)
F.eJ_=new E.kn("M10 2h4M12 14V9M20 14a8 8 0 1 1-16 0 8 8 0 1 1 16 0",!1)
F.eJ2=new E.kn("M3 6h18v14H3ZM9 6V3h6v3M3 11q9 4 18 0M12 12v3",!1)
F.b3S=new E.kn("M10 4H5a1 1 0 0 0-1 1v14a1 1 0 0 0 1 1h5M15 8l4 4-4 4M19 12H9",!0)
F.eJe=new E.kn("M15 6v12a3 3 0 1 0 3-3H6a3 3 0 1 0 3 3V6a3 3 0 1 0-3 3h12a3 3 0 1 0-3-3",!1)
F.eJf=new E.kn("M3 6h18M9 6V3h6v3M6 6l1 15h10l1-15M10 10v7m4-7v7",!1)
F.eJh=new E.kn("M20 12a8 8 0 1 1-2.34-5.66M20 3v4h-4",!1)
F.eJj=new E.j0(K.b3T,null,null,null,null)
F.eJ1=new E.kn("M6 3h8l5 5v13H6ZM14 3v5h5",!1)
F.eJl=new E.j0(F.eJ1,null,null,null,null)
F.eJd=new E.kn("M5 3h11l3 3v14a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1ZM8 3v5h7V3M8 21v-7h8v7",!1)
F.b3Z=new E.j0(F.eJd,null,null,null,null)
F.eIY=new E.kn("M7 4v16l13-8Z",!1)
F.eJo=new E.j0(F.eIY,null,null,null,null)
F.eJp=new E.j0(K.b3O,null,null,null,null)
F.b4_=new E.j0(K.PV,null,null,null,null)
F.eJq=new E.j0(K.PW,null,null,null,null)
F.eJr=new E.j0(F.a2C,null,null,null,null)
F.eJb=new E.kn("M3 5h18M6 12h12m-9 7h6",!1)
F.eJs=new E.j0(F.eJb,null,null,null,null)
F.eJ9=new E.kn("M6 6h12v12H6Z",!1)
F.eJt=new E.j0(F.eJ9,null,null,null,null)
F.b40=new E.j0(K.a2B,null,null,null,null)
F.eJ0=new E.kn("M4 5h16v11H9l-5 4Z",!1)
F.eJu=new E.j0(F.eJ0,null,null,null,null)
F.b41=new E.j0(F.aiw,null,null,null,null)
F.eJv=new E.j0(F.b3S,null,null,null,null)
F.eJg=new E.kn("M3 3l18 18M17.5 18H7a4 4 0 0 1-.6-8A6 6 0 0 1 9 6.3M13 6a6 6 0 0 1 4.6 4.4A4 4 0 0 1 20.8 16",!1)
F.eJw=new E.j0(F.eJg,null,null,null,null)
F.eJ6=new E.kn("M4 11V9a3 3 0 0 1 3-3h13m-3-3 3 3-3 3M20 13v2a3 3 0 0 1-3 3H4m3-3-3 3 3 3",!1)
F.eJz=new E.j0(F.eJ6,null,null,null,null)
F.eJS=new E.aJw(null,26,null)
F.eJU=new E.acX(24,null,null)
F.fRM=new A.Kb(24,F.b4_,null)
F.fRS=new A.Kb(40,F.b41,AV.pW)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"r0Q","pPL",()=>{var w,v=B.a([],B.M("o<ee>"))
for(w=0;w<6;++w)v.push(K.afV[w].gR0())
return v})
x($,"qYs","pO9",()=>{var w,v,u,t,s=B.a([],B.M("o<pw>"))
for(w=$.pPL(),v=w.length,u=0;u<w.length;w.length===v||(0,B.A)(w),++u){t=w[u]
s.push(M.x_(t.a,C.d.gah(t.c),t.b))}return s})})()};
(a=>{a["1NN2Y+PnxtIrKnRMibx0zipnris="]=a.current})($__dart_deferred_initializers__);