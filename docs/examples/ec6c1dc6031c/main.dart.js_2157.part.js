((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A7,Y,A8,Aw,Ax,Ay,H,Az,A9,AA,A3,AB,AC,Z,AD,W,D,AE,AF,A={
q9c(d){var x=null
return H.ek(!1,Ar.mD(B.J(x,x,x,B.lK(C.l,x,d.r,C.cW,B.mx(),new A.kO6(d),x,x,C.er,!1,x,C.ev),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),new A.kNr(d),y.H),!0,!1,C.J,!0,!0)},
pkH(d){var x="Projects",w="\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639",v="Projekte",u=d.a.c,t=u.b.b,s=new D.e(t).i(x,w,"\u30d7\u30ed\u30b8\u30a7\u30af\u30c8",v)
u=u.z
return new E.a4C(B.a([new E.OU(new D.e(t).i(x,w,"\u30d7\u30ed\u30b8\u30a7\u30af\u30c8",v),null),new E.OU(new D.e(t).i("Team","\u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0","Team"),null)],y.g),u.a,new A.kKh(d),s,null)},
pkZ(d){var x=null,w=B.d(new D.e(d.a.c.b.b).i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),v=d.c
v.toString
v=B.U(v,C.a2,y.w).w.a.a<600?16:24
return new E.a4y(w,x,B.a([d.gfJ()],y.p),!0,v,x)},
pjT(d,e){return B.h(B.a([A.pkZ(d),I.P(H.ek(!0,d.vQ(new A.kG1(d,e)),!0,!1,C.J,!0,!1),1)],y.p),C.k,null,C.b,C.j,0,C.c)},
pjq(d,e,f){var x,w,v,u,t,s=d.a.c
s=new D.e(s.b.b).qo(As.v1(s,e.a))
x=B.a([],y.p)
for(w=e.r,v=w.length,u=0;u<v;++u){t=w[u]
x.push(new E.Jr(A.bDt(d.a.c.aN(t)),32,null,null))}return E.p9u(x,f,s,32)},
q8f(d,e,f){return new H.bZ(E.p9H(new A.kEP(d,e),f),new H.ax("person-"+e,y.O))},
pkg(d,e,f){return new B.aY(new A.kIN(d,e,f),null,d.gfp(),null)},
q8N(d){return B.h(B.a([A.pkZ(d),I.P(H.ek(!0,d.AX(new A.kJO(d),1136),!0,!1,C.J,!0,!1),1)],y.p),C.k,null,C.b,C.j,0,C.c)},
q80(d,e){var x,w=d.a.c.fd(e)
A:{if(w!=null){x=d.a.c.b.b
x=new D.e(x).mC(D.am(w.b,x))
break A}x=new D.e(d.a.c.b.b).i("No timer running","\u0644\u0627 \u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u306f\u6b62\u307e\u3063\u3066\u3044\u307e\u3059","Kein Timer l\xe4uft")
break A}return x},
pmE(d){var x,w,v,u,t=null,s=V.wl(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=new D.e(s).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(s).ap(r)
w=q===0
v=w?t:new D.e(d.a.c.b.b).ap(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=S.ea
break A}u=S.fh
break A}s=A.oDK(v,w?t:new D.e(d.a.c.b.b).i("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),t,x,u,s)
x=d.a.c.b.b
v=new D.e(x).i("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).ap(p)
return B.a([s,A.oDK(t,t,new D.e(d.a.c.b.b).qm(o),v,t,x)],y.Z)},
qaF(d){var x,w,v,u=null,t=d.a.c.glB().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).i("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).qO(x.gr_(),t)
x=A.oDK(u,u,new D.e(d.a.c.b.b).i("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x)
break A}return x},
plH(d,e,f){var x,w=null,v=d.c
v.toString
v=E.dT(v)
x=d.c
x.toString
x=B.a([B.J(w,w,w,B.d(e,w,w,w,w,w,w,w,w,w,v.b.e.v(E.dT(x).a.e),w,w,w,w,w),!1,w,w,w,w,w,!1,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.n,w),T.au],y.p)
C.d.D(x,f)
return new E.SO(B.h(x,C.k,w,C.b,C.j,0,C.c),L.b5,w)},
qaN(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=V.wk(d.a.c),t=d.a.c,s=t.b.b
return A.plH(d,new D.e(s).i(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),B.a([new E.bZh(u.c,u.a,u.b,new D.e(s).i(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new A.ljW(d),V.v2(t),null)],y.p))},
pm1(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e="Estimate and actual time",d="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",a0="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",a1="Gesch\xe4tzte und tats\xe4chliche Zeit",a2=a3.c
a2.toString
a2=E.dT(a2)
x=a3.c
x.toString
w=a2.b.r.v(E.dT(x).a.f)
x=new D.e(a3.a.c.b.b).i(e,d,a0,a1)
a2=y.p
v=B.a([],a2)
u=a3.a.c.glB().length
t=a3.a
if(u===0)v.push(B.d(new D.e(t.c.b.b).i("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),f,f,f,f,f,f,f,f,f,w,f,f,f,f,f))
else{u=t.c
t=u.b.b
s=B.d(new D.e(t).i("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit."),f,f,f,f,f,f,f,f,f,w,f,f,f,f,f)
t=new D.e(t).i(e,d,a0,a1)
u=V.wj(u)
r=B.a([],y.c)
for(q=V.wi(a3.a.c),p=q.length,o=y.e,n=0;n<q.length;q.length===p||(0,B.B)(q),++n){m=q[n]
l=B.a([],o)
for(k=m.b,j=k.length,i=0;i<k.length;k.length===j||(0,B.B)(k),++i){h=k[i]
g=h.b
if(g!=null)l.push(new P.cB(h.a/60,g/60))}r.push(new P.dj(m.a,l))}C.d.D(v,B.a([s,T.au,E.p9Q(new A.ljM(a3),new A.ljN(a3),a4,t,u,r)],a2))}return A.plH(a3,x,v)},
qeV(d){var x=null
return Ar.mD(H.ek(!1,B.J(x,x,x,B.lK(C.l,x,d.f,C.cW,B.mx(),new A.mB8(d),x,x,C.er,!1,x,C.ev),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),!0,!1,C.J,!0,!0),new A.mBh(d),y.H)},
poq(d){return new A.mt9(d)},
poU(d){var x
d.e.fT(L.dx)
x=d.a.c
new A.muP().$1(x.c)
x.O()},
ml_(d){var x=0,w=B.ak(y.H)
var $async$ml_=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:x=2
return B.aa(d.bP(),$async$ml_)
case 2:if(f&&d.c!=null)d.a.c.nQ()
return B.ai(null,w)}})
return B.aj($async$ml_,w)},
qdL(d){return new A.msF(d)},
qe8(d){return new A.mtk(d)},
mvj(d,e){var x=0,w=B.ak(y.H),v,u
var $async$mvj=B.al(function(f,g){if(f===1)return B.ah(g,w)
for(;;)switch(x){case 0:x=e===G.dP&&d.a.c.ch!=null?3:4
break
case 3:x=5
return B.aa(d.bP(),$async$mvj)
case 5:if(!g||d.c==null){x=1
break}d.a.c.ef(null)
case 4:u=d.a.c
u.y=e
u.O()
case 1:return B.ai(v,w)}})
return B.aj($async$mvj,w)},
qeu(a1,a2,a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Aufgaben",f=a1.a.c,e=f.c,d=f.gje(),a0=J.fK(a1.a.c.ax.a[7])&&e.goi()
f=a1.a.c
x=y.p
w=B.a([a1.tl(F.eIT,new D.e(f.b.b).i("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren"),f.ge3(),!0),a1.gfJ()],x)
f=a1.a.c.b.b
f=E.p9R(a1.e,new D.e(f).i("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.mwS(a1),new D.e(f).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"))
v=A.qdr(a1,a3)
u=a1.a.c
t=u.e
s=t?K.a2t:K.PM
u=u.b.b
f=B.a([f,Ah.v0(v,h,h,6,E.km(B.d(t?new D.e(u).i("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(u).i("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),new E.j0(s,h,h,h,h),!1,h,new A.mwT(a1),!1),8)],x)
if(a3){v=new D.e(a1.a.c.b.b).i("View","\u0637\u0631\u064a\u0642\u0629 \u0627\u0644\u0639\u0631\u0636","\u8868\u793a","Ansicht")
u=B.a([],y.F)
for(t=y.u,r=0;r<2;++r){q=Aa.k0[r]
s=new D.e(a1.a.c.b.b)
u.push(new E.wa(q,[s.i("List","\u0642\u0627\u0626\u0645\u0629","\u30ea\u30b9\u30c8","Liste"),s.i("Table","\u062c\u062f\u0648\u0644","\u8868","Tabelle")][q.a],t))}f.push(new B.a6(C.B,h,h,new E.SR(u,a1.a.c.y,A.qe8(a1),!1,v,h,y.o),h))}if(e.gj3()>0){v=B.a([],x)
u=e.a
if(u!==G.fW)v.push(E.p9y(new D.e(a1.a.c.b.b).uy(u),new A.mwU(a1),!0))
for(u=e.d,u=u.gaR(u);u.B();){t=u.gF()
v.push(new E.a4z(a1.a.c.bl(t),!0,new A.mwV(a1,t),h))}for(u=e.e,u=u.gaR(u);u.B();){t=u.gF()
v.push(new E.a4z(a1.a.c.aN(t),!0,new A.mwW(a1,t),h))}for(u=e.f,u=u.gaR(u);u.B();){t=u.gF()
s=new D.e(a1.a.c.b.b)
v.push(new E.a4z([s.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),s.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),s.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][t.a],!0,new A.mwX(a1,t),h))}f.push(Al.i3(L.D,v,L.aq,C.w,8,8))}v=a1.a.c
if(v.e){u=y.N
v=E.hur(new D.e(v.b.b).oY(Z.fp(v.d,u).a.a),h,K.b3T)
t=a1.a.c
s=t.b.b
p=new D.e(s).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
t=B.a([a1.tl(F.aio,new D.e(s).i("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),t.goX(),!0)],x)
for(s=A.po5(a1,Z.fp(a1.a.c.d,u)),o=y.aF,r=0;r<3;++r){n=s[r]
m=n.b
l=a1.a.c
k=B.nb(u)
k.D(0,l.d)
l=new Z.mv(k,o).gaf(0)===0?h:n.c
t.push(new E.aJu(m,new E.bk_(new E.j0(n.a,h,h,h,h),m,l,h,!1,!0,h),h))}f.push(I.b3(L.D,B.a([v,E.p9X(t,p)],x),L.ay,C.w,L.D,6,8,h))}v=a0?K.a2w:K.PM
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
if(a0){p=A.poq(a1)
s.push(E.km(B.d(new D.e(a1.a.c.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,p,!1))}i=E.acR(s,new E.j0(v,h,h,h,h),u,t,h)
v=new A.my5()
u=a1.a.c
if(u.at!==N.cY)return a1.tS(new D.e(u.b.b).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",g),E.oDJ(a1.vQ(new A.mwY(v,f,a1,i)),u.ge3()),w)
t=new D.e(u.b.b).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",g)
x=B.a([E.oDJ(new H.a4(new A.mwZ(a1,v,f,d,i,a2),h),u.ge3())],x)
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
x.push(new B.d0(h,h,f,u+B.U(s,C.b_,v).w.r.d,h,h,E.p9F(K.xb,B.d(new D.e(a1.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),A.qdL(a1)),h))}return a1.tS(t,new B.ab(C.L,h,C.Y,C.l,x,h),w)},
qcS(d,e){var x,w,v,u,t,s=null,r=e.a,q=y.N,p=B.ck([r],q),o=d.a.c
if(o.e)x=Z.fp(o.d,q).a.k(0,r)
else{q=o.ch
x=(q==null?s:q.c.a)===r}w=d.a.c.aN(e.e)
r=d.a.c.e?new B.fl(!0,B.cI(E.bjY(!1,s,new A.mjE(),s,!1,x),!0,s),s):new E.Jr(A.bDt(w),40,s,s)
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
o=d.a.c.e?s:new AZ.JR(A.qen(d,e),s)
t=E.AF(new B.a_(!0,new A.K8(24,r,s),s),new A.mjF(d,e),x,u,q,o)
r=d.a.c
if(r.e)t=new B.cL(B.J(s,s,x,t,!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.n,s),s)
r=r.b.b
q=e.y?new D.e(r).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(r).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
return E.p9T(new AY.yZ(t,s),B.a([new Av.eq(q,s,new A.mjG(d,p,e),!1,s),new Av.eq(new D.e(r).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),s,new A.mjH(d,p),!0,s)],y.C))},
po5(d,e){var x,w,v,u=e.gf9(e)&&J.mY(d.a.c.ax.a[7],new A.mkA(e)).cM(0,new A.mkB()),t=d.a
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
return B.a([new B.PM(K.PM,x,new A.mkC(d,e,u)),new B.PM(F.a2v,new D.e(w).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.mkD(d,e)),new B.PM(F.eIR,new D.e(w).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.mkE(d,e))],y.K)},
qen(d,e){var x,w,v,u,t,s,r,q=null,p="Task actions",o="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",n="Aufgabenaktionen",m=d.a.c.b.b,l=new D.e(m).i(p,o,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",n),k=m===G.a5?"\u060c ":" \xb7 ",j=e.a
m=new D.e(m).i(p,o,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",n)
x=y.x
w=B.a([],x)
for(v=A.po5(d,B.ck([j],y.N)),u=0;u<3;++u){t=v[u]
s=B.a([],x)
r=t.b
if(r===new D.e(d.a.c.b.b).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"))s.push(new E.Yh("",q,q,!1,!0))
s.push(new E.Yh(r,t.c,q,r===new D.e(d.a.c.b.b).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),!1))
C.d.D(w,s)}return new E.bZo(w,new A.mv_(l+k+j),m,q)},
bB7(d,e,f){var x=0,w=B.ak(y.H),v,u,t
var $async$bB7=B.al(function(g,h){if(g===1)return B.ah(h,w)
for(;;)switch(x){case 0:u=d.a.c.ch
t=e.k(0,u==null?null:u.c.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.aa(d.bP(),$async$bB7)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ai(v,w)}})
return B.aj($async$bB7,w)},
poI(d,e){return A.bB7(d,e,new A.muy(d,e))},
eFg(d,e){var x=0,w=B.ak(y.H),v,u,t
var $async$eFg=B.al(function(f,g){if(f===1)return B.ah(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.aa(A.nxs(null,new A.muc(d),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$eFg)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.aa(A.bB7(d,e,new A.mud(d,e,u)),$async$eFg)
case 5:case 4:return B.ai(null,w)}})
return B.aj($async$eFg,w)},
qeE(d){var x=null,w=d.a.c.gfF(),v=d.a.c,u=v.e,t=y.p
u=B.a([E.p9z(new A.myp(d),w,new A.myq(),d.gkE(),new D.e(v.b.b).i("Select every row on this page","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0635\u0641\u0648\u0641 \u0647\u0630\u0647 \u0627\u0644\u0635\u0641\u062d\u0629","\u3053\u306e\u30da\u30fc\u30b8\u306e\u884c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Zeilen dieser Seite ausw\xe4hlen"),u,y.G)],t)
if(d.a.c.gfF().giz()>1){w=d.a.c
v=new D.e(w.b.b).i("Pages","\u0627\u0644\u0635\u0641\u062d\u0627\u062a","\u30da\u30fc\u30b8","Seiten")
C.d.D(u,B.a([Q.m,new B.a6(C.B,x,x,new E.a4B(w.gfF().r,d.a.c.gfF().giz(),d.a.c.gfF().grS(),v,x),x)],t))}return B.h(u,C.k,x,C.b,C.j,0,C.c)},
qdr(d,e){var x=d.a.c,w=new A.mrv(x.c,d)
if(!e)return w.$1(A.qdT(d))
return new E.bZv(new A.mrm(w),new A.mrn(d),new D.e(x.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),520,null)},
pog(d,e,a0,a1){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Labels",j="Assignee",i="Zust\xe4ndig",h=new D.e(d.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt"),g=y.s,f=B.a([],g)
for(x=0;x<3;++x)f.push(G.bo[x].a)
w=y.N
v=E.huy(l,l,d.a.c.gkX(),h,new A.moe(a0),f,e.d,w)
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
t.push(new E.CV(r,[q.i("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),q.i("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),q.i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][r.a],s))}f=E.hwf(t,f,new A.mof(a0),u,y.b3)
u=new D.e(d.a.c.b.b).i("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
t=e.b
s=B.a([],y.M)
for(q=y.P,x=0;x<3;++x){r=N.hx[x]
p=new D.e(d.a.c.b.b)
s.push(new E.CV(r,[p.i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),p.i("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),p.i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][r.a],q))}q=y.p
t=B.a([f,E.hwf(s,u,new A.mog(a0),t,y.cL)],q)
u=d.c
u.toString
u=B.O(u,C.z)
f=u==null?l:u.gP()
f=(f==null?C.x:f).W(15)
u=d.a
if(a1){u=u.c.b.b
u=B.h(B.a([v,E.huy(l,l,new D.e(u).gll(),new D.e(u).i(k,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",k),new A.moi(a0),G.bT,e.f,y.n)],q),C.k,l,C.b,C.j,12,C.c)
s=new D.e(d.a.c.b.b).i(j,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",i)
g=B.a([],g)
for(x=0;x<5;++x)g.push(G.aY[x].a)
g=B.a([u,E.huy(l,l,d.a.c.gjc(),s,new A.moj(a0),g,e.e,w)],q)}else{u=u.c.b.b
s=new D.e(u).i(j,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",i)
u=new D.e(u).i("Anyone","\u0623\u064a \u0634\u062e\u0635","\u5168\u54e1","Alle")
p=B.a([],g)
for(x=0;x<5;++x)p.push(G.aY[x].a)
o=d.a.c
g=B.a([],g)
for(x=0;x<5;++x){n=G.aY[x].a
if(e.e.k(0,n))g.push(n)}g=E.oDM(o.gjc(),u,s,new A.mok(a0),p,g,w)
w=d.a.c.b.b
u=new D.e(w).i(k,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",k)
s=new D.e(w).i("Any label","\u0623\u064a \u0648\u0633\u0645","\u3059\u3079\u3066\u306e\u30e9\u30d9\u30eb","Alle Labels")
p=B.a([],y.L)
for(x=0;x<3;++x){m=G.bT[x]
if(e.f.k(0,m))p.push(m)}g=B.a([v,B.h(B.a([g,E.oDM(new D.e(w).gll(),s,u,new A.mol(a0),G.bT,p,y.n)],q),C.k,l,C.b,C.j,12,C.c)],q)}return B.h(B.a([new X.hk(t,160*(h/15),10,l),Q.m,new X.hk(g,160*(f/15),10,l)],q),C.k,l,C.b,C.f,0,C.c)},
moX(d){var x=0,w=B.ak(y.H),v,u,t
var $async$moX=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:u=d.a.c.c.ni()
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.aa(A.nxs(new A.mqn(d,u),new A.mqo(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$moX)
case 2:return B.ai(null,w)}})
return B.aj($async$moX,w)},
qdT(d){return new A.msO(d)},
prG(d){return new H.a4(new A.npx(d),null)},
nxs(d,e,f,g,h,i){var x,w,v,u=null
if(B.U(g,C.a2,y.w).w.a.a<600){x=B.aE(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.nyp(x,i))
return E.pFT(e,g,v==null?C.ar:v,w,i)}return E.eVd(new A.nyq(d,h,e,f,i),g,i)},
qfP(d){var x=new D.e(d.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),w=B.a([d.gfJ()],y.p)
return d.tS(x,d.vQ(new A.mMY(d)),w)},
ppj(d){var x=null,w=d.a.c,v=new D.e(w.b.b).qZ(w.ay)
w=d.a.c.b.b
return I.E(B.a([d.Jd(K.K9,new D.e(w).i("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche"),new A.mGB(d)),Af.dX,I.P(B.J(x,x,x,new B.a_(!0,new H.a4(new A.mGC(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),1),Af.dX,d.Jd(K.z9,new D.e(w).i("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"),new A.mGD(d))],y.p),C.i,x,C.b,C.j,0,x,x)},
ppg(d){var x,w,v,u,t,s,r,q,p=null,o=d.a.c,n=o.ay,m=o.fI(n)
o=d.a.c
x=o.b.e
w=As.vM(o)
o=d.c
o.toString
v=E.dT(o).b
o=d.c
o.toString
u=E.dT(o).a
o=d.a.c.b.b
t=new D.e(o).goa()
s=E.p9G(p,p,p,w.b,p,new D.e(o).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme"),new D.e(o).pV(m,x),160,w.a,t)
t=v.r
o=u.f
r=y.p
q=B.h(B.a([B.d(new D.e(d.a.c.b.b).i("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),p,p,p,p,p,p,p,p,p,t.v(o),p,p,p,p,p),AU.iK,B.d(new D.e(d.a.c.b.b).ap(x),p,p,p,p,p,p,p,p,p,v.b.v(u.e),p,p,p,p,p),Ae.bq,B.d(new D.e(d.a.c.b.b).pw(m,x),p,p,p,p,p,p,p,p,p,t.v(o),p,p,p,p,p)],r),C.v,p,C.b,C.j,0,C.c)
o=B.a([],r)
t=d.c
t.toString
t=B.O(t,C.z)
t=t==null?p:t.gP()
if((t==null?C.x:t).W(15)/15>=1.2)C.d.D(o,B.a([B.R(s,p,p),T.au,q],r))
else o.push(I.E(B.a([s,A6.eJ,I.P(q,1)],r),C.i,p,C.b,C.j,0,p,p))
if(d.a.c.mM(n).length!==0)C.d.D(o,B.a([W.jk,K.b3A,W.jk,A.qg2(d,n)],r))
o.push(Q.m)
t=A.mI4(d)
o.push(E.BH(!1,B.d(new D.e(d.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),K.xb,!1,p,t))
return new E.SO(B.h(o,C.k,p,C.b,C.j,0,C.c),L.b5,p)},
ppd(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=a6.a.c,a4=a3.ay,a5=a3.mM(a4)
if(a5.length===0)return E.acR(C.ar,F.b3P,a2,B.d(new D.e(a6.a.c.b.b).i("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),a2)
x=new A.mGs(a6,a4)
a3=a6.a.c.oN(a4,a7)
w=y.p
v=B.a([],w)
for(u=a6.a.c.nM(a4),t=u.length,s=y.w,r=y.b0,q=0;q<u.length;u.length===t||(0,B.B)(u),++q){p=u[q]
o=a6.c
o.toString
o=B.U(o,C.z,s)
o=o==null?a2:o.w
o=o==null?a2:o.gP()
o=(o==null?C.x:o).W(15)
n=a6.a
o=o/15>=1.2?new D.e(n.c.b.b).nL(p)+"\n"+B.aH(x.$1(p)):new D.e(n.c.b.b).nL(p)
n=a6.c
n.toString
n=B.U(n,C.z,s)
n=n==null?a2:n.w
n=n==null?a2:n.gP()
if((n==null?C.x:n).W(15)/15>=1.2)n=a2
else{n=x.$1(p)
m=a6.c.q(r)
m=m==null?a2:m.w
if(m==null)m=$.eVI()
l=a6.c.q(r)
l=l==null?a2:l.w
if(l==null)l=$.eVI()
l=new B.K(n,a2,m.b.e.v(l.a.f),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2)
n=l}m=B.a([],w)
for(l=C.d.gaR(a5),k=new B.m8(l,new A.mGk(p));k.B();){j=l.gF().a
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
j=(a1==null?C.x:a1).W(15)/15>=1.2?a2:new B.n(AO.pn,new B.K(new D.e(a6.a.c.b.b).ap(j[1]-j[5]),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),a2)
m.push(new E.OT(new B.K(g,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),new B.K(h+"\u2013"+f+d+e+a0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),new A.K8(24,new A.bx9(i,a2),a2),j,a2,!1,a2))}v.push(new E.aJh(new B.K(o,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),B.h(m,C.k,a2,C.b,C.j,0,C.c),n,p,a2))}return E.p9r(v,a3,AW.e0,!0,new A.mGl(a6,a4),y.k)},
qg2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Hours logged",j="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",i="\u8a18\u9332\u3057\u305f\u6642\u9593",h="Erfasste Stunden",g=y.k,f=J.lq(7,g)
for(x=0;x<7;++x)f[x]=B.T(B.ag(e),B.ao(e),B.aB(e)+x,0,0,0,0)
w=d.a.c.hr(e)
v=y.s
u=B.a([],v)
for(g=H.a1(f,0,g),t=J.S(g.a),g=g.b,s=new H.a2(t,g);s.B();){r=s.c
r=r>=0?new B.v(g+r,t.gF()):B.N(B.Z())
q=d.a.c.b.b
u.push(new D.e(q).gcC()[B.b_(r.b)-1]+" "+new D.e(q).ap(w[r.a]))}g=d.a.c.b.b
t=new D.e(g).i(k,j,i,h)
g=C.d.an(u,new D.e(g).i(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=f[p]
u=d.a.c.b.b
v.push(u===G.a5?G.cj[B.b_(o)-1]:new D.e(u).gcC()[B.b_(o)-1])}u=new D.e(d.a.c.b.b).i(k,j,i,h)
s=B.a([],y.e)
for(r=H.a1(w,0,y.S),q=J.S(r.a),r=r.b,n=new H.a2(q,r);n.B();){m=n.c
m=m>=0?new B.v(r+m,q.gF()):B.N(B.Z())
s.push(new P.cB(m.a,m.b/60))}u=B.a([new P.dj(u,s)],y.c)
s=new D.e(d.a.c.b.b).i(k,j,i,h)
r=d.c
r.toString
r=B.O(r,C.z)
r=r==null?l:r.gP()
return B.J(l,l,l,new B.a_(!0,E.p9v(v,new A.mNh(d),160*C.h.E((r==null?C.x:r).W(15)/15,1,1.6),s,u),l),!1,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,t,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.n,g)},
mHf(d){var x=0,w=B.ak(y.H),v,u,t
var $async$mHf=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:u=new B.ar(null,y.f)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.aa(A.nxs(new A.mHW(u,d),new A.mHX(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$mHf)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.eVe(t,B.d(new D.e(d.a.c.b.b).i("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ai(null,w)}})
return B.aj($async$mHf,w)},
mI4(d){return new A.mIc(d)},
qfq(d){return new A.mIq(d)},
mM_(d){var x=0,w=B.ak(y.H),v
var $async$mM_=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.aa(E.eVd(new A.mMw(d),v,y.y),$async$mM_)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.e_(G.bj)}return B.ai(null,w)}})
return B.aj($async$mM_,w)},
oHW(d,e,f,g,h,i,j){var x,w,v,u=null,t=B.d(e,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),s=d.c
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
w=E.dT(w)
v=d.c
v.toString
v=B.d(x,u,u,u,u,u,u,u,u,u,w.b.e.v(E.dT(v).a.f),u,u,u,u,u)
x=v}return E.AF(u,new A.mFT(i,d,e,h,f,g,j),!1,s,t,x)},
qfB(a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="Weekly target",d="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a0="Wochenziel",a1=a3.a.c.b,a2=a3.c
a2.toString
a2=E.dT(a2)
x=a3.a.c.aN("maya")
w=new D.e(a3.a.c.b.b).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
v=A.bDt(x)
u=B.d(x,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
t=a3.a.c.b.b
u=E.AF(new A.K8(24,new E.Jr(v,40,g,g),g),g,!1,B.d(new D.e(t).i(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),u,g)
a2=a2.a.at
t=B.d(new D.e(t).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,B.bU(g,g,a2,g,g,g,g,g,g,g,g,g,g,g,g,g,g,!0,g,g,g,g,g,g,g,g),g,g,g,g,g)
v=y.p
t=B.a([u,E.AF(new A.K8(24,new E.j0(F.b3H,g,a2,g,g),g),A.qfq(a3),!1,g,t,g)],v)
a2=a3.a.c.b.b
u=new D.e(a2).i("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a2=A.oHW(a3,new D.e(a2).i("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(a2).gBn(),new A.mKr(a1),N.iP,a1.a,y.h)
s=new D.e(a3.a.c.b.b).i("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
r=a1.d
if(r==null)r=0
r=B.a([a2,A.oHW(a3,s,new A.mKs(a3),new A.mKt(a1),Ax.z0,r,y.i),A.oHW(a3,new D.e(a3.a.c.b.b).i("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.mKu(),new A.mKv(a1),G.ij,a1.b,y.aa)],v)
s=a3.a.c.b.b
a2=new D.e(s).i(e,d,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a0)
q=a1.e
q=B.a([new B.n(new B.L(8,8,8,8),E.p9P(new A.mKw(a3),5,60,5,new A.mKx(a1),new D.e(s).i(e,d,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a0),q/60),g)],v)
s=new D.e(a3.a.c.b.b).i("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
p=B.a([],v)
for(o=a3.a.c.b.b,o=[new B.v(new D.e(o).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),C.fD),new B.v(new D.e(o).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),C.d1)],n=0;n<2;++n){m=o[n]
l=m.b
k=a3.c
k.toString
j=R.eM()
j=A1.j4(k,new B.cM(l,!R.eM(),!1,!1,j,C.aS),!0)
k=R.eM()?"\u2318":"Ctrl"
i=l.a
h=B.oCi(i)
i=h==null?C.aha.u(0,i):h
if(i==null)i=""
i=B.a([new E.aJk(k,g),new E.aJk(i,g)],v)
p.push(new E.OT(new B.K(m.a,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g,new B.dk(new B.h2(g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,j,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,C.n,g,g,g,g),!1,!1,g,!0,!1,new I.b6(C.w,C.b,C.f,C.i,g,C.c,g,4,i,g),g),g,!1,g))}o=a3.a.c.b.b
m=new D.e(o).i("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
o=B.a([new B.n(new B.L(6,6,6,6),I.E(B.a([F.b3Q,Ab.aB,I.P(B.d(new D.e(o).i("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),1)],v),C.v,g,C.b,C.j,0,g,g),g)],v)
k=new D.e(a3.a.c.b.b).i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")
v=B.a([a3.gfJ()],v)
return a3.tS(k,a3.vQ(new A.mKy(new A.mLP(),new A.AV(w,t,g),new A.AV(m,o,g),new A.AV(u,r,g),new A.AV(a2,q,g),new A.AV(s,p,g),a3)),v)},
qj0(d){var x=d.a.c.b.b,w=new D.e(x).i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute")
x=B.a([d.tl(K.a2u,new D.e(x).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),d.giQ(),!0),new H.bZ(d.gfJ(),d.at)],y.p)
return d.tS(w,d.vQ(new A.n4y(d)),x)},
qii(b4,b5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2=null,b3=b4.c
b3.toString
b3=B.O(b3,C.z)
b3=b3==null?b2:b3.gP()
x=b5>=560*((b3==null?C.x:b3).W(15)/15)
w=x?Math.floor((b5-16)/2):b5
v=b4.a.c.gnV()
b3=b4.a.c
u=b3.b.b
t=new D.e(u).i("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
b3=B.fF(v.length===0?E.AF(b2,b2,!1,b2,B.d(new D.e(u).i("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2):E.p9O(new A.mZZ(b4),v,new A.n__(b4),b3.gqk(),y.G),N.hF,b2,b2)
u=b4.a.c.b.b
s=B.d(new D.e(u).i("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
u=v.length===0?b2:new D.e(u).oR(new B.aT(v,new A.n_0(),B.aO(v).m("aT<1>")).gaf(0),v.length)
u=u==null?b2:B.d(u,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2)
r=y.p
s=B.a([b3,E.AF(F.fRj,new A.n_1(b4),!1,u,s,b2)],r)
q=b4.a.c.gob()
u=new D.e(b4.a.c.b.b).i("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
b3=B.a([],r)
if(q.length===0)b3.push(E.AF(b2,b2,!1,b2,B.d(new D.e(b4.a.c.b.b).i("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2))
for(p=H.a1(q,0,y._),o=J.S(p.a),p=p.b,n=new H.a2(o,p),m=y.w,l=y.O;n.B();){k=n.c
k=k>=0?new B.v(p+k,o.gF()):B.N(B.Z())
j=k.b
i=j.a
h=i[4]
g=b4.a.c.b.b
f=D.am(i[3],g)
g=new D.e(g).nz(j)
e=b4.c
e.toString
e=B.U(e,C.z,m)
e=e==null?b2:e.w
e=e==null?b2:e.gP()
if((e==null?C.x:e).W(15)/15>=1.2)e="\n"
else e=b4.a.c.b.b===G.a5?"\u060c ":" \xb7 "
b3.push(new E.OT(new B.K(f,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.K(g+e+b4.a.c.bl(i[4]),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.K8(24,new A.bx9(h,b2),new H.ax("today-blocks-lead-"+k.a,l)),b2,b2,!1,b2))}b3.push(E.AF(F.fRd,new A.n_2(b4),!1,b2,B.d(new D.e(b4.a.c.b.b).i("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2))
d=new A.AV(u,b3,Y.ox)
a0=b4.a.c.gn2()
b3=new D.e(b4.a.c.b.b).i("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
u=B.a([],r)
if(a0.length===0)u.push(E.AF(b2,b2,!1,b2,B.d(new D.e(b4.a.c.b.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),b2))
for(p=a0.length,a1=0;a1<a0.length;a0.length===p||(0,B.B)(a0),++a1){a2=a0[a1]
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
u.push(new E.OT(new B.K(n,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.K(o+k+b4.a.c.bl(a2.d),b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.K8(24,F.eJ1,new H.ax("today-later-lead-"+a2.a,l)),b2,new A.mZO(b4,a2),!1,b2))}a3=new A.AV(b3,u,Y.oy)
b3=new D.e(b4.a.c.b.b).i("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
u=B.a([],r)
for(a1=0;a1<5;++a1){a4=G.aY[a1]
p=a4.a
o=a4.b
n=A.bDt(D.am(o,b4.a.c.b.b))
m=b4.a.c
o=D.am(o,m.b.b)
a5=m.fd(p)
A:{if(a5!=null){m=b4.a.c.b.b
m=D.am(a5.b,m)
break A}m=new D.e(b4.a.c.b.b).i("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}u.push(new E.OT(new B.K(o,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new B.K(m,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2),new A.K8(40,new E.Jr(n,40,b2,new H.ax("today-team-lead-"+p,l)),b2),b2,b2,!1,b2))}p=b4.c
p.toString
p=B.O(p,C.z)
p=p==null?b2:p.gP()
p=(p==null?C.x:p).W(1)
o=b4.a.c.i6(G.ei)
a6=new M.fk(new A.mZP(b4,p>=1.6),b4.a.c.a.f.$0(),o,b2,y.I)
o=b4.c
o.toString
a7=E.dT(o).b
o=b4.c
o.toString
a8=E.dT(o).a
o=b4.a.c.b.b
p=$.cK()
n=new D.e(o).gcC()[B.b_(p)-1]
m=o===G.a5?"\u060c ":" \xb7 "
p=B.d(n+m+new D.e(o).fz(p),b2,b2,b2,b2,b2,b2,b2,b2,b2,a7.r.v(a8.f),b2,b2,b2,b2,b2)
o=new D.e(b4.a.c.b.b).i("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
n=x?a7.a:a7.b
a9=B.h(B.a([p,Ae.bq,B.J(b2,b2,b2,B.d(o,b2,b2,b2,b2,b2,b2,b2,b2,b2,n.v(a8.e),b2,b2,b2,b2,b2),!1,b2,b2,b2,b2,b2,!1,b2,!1,b2,b2,!0,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,b2,C.n,b2)],r),C.v,b2,C.b,C.j,0,C.c)
b0=new H.bZ(A.qi4(b4,w),b4.z)
b1=new H.bZ(A.qir(b4,w),b4.as)
if(!x)return B.h(B.a([a9,Q.m,b0,Q.m,b1,O.b0,B.fF(new H.bZ(new A.AV(t,s,A5.lf),b4.Q),b2,b2,b2),O.b0,d,O.b0,new A.AV(b3,u,Y.lI),O.b0,a6,O.b0,a3],r),C.k,b2,C.b,C.j,0,C.c)
p=new A.n_4(w)
b3=B.a([a9,O.b0,p.$2(b0,b1),A3.na,p.$2(new A.a_I(t,b2),new A.a_I(b3,b2))],r)
t=b4.Q
if(v.length!==0)b3.push(new X.hk(B.a([new H.bZ(E.bk0(s,b2,A5.lf),t),E.bk0(u,b2,Y.lI)],r),0,16,b2))
else b3.push(p.$3$level(new H.bZ(E.bk0(s,b2,A5.lf),t),E.bk0(u,b2,Y.lI),!1))
b3.push(A3.na)
b3.push(I.E(B.a([new B.u(w,b2,B.h(B.a([d,A3.na,a3],r),C.k,b2,C.b,C.j,0,C.c),b2),A6.eJ,new B.u(w,b2,a6,b2)],r),C.v,b2,C.b,C.j,0,b2,b2))
return new B.a6(C.L,b2,b2,new B.u(w*2+16,b2,B.h(b3,C.k,b2,C.b,C.j,0,C.c),b2),b2)},
qi4(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.ax.a[8],j=l.fd("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gjj()
v=B.aO(w).m("aT<1>")
u=B.aL(new B.aT(w,new A.mX7(k),v),v.m("b2.E"))
w=d.c
w.toString
t=E.dT(w).a
w=d.c
w.toString
s=E.dT(w).b
r=B.hz(d.a.c.ax.a[0])
w=new A.mWU(d,k,s,x,t)
if(x){v=d.a.c.bl(j.d)
q=d.c
q.toString
q=B.O(q,C.z)
q=q==null?m:q.gP()
if((q==null?C.x:q).W(15)/15>=1.2)q="\n"
else q=d.a.c.b.b===G.a5?"\u060c ":" \xb7 "
p=v+q+new D.e(d.a.c.b.b).p0(k.a)}else{if(r!=null){v=r.a
v=v[1]===G.lJ&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
v=new D.e(v.b.b).le(r,v.aN(r.a[3]))
p=v}else{v=u.length===0?new D.e(d.a.c.b.b).i("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."):m
p=v}}v=d.a
v=x?new D.e(v.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(v.c.b.b).i("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
q=s.r
v=B.d(v,AQ.mG,m,m,m,m,m,m,m,m,q.z2(x?t.Q:t.f,0.8),m,m,m,m,m)
o=d.a
if(x){o=o.c.b.b
o=D.am(j.b,o)}else o=new D.e(o.c.b.b).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
n=y.p
o=B.a([v,A2.eK,B.d(o,N.jK,m,m,m,m,m,m,m,m,s.d.v(t.e),m,m,m,m,m)],n)
if(p!=null)o.push(B.d(p,m,m,m,m,m,m,m,m,m,q.v(t.f),m,m,m,m,m))
if(x){v=d.a.c.i6(G.ei)
o.push(new M.fk(new A.mX8(d,s,t),d.a.c.a.f.$0(),v,m,y.I))}v=B.h(o,C.k,m,C.b,C.j,0,C.c)
q=d.a
if(l)l=w.$1(q.c.a.f.$0())
else{l=q.c.i6(C.eo)
l=new M.fk(new A.mX9(w),d.a.c.a.f.$0(),l,m,y.I)}return new H.a4(new A.mXa(x,d,u,new A.mY2(d,u,x),e,new E.SO(B.h(B.a([v,new B.n(AM.ec,l,m)],n),C.k,m,C.ct,C.j,0,C.c),L.b5,AP.mb)),N.jp)},
qir(d,e){var x,w,v,u=$.cK(),t=B.T(B.ag(u),B.ao(u),B.aB(u)+(1-B.b_(u)),0,0,0,0),s=d.a.c.fI(t),r=d.a.c.hr(t)
u=d.a.c
x=new D.e(u.b.b).cF(u.gjj().length)
w=new D.e(d.a.c.b.b).ap(s)
v=Math.floor((e-8)/2)
u=d.a.c.b.b
return new H.a4(new A.n_W(e,d,new A.cqb(new D.e(u).i("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),x,new A.n_X(d),A7.vU),new A.cqb(new D.e(u).i("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),w,new A.n_Y(d),A7.vV),v,new A.eLD(new D.e(u),r,null)),null)},
qhF(d,e){var x,w,v,u,t,s,r,q=null,p=d.a.c,o=p.ax.a[8]
o=o==null?q:o.b
x=e.a
w=D.am(e.b,p.b.b)
p=y.O
v=e.y
if(v){u=d.c
u.toString
u=B.bU(q,q,E.dT(u).a.f,q,C.l8,q,q,q,q,q,q,q,q,q,q,q,q,!0,q,q,q,q,q,q,q,q)}else u=q
u=B.d(w,q,q,q,q,q,q,q,q,q,u,q,q,q,q,q)
t=B.d(d.a.c.bl(e.d),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
s=B.cI(E.bjY(!1,q,new A.mVF(),q,!1,v),!0,q)
if(o===x){o=new D.e(d.a.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")
r=d.c
r.toString
o=B.J(q,q,q,new E.j0(F.eIB,q,E.dT(r).a.Q,q,AS.le),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,o,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.n,q)}else o=q
return new B.cL(B.J(q,q,v,E.AF(new A.K8(24,new B.a_(!0,new B.fl(!0,s,q),q),new H.ax("today-plan-lead-"+x,p)),new A.mVG(d,e),!1,t,u,o),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.n,q),new H.ax("plan-"+x,p))},
bDt(d){var x=y.bw
x=B.Et(new B.aT(B.a(d.split(" "),y.s),new A.nto(),x),2,x.m("b2.E"))
return B.uP(x,new A.nt6(),B.as(x).m("b2.E"),y.N).kt(0)},
omu(d){var x=0,w=B.ak(y.l),v
var $async$omu=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:x=3
return B.aa(AN.ww(B.bN(["packages/polariscope_ui/Archivo",B.a(["packages/polariscope_ui/assets/fonts/Archivo.ttf"],y.s)],y.N,y.a)),$async$omu)
case 3:v=new A.c3C(d,null)
x=1
break
case 1:return B.ai(v,w)}})
return B.aj($async$omu,w)},
cdL:function cdL(d,e,f){this.c=d
this.d=e
this.a=f},
ce2:function ce2(){var _=this
_.e=_.d=$
_.c=_.a=null},
jf5:function jf5(){},
jf6:function jf6(d){this.a=d},
jh8:function jh8(d){this.a=d},
jh9:function jh9(d){this.a=d},
jfQ:function jfQ(d,e){this.a=d
this.b=e},
jfR:function jfR(d,e,f){this.a=d
this.b=e
this.c=f},
jes:function jes(d,e){this.a=d
this.b=e},
jet:function jet(d,e,f){this.a=d
this.b=e
this.c=f},
jdK:function jdK(d,e){this.a=d
this.b=e},
jgt:function jgt(d,e,f){this.a=d
this.b=e
this.c=f},
jg5:function jg5(d,e){this.a=d
this.b=e},
jmo:function jmo(d,e){this.a=d
this.b=e},
jlK:function jlK(d,e,f){this.a=d
this.b=e
this.c=f},
jku:function jku(d,e){this.a=d
this.b=e},
jkv:function jkv(d,e){this.a=d
this.b=e},
jkE:function jkE(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
jhf:function jhf(d,e){this.a=d
this.b=e},
jhg:function jhg(d,e){this.a=d
this.b=e},
jkw:function jkw(d,e){this.a=d
this.b=e},
jkF:function jkF(d,e){this.a=d
this.b=e},
jkx:function jkx(d,e){this.a=d
this.b=e},
jkz:function jkz(d,e){this.a=d
this.b=e},
jkA:function jkA(d,e){this.a=d
this.b=e},
jkB:function jkB(d,e){this.a=d
this.b=e},
jkC:function jkC(d,e){this.a=d
this.b=e},
jkD:function jkD(d){this.a=d},
jkH:function jkH(d){this.a=d},
jkG:function jkG(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
jhM:function jhM(d,e){this.a=d
this.b=e},
jhe:function jhe(d){this.a=d},
dS1:function dS1(d,e){this.c=d
this.a=e},
cfh:function cfh(d,e,f){this.c=d
this.d=e
this.a=f},
b6b:function b6b(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
eKX:function eKX(){this.d=$
this.c=this.a=null},
nc0:function nc0(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
ncJ:function ncJ(d,e,f){this.a=d
this.b=e
this.c=f},
nd3:function nd3(d){this.a=d},
nbT:function nbT(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
nat:function nat(d,e){this.a=d
this.b=e},
nau:function nau(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
nav:function nav(d,e){this.a=d
this.b=e},
cis:function cis(d,e){this.c=d
this.a=e},
kNr:function kNr(d){this.a=d},
kO6:function kO6(d){this.a=d},
kNi:function kNi(d){this.a=d},
kMW:function kMW(d){this.a=d},
kMz:function kMz(d){this.a=d},
kL2:function kL2(d){this.a=d},
kL1:function kL1(d,e){this.a=d
this.b=e},
kL_:function kL_(){},
kKZ:function kKZ(d,e){this.a=d
this.b=e},
kL0:function kL0(d){this.a=d},
kKh:function kKh(d){this.a=d},
kG1:function kG1(d,e){this.a=d
this.b=e},
kFD:function kFD(d,e){this.a=d
this.b=e},
kEY:function kEY(d){this.a=d},
kEZ:function kEZ(d,e){this.a=d
this.b=e},
kEP:function kEP(d,e){this.a=d
this.b=e},
kIN:function kIN(d,e,f){this.a=d
this.b=e
this.c=f},
kIZ:function kIZ(){},
kHg:function kHg(d,e){this.a=d
this.b=e},
kHj:function kHj(d){this.a=d},
kHh:function kHh(d){this.a=d},
kHi:function kHi(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
kG8:function kG8(d,e){this.a=d
this.b=e},
kG9:function kG9(d){this.a=d},
kGa:function kGa(d,e){this.a=d
this.b=e},
kJO:function kJO(d){this.a=d},
kJt:function kJt(d){this.a=d},
ljW:function ljW(d){this.a=d},
ljM:function ljM(d){this.a=d},
ljN:function ljN(d){this.a=d},
mBh:function mBh(d){this.a=d},
mB8:function mB8(d){this.a=d},
mAs:function mAs(d){this.a=d},
mAd:function mAd(d){this.a=d},
mzZ:function mzZ(d){this.a=d},
myR:function myR(d){this.a=d},
myQ:function myQ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
myO:function myO(){},
mzW:function mzW(d,e){this.a=d
this.b=e},
myA:function myA(d,e){this.a=d
this.b=e},
myP:function myP(d){this.a=d},
mt9:function mt9(d){this.a=d},
muP:function muP(){},
msF:function msF(d){this.a=d},
mtk:function mtk(d){this.a=d},
mwS:function mwS(d){this.a=d},
mvC:function mvC(d){this.a=d},
mwT:function mwT(d){this.a=d},
mwU:function mwU(d){this.a=d},
mvB:function mvB(){},
mwV:function mwV(d,e){this.a=d
this.b=e},
mvA:function mvA(d){this.a=d},
mwW:function mwW(d,e){this.a=d
this.b=e},
mvz:function mvz(d){this.a=d},
mwX:function mwX(d,e){this.a=d
this.b=e},
mvy:function mvy(d){this.a=d},
my5:function my5(){},
mwY:function mwY(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
mvx:function mvx(d){this.a=d},
mwZ:function mwZ(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
mvw:function mvw(d,e){this.a=d
this.b=e},
mjE:function mjE(){},
mjF:function mjF(d,e){this.a=d
this.b=e},
mjG:function mjG(d,e,f){this.a=d
this.b=e
this.c=f},
miS:function miS(d,e,f){this.a=d
this.b=e
this.c=f},
mjH:function mjH(d,e){this.a=d
this.b=e},
mkA:function mkA(d){this.a=d},
mkB:function mkB(){},
mkC:function mkC(d,e,f){this.a=d
this.b=e
this.c=f},
mkj:function mkj(d,e,f){this.a=d
this.b=e
this.c=f},
mkD:function mkD(d,e){this.a=d
this.b=e},
mkE:function mkE(d,e){this.a=d
this.b=e},
mv_:function mv_(d){this.a=d},
muy:function muy(d,e){this.a=d
this.b=e},
mum:function mum(d,e){this.a=d
this.b=e},
muc:function muc(d){this.a=d},
mtO:function mtO(d,e){this.a=d
this.b=e},
mud:function mud(d,e,f){this.a=d
this.b=e
this.c=f},
myp:function myp(d){this.a=d},
myq:function myq(){},
mrv:function mrv(d,e){this.a=d
this.b=e},
mrm:function mrm(d){this.a=d},
mrn:function mrn(d){this.a=d},
mqN:function mqN(d){this.a=d},
moe:function moe(d){this.a=d},
mmQ:function mmQ(d){this.a=d},
mof:function mof(d){this.a=d},
mmP:function mmP(d){this.a=d},
mog:function mog(d){this.a=d},
mmO:function mmO(d){this.a=d},
moi:function moi(d){this.a=d},
mmN:function mmN(d){this.a=d},
moj:function moj(d){this.a=d},
mmM:function mmM(d){this.a=d},
mok:function mok(d){this.a=d},
mmL:function mmL(d){this.a=d},
mol:function mol(d){this.a=d},
mmK:function mmK(d){this.a=d},
msO:function msO(d){this.a=d},
mqo:function mqo(d,e){this.a=d
this.b=e},
mq3:function mq3(d,e){this.a=d
this.b=e},
mpv:function mpv(d,e){this.a=d
this.b=e},
mp7:function mp7(d,e){this.a=d
this.b=e},
mqn:function mqn(d,e){this.a=d
this.b=e},
mq4:function mq4(d,e){this.a=d
this.b=e},
mq5:function mq5(d,e,f){this.a=d
this.b=e
this.c=f},
mpw:function mpw(d){this.a=d},
npx:function npx(d){this.a=d},
cvx:function cvx(d,e,f){this.c=d
this.d=e
this.a=f},
brO:function brO(d,e,f){this.c=d
this.e=e
this.a=f},
nyp:function nyp(d,e){this.a=d
this.b=e},
nyq:function nyq(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
nxS:function nxS(d,e){this.a=d
this.b=e},
nxT:function nxT(d){this.a=d},
mMY:function mMY(d){this.a=d},
mMO:function mMO(d){this.a=d},
mMP:function mMP(d,e,f){this.a=d
this.b=e
this.c=f},
mGB:function mGB(d){this.a=d},
mGC:function mGC(d,e){this.a=d
this.b=e},
mGD:function mGD(d){this.a=d},
mGs:function mGs(d,e){this.a=d
this.b=e},
mGl:function mGl(d,e){this.a=d
this.b=e},
mGk:function mGk(d){this.a=d},
mNh:function mNh(d){this.a=d},
mIc:function mIc(d){this.a=d},
mHX:function mHX(d,e){this.a=d
this.b=e},
mHW:function mHW(d,e){this.a=d
this.b=e},
mHt:function mHt(d,e){this.a=d
this.b=e},
mIq:function mIq(d){this.a=d},
mMw:function mMw(d){this.a=d},
mMn:function mMn(d){this.a=d},
mMo:function mMo(d){this.a=d},
mFT:function mFT(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
mFK:function mFK(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
mFw:function mFw(d,e){this.a=d
this.b=e},
mFJ:function mFJ(d,e,f){this.a=d
this.b=e
this.c=f},
mFx:function mFx(d,e){this.a=d
this.b=e},
mKr:function mKr(d){this.a=d},
mIF:function mIF(d,e){this.a=d
this.b=e},
mKs:function mKs(d){this.a=d},
mKt:function mKt(d){this.a=d},
mIE:function mIE(d,e){this.a=d
this.b=e},
mKu:function mKu(){},
mKv:function mKv(d){this.a=d},
mJF:function mJF(d,e){this.a=d
this.b=e},
mKw:function mKw(d){this.a=d},
mKx:function mKx(d){this.a=d},
mJE:function mJE(d,e){this.a=d
this.b=e},
mLP:function mLP(){},
mKy:function mKy(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
b4a:function b4a(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
cok:function cok(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
kx8:function kx8(d){this.a=d},
kx_:function kx_(d,e){this.a=d
this.b=e},
b2A:function b2A(d,e){this.c=d
this.a=e},
cej:function cej(){this.d=$
this.c=this.a=null},
jpp:function jpp(d){this.a=d},
jpi:function jpi(d){this.a=d},
joO:function joO(d,e){this.a=d
this.b=e},
jpj:function jpj(d){this.a=d},
joN:function joN(d,e){this.a=d
this.b=e},
jpk:function jpk(d){this.a=d},
joM:function joM(d,e){this.a=d
this.b=e},
n4y:function n4y(d){this.a=d},
n3W:function n3W(d,e){this.a=d
this.b=e},
n__:function n__(d){this.a=d},
mZZ:function mZZ(d){this.a=d},
n_0:function n_0(){},
n_1:function n_1(d){this.a=d},
n_2:function n_2(d){this.a=d},
mZO:function mZO(d,e){this.a=d
this.b=e},
mZP:function mZP(d,e){this.a=d
this.b=e},
n_4:function n_4(d){this.a=d},
mX7:function mX7(d){this.a=d},
mY2:function mY2(d,e,f){this.a=d
this.b=e
this.c=f},
mYE:function mYE(d,e){this.a=d
this.b=e},
mWU:function mWU(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mX8:function mX8(d,e,f){this.a=d
this.b=e
this.c=f},
mX9:function mX9(d){this.a=d},
mXa:function mXa(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
n_X:function n_X(d){this.a=d},
n_Y:function n_Y(d){this.a=d},
n_W:function n_W(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
mVG:function mVG(d,e){this.a=d
this.b=e},
mVF:function mVF(){},
cqb:function cqb(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
eLD:function eLD(d,e,f){this.c=d
this.d=e
this.a=f},
neZ:function neZ(){},
nf_:function nf_(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
neT:function neT(d,e,f){this.a=d
this.b=e
this.c=f},
dJs:function dJs(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
j4X:function j4X(d,e){this.a=d
this.b=e},
bCT:function bCT(d,e,f,g,h,i,j){var _=this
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
nlh:function nlh(){},
nl_:function nl_(d){this.a=d},
nkL:function nkL(d){this.a=d},
nkM:function nkM(d){this.a=d},
njZ:function njZ(d){this.a=d},
nlY:function nlY(d,e){this.a=d
this.b=e},
nm9:function nm9(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
ni2:function ni2(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
njB:function njB(d){this.a=d},
nih:function nih(d){this.a=d},
nij:function nij(d){this.a=d},
nii:function nii(d){this.a=d},
nto:function nto(){},
nt6:function nt6(){},
a_I:function a_I(d,e){this.c=d
this.a=e},
AV:function AV(d,e,f){this.c=d
this.d=e
this.a=f},
K8:function K8(d,e,f){this.c=d
this.d=e
this.a=f},
bx9:function bx9(d,e){this.c=d
this.a=e},
kEh:function kEh(d){this.a=d},
c3C:function c3C(d,e){this.c=d
this.a=e},
ezz:function ezz(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
lUz:function lUz(d){this.a=d},
lUy:function lUy(d,e){this.a=d
this.b=e},
lUx:function lUx(d){this.a=d},
lUw:function lUw(d){this.a=d},
cCW:function cCW(d,e){this.c=d
this.a=e},
oDK(d,e,f,g,h,i){return new E.acQ(g,i,d,h,!0,e,f,null)}},F,E,K,A_,AG,A0,Aa,AH,AI,AJ,AK,A1,R,G,M,Q,N,T,Ab,AL,AM,Ac,Ad,O,Ae,Af,AN,AO,Ag,Ah,X,AP,AQ,Ai,AR,AS,AT,Aj,A4,Ak,AU,A5,AV,AW,Al,AX,Am,AY,AZ,B_,An,B0,B1,Ao,V,Ap,B2,B3,Aq,Ar,As,At,B4,Au,P,S,B5,U,I,L,B6,A6,B7,Av,B8,B9,A2,Ba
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
A.cdL.prototype={
p(){return new A.ce2()}}
A.ce2.prototype={
gey(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.am(x.ch.c.b,w)
v=this.d=new I.cv(new B.dQ(w,C.cT,C.bK),$.a5())}return v},
gji(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.am(x.ch.c.c,w)
v=this.e=new I.cv(new B.dQ(w,C.cT,C.bK),$.a5())}return v},
l(){var x=this.gey(),w=$.a5()
x.k1$=w
x.id$=0
x=this.gji()
x.k1$=w
x.id$=0
this.R()},
cGq(){var x=this,w=null,v=x.a
if(v.c.a.c.oy(v.d).length===0)return E.acR(C.ar,F.eJ5,w,B.d(new D.e(x.a.c.a.c.b.b).i("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w)
v=x.a
return new A0.te(v.c.a.c,v.d,new A.jf5(),new A.jf6(x),new B.a6V(20,4,12),w)},
cGv(){return new B_.to(new A.jh8(this),new A.jh9(this),null)},
ce(){var x=0,w=B.ak(y.H),v=this
var $async$ce=B.al(function(d,e){if(d===1)return B.ah(e,w)
for(;;)switch(x){case 0:x=2
return B.aa(v.a.c.bP(),$async$ce)
case 2:if(e&&v.c!=null)v.a.c.a.c.ef(null)
return B.ai(null,w)}})
return B.aj($async$ce,w)},
dt(d){return this.d9M(d)},
l3(){return this.dt(null)},
d9M(d){var x=0,w=B.ak(y.H),v,u=this,t
var $async$dt=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:x=3
return B.aa(u.a.c.bP(),$async$dt)
case 3:if(!f||u.c==null){x=1
break}t=u.a
if(d==null)t.c.a.c.e_(G.eV)
else t.c.a.c.q3(d)
case 1:return B.ai(v,w)}})
return B.aj($async$dt,w)},
cGr(d,e){var x,w,v=this,u=null,t=B.a([],y.p),s=d.r,r=v.a,q=d.c
if(s==null){s=D.am(q,r.c.a.c.b.b)
r=D.mc(q.a[0])===G.eh?F.b3B:F.b3C
x=v.c
x.toString
t.push(E.oDF(1.3333333333333333,B.R(new E.j0(r,20,E.dT(x).a.f,u,u),u,u),s))}else{r=D.am(q,r.c.a.c.b.b)
t.push(E.oDF(1.3333333333333333,AT.w3(C.I,u,!1,Ac.iZ,u,!1,u,s,u,u),r))}s=d.w
r=s<1
if(r)t.push(F.eJv)
x=v.a.c.a.c.b.b
q=B.d(D.am(q,x),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
if(r)s=new D.e(x).qu(s)
else{s=new D.e(x).jL(d.d)
x=v.a.c.a.c
w=x.b.b===G.a5?"\u060c ":" \xb7 "
x=s+w+x.aN(d.e)
s=x}s=B.d(s,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=r?E.Ju(!0,K.a2x,new A.jfQ(v,d),u,new D.e(v.a.c.a.c.b.b).i("Cancel upload","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0641\u0639","\u30a2\u30c3\u30d7\u30ed\u30fc\u30c9\u3092\u4e2d\u6b62","Hochladen abbrechen"),!0):u
r=r?u:new A.jfR(v,e,d)
return E.AF(new B.a_(!0,new B.u(48,u,new B.ab(C.I,u,C.Y,C.l,t,u),u),u),r,!1,s,q,x)},
cGp(d,e){var x,w,v,u,t,s=this,r=null,q=s.a.c.a.c.pa(d.a),p=B.a([],y.J)
for(x=q.length,w=0;w<q.length;q.length===x||(0,B.B)(q),++w){v=q[w]
if(!(v.w<1))p.push(v)}x=y.p
u=B.a([new M.qA(new A.jes(s,d),new A.jet(s,e,d),r)],x)
if(q.length!==0){x=B.a([],x)
for(t=q.length,w=0;w<q.length;q.length===t||(0,B.B)(q),++w)x.push(s.cGr(q[w],p))
u.push(E.bk0(x,r,r))}return B.h(u,C.k,r,C.b,C.j,8,C.c)},
cGu(d,e){var x=this.c
x.toString
return E.eVd(new A.jgt(this,d,e),x,y.H)},
cGt(d){var x,w,v=this,u=null,t=v.a.c.a.c.jT(d.a)
if(t==null||v.c==null)return
x=v.a.c.ger()
w=v.c
w.toString
x=$.aD.CW$.x.u(0,x.c)
if(x==null)x=w
w=v.a.c.a.c.b.b
E.eVe(x,B.d(new D.e(w).pl(D.am(d.c,w)),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(new D.e(v.a.c.a.c.b.b).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.jg5(v,t))},
h(d){return new B.aY(new A.jmo(this,d),null,this.a.c.a.c,null)}}
A.dS1.prototype={
h(d){var x=null,w=E.dT(d).a
return new B5.oM(x,new B.af(new B.at(w.b,x,new B.cj(new B.aC(w.w,1,C.P,-1),C.p,C.p,C.p),x,x,x,x,C.V),C.R,new B.n(new B.L(0,8,0,8+Math.ceil(B.U(d,C.b_,y.w).w.r.d)),this.c,x),x),x)}}
A.cfh.prototype={
h(d){return E.Yg(this.d,!0,null,null,null,this.c)}}
A.b6b.prototype={
p(){return new A.eKX()},
kf(d){return this.f.$1(d)}}
A.eKX.prototype={
ge0(){var x=this.d
return x===$?this.d=An.n1(this.a.e):x},
l(){var x=this.ge0(),w=x.c
w.k1$=$.a5()
w.id$=0
x.cs()
this.R()},
biP(d){var x,w,v,u,t,s,r=null,q=this.c
q.toString
x=E.dT(q)
q=this.a.c.b.b
w=d.c
v=D.am(w,q)
w=D.mc(w.a[0])===G.eh?F.b3B:F.b3C
u=x.a.f
t=M.vW(d)
s=q===G.a5?"\u060c ":" \xb7 "
return B.J(r,r,r,new B1.rS(d,B.R(B.h(B.a([new E.j0(w,40,u,r,r),B.d(t+s+new D.e(q).i("No preview","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0639\u0627\u064a\u0646\u0629","\u30d7\u30ec\u30d3\u30e5\u30fc\u306a\u3057","Keine Vorschau"),r,r,r,r,r,r,r,r,r,x.b.r.v(u),r,r,r,r,r)],y.p),C.i,r,C.b,C.f,8,C.c),r,r),Ac.id,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,d.r!=null,r,r,r,r,r,v,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.n,r)},
h(d){var x,w,v,u=this,t=u.a,s=t.c,r=s.b.b,q=t.d
t=y.w
x=B.U(d,C.a2,t).w.a.a<600
w=x?Ao.nI(d,360,96,720):Math.max(Ao.nI(d,360,96,720),Math.min(480,B.U(d,C.a2,t).w.a.a-96))
v=E.dT(d)
t=u.ge0()
return new V.ui(t,u.a.d.length,new B.aY(new A.nc0(u,q,new D.e(r),x,w,v,s,d),null,t,null),null)}}
A.cis.prototype={
h(d){return new B.a_(!0,new B.fl(!0,At.pc(this.c,Ba.Cg),null),null)}}
A.cvx.prototype={
h(d){var x=null
if(!this.c)return this.d
return new B.af(new B.at(x,x,new B.j6(C.p,C.p,new B.aC(E.dT(d).a.w,1,C.P,-1),C.p),x,x,x,x,C.V),C.cJ,this.d,x)}}
A.brO.prototype={
h(d){return new B.n(new B.L(0,this.c?0:6,0,0),new E.SO(this.e,Au.b4,null),null)}}
A.b4a.prototype={
p(){return new A.cok(this.$ti.m("cok<1>"))}}
A.cok.prototype={
h(d){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c,m=y.p,l=B.a([],m)
for(x=p.$ti,w=H.a1(p.a.d,0,x.c),v=J.S(w.a),w=w.b,u=new H.a2(v,w),x=x.m("Yi<1>");u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.N(B.Z())
s=t.b
r=B.a([],m)
if(t.a>0)r.push(A2.eK)
q=p.d
if(q===$)q=p.d=p.a.f
r.push(new E.Yi(s,q,new A.kx8(p),o,new B.K(p.a.e.$1(s),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,x))
C.d.D(l,r)}return B.J(o,o,o,B.h(l,C.v,o,C.b,C.f,0,C.c),!0,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.n,o)}}
A.b2A.prototype={
p(){return new A.cej()}}
A.cej.prototype={
gcj(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.ay
w=$.cK()
v=M.uE(x.j(0,B.T(B.ag(w),B.ao(w),B.aB(w)+(1-B.b_(w)),0,0,0,0))?w:u.a.c.ay)
u.d!==$&&B.aF()
u.d=v
t=v}return t},
l(){var x=this.gcj()
x.k1$=$.a5()
x.id$=0
this.R()},
h(d){return new B.aY(new A.jpp(this),null,this.gcj(),null)}}
A.cqb.prototype={
h(d){var x=null,w=E.dT(d),v=w.a,u=this.c,t=this.d,s=w.b,r=B.d(u,x,x,2,x,x,x,x,x,x,s.r.v(v.f),x,x,x,x,x)
return new E.SO(B.J(x,x,x,E.AF(x,this.e,!1,B.d(t,x,x,2,x,x,x,x,x,x,s.b.v(v.e),x,x,x,x,x),r,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,u+", "+t,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),Au.b4,x)}}
A.eLD.prototype={
h(d){var x=null,w=E.dT(d),v=w.a,u=$.cK(),t=B.T(B.ag(u),B.ao(u),B.aB(u)+(1-B.b_(u)),0,0,0,0),s=C.q.cp(C.d.aT(this.d,480,new A.neZ())+479,480)*480,r=w.b.r
return new E.SO(B.h(B.a([B.d(this.c.ap(s),x,x,x,x,x,x,x,x,x,r.v(v.f),x,x,x,x,x),A2.eK,I.P(new H.a4(new A.nf_(this,t,r,s,v),x),1)],y.p),C.k,x,C.b,C.j,0,C.c),AA.nQ,Aa.jL)}}
A.dJs.prototype={
h(d){return new H.a4(new A.j4X(this,E.dT(d).a),null)}}
A.bCT.prototype={
ger(){var x=this.d
return x===$?this.d=AG.BD(new A.nlh()):x},
ghW(){var x,w=this,v=w.w
if(v===$){x=AJ.AG(w.a.c,AK.pY)
w.w!==$&&B.aF()
w.w=x
v=x}return v},
gfp(){var x=this.x
return x===$?this.x=M.vp(this.a.c):x},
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
return B.aa(E.eVd(new A.nl_(r),p,y.y),$async$bP)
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
bo(d){return this.bBb(d)},
bBb(d){var x=0,w=B.ak(y.H),v,u=this,t
var $async$bo=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:x=3
return B.aa(u.bP(),$async$bo)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.ch!=null?4:5
break
case 4:t.ef(null)
x=6
return B.aa($.aD.gpR(),$async$bo)
case 6:case 5:if(u.c!=null)u.a.c.e_(d)
case 1:return B.ai(v,w)}})
return B.aj($async$bo,w)},
eo(){var x=0,w=B.ak(y.H),v=this,u
var $async$eo=B.al(function(d,e){if(d===1)return B.ah(e,w)
for(;;)switch(x){case 0:x=2
return B.aa(v.bo(G.bj),$async$eo)
case 2:if(v.c!=null&&v.a.c.r===G.bj){u=v.a.c
u.e_(G.bj)
u.dx=0
u.O()}return B.ai(null,w)}})
return B.aj($async$eo,w)},
d2(d){return this.d5C(d)},
d5C(d){var x=0,w=B.ak(y.H),v=this,u,t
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
if(v.f)if(!x.y)if(v.r===G.cu){v=v.ch
v=(v==null?w:v.ghN())===!0&&x.a.c.jO()}else v=u
else v=u
else v=u
if(v){AL.xc()
v=x.ger()
u=x.c
u.toString
v=$.aD.CW$.x.u(0,v.c)
if(v==null)v=u
E.eVe(v,B.d(new D.e(x.a.c.b.b).i("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
iK(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.y)return
x=q.c
x.toString
o=new D.e(o.b.b).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.B)
for(v=0;v<5;++v){u=G.bJ[v]
t=new D.e(q.a.c.b.b)
s=u.a
w.push(new E.Js([t.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),t.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],new A.nlY(q,u),new E.j0(F.aQV[s],p,p,p,p),p,C.am,p))}w.push(new E.Js(new D.e(q.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.mI4(q),K.xb,p,C.am,p))
w.push(new E.Js(new D.e(q.a.c.b.b).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.giQ(),F.b3Q,p,C.am,p))
t=q.a.c
if(t.ch!=null){t=new D.e(t.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=R.eM()
w.push(new E.Js(t,q.gir(),F.b3O,p,C.am,A1.j4(s,new B.cM(C.d1,!R.eM(),!1,!1,r,C.aS),!0)))}E.cJM(x,w,o)},
tl(d,e,f,g){var x=null
return E.dcS(E.Ju(g,new E.j0(d,x,x,x,x),f,x,e,!1),e)},
Jd(d,e,f){return this.tl(d,e,f,!1)},
gfJ(){var x,w,v,u=this,t="Commands",s=u.c
s.toString
s=B.U(s,C.a2,y.w).w
x=u.gln()
w=u.a
if(s.a.a<600)s=u.tl(K.a2w,new D.e(w.c.b.b).i(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),x,!0)
else{s=new D.e(w.c.b.b).i(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=R.eM()
x=u.tl(F.eIQ,s+"  "+A1.j4(w,new B.cM(C.fD,!R.eM(),!1,!1,v,C.aS),!0),x,!0)
s=x}return s},
tS(d,e,f){var x=null,w=B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),v=this.c
v.toString
v=B.U(v,C.a2,y.w).w.a.a<600?16:24
return H.ek(!0,B.h(B.a([new E.a4y(w,x,f,!0,v,x),I.P(e,1)],y.p),C.k,x,C.b,C.j,0,C.c),!0,!1,C.J,!0,!0)},
YM(d,e){return this.tS(d,e,C.ar)},
apf(d,e,f){return new H.a4(new A.nm9(this,f,e,d),null)},
vQ(d){return this.apf(d,!1,1136)},
AX(d,e){return this.apf(d,!1,e)},
cQj(d,e,f){return new H.a4(new A.ni2(this,f,e,d),null)},
iu(d){var x,w,v,u,t=null,s=this.a.c
switch(s.at.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).i("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).i("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.acR(B.a([E.km(B.d(P.W(v).gio(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,!1,t,s.ge3(),!1)],y.p),F.eJ7,x,w,K.PO)
s=w
break
case 0:s=new D.e(s.b.b).i("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=y.p
w=B.a([],x)
for(u=0;u<4;++u){v=B.a([],x)
if(u>0)v.push(T.au)
v.push(F.eJt)
C.d.D(w,v)}s=B.J(t,t,t,B.h(w,C.k,t,C.b,C.j,0,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.n,t)
break
default:s=t}return s},
h(d){return new B.aY(new A.njB(this),null,this.a.c,null)}}
A.a_I.prototype={
h(d){var x=null,w=E.dT(d)
return new B.n(F.czj,B.J(x,x,x,B.d(this.c,x,x,2,x,x,x,x,x,x,w.b.r.z2(w.a.f,0.8),x,x,x,x,x),!1,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.n,x),x)}}
A.AV.prototype={
h(d){var x=null,w=B.a([],y.p),v=this.c
if(v!=null)w.push(new A.a_I(v,x))
w.push(E.bk0(this.d,x,x))
return B.h(w,C.k,x,C.b,C.j,0,C.c)}}
A.K8.prototype={
h(d){var x=this.c
return new B.t(new B.A(x,1/0,x,1/0),B.R(this.d,1,1),null)}}
A.bx9.prototype={
h(d){var x,w=null,v=E.dT(d).a,u=C.q.a7(C.d.el(G.bo,new A.kEh(this)),3)
A:{if(0===u){x=v.x
break A}if(1===u){x=v.z
break A}x=v.Q
break A}return new B.af(new B.at(x,w,w,B.b4(4),w,w,w,C.V),C.R,AF.a4d,w)}}
A.c3C.prototype={
p(){return new A.ezz(new B.ar(null,y.t))}}
A.ezz.prototype={
gfV(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pO()
w=M.vK(x,v.a.c,$.pMa())
w.dq()
v.d!==$&&B.aF()
v.d=w
u=w}return u},
l(){this.gfV().l()
this.R()},
h(d){return new B.aY(new A.lUz(this),null,this.gfV().b,null)}}
A.cCW.prototype={
p(){var x=null,w=y.d,v=y.z
return new A.bCT(new I.cv(L.bz,$.a5()),new B.ar(x,w),new B.ar(x,w),new B.ar(x,v),new B.ar(x,v),new B.ar(x,v),new B.ar(x,v))}}
var z=a.updateTypes(["~(fc)","z(br)","Jt(c)","~()","~(eB?)","lL<~>(eG)","a4(c,b?)","a4A<~>(b(c))","be<~>()","ez(c,A)","~(SP)","Jt(c,b?)","c8(c,b,hD)","aJe(c,+comment,opensDay,position(+at,id,person,status,task,text(aW,m,m,ei?,m,+(m,m,m,m)),z,jM))","b6(c,cv,~()?)","aJj(c,z)","j0(m{expanded!z})","V<cB>(V<q>)","b6b(c)","AV()","kW<m>(c,A)","kU<a8?>(c,b?)","be<~>(eC)","aJq()","Ah(c,A)","brO(c,w)","eO(c,A)","aJu(c,cS)","K(c,br,cN<br>)","w(cN<br>)","b(c,cS)","ez(c,b?)","~(e5)","~(e4)","hV(c,b?)","~(V<dK>)","f8(c)","~(~(fc))","be<~>([m?])","~(ew)","b2A(c)","~(f2)","m(el)","~(el)","m(q,fD)","m(br)","b(c,br)","AV(c,ik<aW>)","b6(c,A)","be<~>(br)","~(fV)","acU(b)","~(Y<dK>)"])
A.jf5.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,E.dT(d).b.r.v(E.dT(d).a.f),C.a1,x,x,x,x)},
$S:71}
A.jf6.prototype={
$2(d,e){var x=e.a.a,w=x[2],v=w==="maya"?S.cd:S.fg,u=this.a.a.c.a.c,t=u.b.b
t=D.am(x[5],t)
w=u.aN(w)
u=x[0]
return E.dcy(null,e.c,w,v,x[3],t,u)},
$S:z+13}
A.jh8.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mz(x.d,d)},
$S:1}
A.jh9.prototype={
$3(d,e,f){var x=null,w=this.a
return I.E(B.a([I.P(E.OV(C.am,!1,e,!0,x,x,x,new D.e(w.a.c.a.c.b.b).i("Write a comment","\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627","\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f","Kommentar schreiben"),x,x,x,4,1,!1,x,x,x,x,x),1),E.BH(!1,B.d(new D.e(w.a.c.a.c.b.b).i("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,f)],y.p),C.cA,x,C.b,C.j,8,x,x)},
$S:z+14}
A.jfQ.prototype={
$0(){return this.a.a.c.a.c.jT(this.b.a)},
$S:0}
A.jfR.prototype={
$0(){var x=this.b
return this.a.cGu(x,C.d.dV(x,this.c))},
$S:0}
A.jes.prototype={
$1(d){return this.a.a.c.a.c.mh(this.b.a,d)},
$S:98}
A.jet.prototype={
$2(d,e){var x=this.a,w=x.a.c.a.c.b.b,v=new D.e(w).i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),u=new D.e(w).i("Add files","\u0625\u0636\u0627\u0641\u0629 \u0645\u0644\u0641\u0627\u062a","\u30d5\u30a1\u30a4\u30eb\u3092\u8ffd\u52a0","Dateien hinzuf\xfcgen")
w=!this.b?new D.e(w).i("Drop files here, or add them from your device.","\u0623\u0641\u0644\u062a \u0627\u0644\u0645\u0644\u0641\u0627\u062a \u0647\u0646\u0627 \u0623\u0648 \u0623\u0636\u0641\u0647\u0627 \u0645\u0646 \u062c\u0647\u0627\u0632\u0643.","\u3053\u3053\u306b\u30d5\u30a1\u30a4\u30eb\u3092\u30c9\u30ed\u30c3\u30d7\u3059\u308b\u304b\u3001\u30c7\u30d0\u30a4\u30b9\u304b\u3089\u8ffd\u52a0\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Dateien hier ablegen oder vom Ger\xe4t hinzuf\xfcgen."):new D.e(w).i("Proofs and photos from the site.","\u0646\u0645\u0627\u0630\u062c \u0648\u0635\u0648\u0631 \u0645\u0646 \u0627\u0644\u0645\u0648\u0642\u0639.","\u6821\u6b63\u5237\u308a\u3084\u73fe\u5730\u306e\u5199\u771f\u306a\u3069\u3002","Korrekturen und Fotos vom Ort.")
return E.p9E(u,e,C.am,v,w,new A.jdK(x,this.c),null)},
$S:z+15}
A.jdK.prototype={
$0(){return this.a.a.c.a.c.nr(this.b.a)},
$S:0}
A.jgt.prototype={
$1(d){var x=this.a
return new A.b6b(x.a.c.a.c,this.b,this.c,x.gcGs(),null)},
$S:z+18}
A.jg5.prototype={
$0(){var x=this.a.a.c.a.c,w=x.a
w.pu(this.b)
x.ax=w.gfA()
x.O()
return null},
$S:0}
A.jmo.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.ch
if(v==null||v.c.a!==w.d)return C.ae
return new B.aY(new A.jlK(x,v,this.b),null,v,null)},
$S:11}
A.jlK.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=this,a3=null,a4="Priority",a5="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a6="Priorit\xe4t",a7=a2.b,a8=a7.c,a9=a7.d?a7.jE(new D.e(a2.a.a.c.a.c.b.b)):C.dN,b0=a2.a,b1=b0.a.c.c
b1.toString
b1=B.O(b1,C.z)
b1=b1==null?a3:b1.gP()
b1=(b1==null?C.x:b1).W(15)
x=a7.b
w=!x
v=w&&b0.a.c.a.c.x===G.fX
u=B.U(b2,C.a2,y.w).w.a.a>=600
t=E.hur(a8.a,a3,K.PN)
s=new D.e(b0.a.c.a.c.b.b).i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
s=E.OV(C.am,!1,b0.gey(),!0,a9.u(0,"title"),a3,a3,a3,a3,s,a3,1,a3,!1,new A.jku(b0,a7),a3,a3,a3,a3)
r=new D.e(b0.a.c.a.c.b.b).i("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
r=E.OV(C.am,!1,b0.gji(),!0,a3,a3,a3,a3,a3,r,a3,7,3,!1,new A.jkv(b0,a7),a3,a3,a3,a3)
q=new D.e(b0.a.c.a.c.b.b).i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.T(2020,1,1,0,0,0,0)
o=B.T(2040,12,31,0,0,0,0)
o=E.p9A($.cK(),a9.u(0,"due"),p,q,o,a7.grs(),a8.f)
q=new D.e(b0.a.c.a.c.b.b).i("Estimate (minutes)","\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642","\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09","Sch\xe4tzung (Minuten)")
q=E.p9N(a9.u(0,"estimate"),q,480,5,new A.jkw(a7,a8),a3,5,a8.r)
p=b0.a.c.a.c.b.b
n=new D.e(p).i(a4,a5,"\u512a\u5148\u5ea6",a6)
p=new D.e(p).i(a4,a5,"\u512a\u5148\u5ea6",a6)
m=B.a([],y.q)
for(l=y.R,k=0;k<3;++k){j=G.iQ[k]
i=new D.e(b0.a.c.a.c.b.b)
m.push(new E.wa(j,[i.i("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),i.i("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),i.i("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][j.a],l))}l=new D.e(b0.a.c.a.c.b.b).i("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
i=y.p
h=B.a([],i)
for(g=a8.x,k=0;k<3;++k){f=G.bT[k]
e=new D.e(b0.a.c.a.c.b.b)
h.push(new E.a4z([e.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),e.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),e.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][f.a],g.k(0,f),new A.jkx(a7,f),a3))}h=Al.i3(L.D,h,L.aq,C.w,8,8)
g=a8.y
e=b0.a.c.a.c.b.b
d=a8.z
e=B.a([new B.cL(B.J(a3,a3,g,E.AF(a3,new A.jkz(a7,a8),!1,a3,B.d(new D.e(e).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new A.cis(E.bjY(!1,a3,new A.jkA(a7,a8),a3,!1,g),a3)),!1,a3,a3,a3,a3,a3,!1,a3,!1,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.n,a3),a3),new B.cL(B.J(a3,a3,a3,E.AF(a3,new A.jkB(a7,a8),!1,a3,B.d(new D.e(e).i("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new A.cis(E.p9V(a3,new A.jkC(a7,a8),d),a3)),!1,a3,a3,a3,a3,a3,!1,a3,!1,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,d,a3,a3,C.n,a3),a3)],i)
if(d){g=a8.Q
e.push(new B.n(F.cAp,E.oDN(a3,new D.e(b0.a.c.a.c.b.b).i("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),new A.jkD(a7),new P.eB(C.q.cp(g,60),C.q.a7(g,60),0)),a3))}b1=B.a([new B.a6(C.B,a3,a3,t,a3),s,r,new H.a4(new A.jkE(b0,b1/15,a8,a9,a7),a3),o,q,new A.cfh(n,new E.SR(m,a8.w,new A.jkF(a7,a8),!0,p,a3,y.W),a3),new A.cfh(l,h,a3),new A.AV(a3,e,a3)],i)
if(w){w=a7.a
t=b0.cGp(w,!u)
a0=b0.a.c.a.c.a.f.$0()
a1=b0.a.c.a.c.px(w.a,a0)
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
C.d.D(b1,B.a([t,E.p9D(B.a([new E.SQ(r,s),new E.SQ(p,q),new E.SQ(n,w),new E.SQ(m,B.d(a1===0?new D.e(o).i("None yet","\u0644\u0627 \u0634\u064a\u0621 \u0628\u0639\u062f","\u307e\u3060\u3042\u308a\u307e\u305b\u3093","Noch keine"):new D.e(o).ap(a1),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))],y.j))],i))}w=b0.a
w=B.d(x?new D.e(w.c.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe"):new D.e(w.c.a.c.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
t=E.Ju(!0,K.ais,b0.gj_(),a3,P.W(b2).gdE(),!1)
s=b0.a.c
b1=I.P(s.apf(new A.jkG(b0,a7,u,a2.c,a8,v,b1),u,640),1)
if(v)a7=b0.cGv()
else{x=s.c
x.toString
r=R.eM()
r=A1.j4(x,new B.cM(C.d1,!R.eM(),!1,!1,r,C.aS),!0)
a7=a7.ghN()?b0.a.c.gir():a3
r=E.dcS(E.BH(!1,B.d(new D.e(b0.a.c.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),F.b3O,!1,a3,a7),r)
a7=r}return I.ko(!1,B.h(B.a([new E.a4y(w,t,C.ar,!0,20,a3),b1,new A.dS1(s.cQj(a7,u,640),a3)],i),C.k,a3,C.b,C.j,0,C.c),new A.jkH(b0),y.X)},
$S:z+21}
A.jku.prototype={
$1(d){return this.b.pv(d,this.a.a.c.a.c.b.b)},
$S:1}
A.jkv.prototype={
$1(d){return this.b.pr(d,this.a.a.c.a.c.b.b)},
$S:1}
A.jkE.prototype={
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
t=E.oDC(x.a.c.a.c.gkX(),r.u(0,"project"),m,w,new A.jhf(q,v),t,!0,v.d,p)
w=x.a.c.a.c.b.b
o=new D.e(w).i("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
w=new D.e(w).i("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
u=B.a([],u)
for(s=0;s<5;++s)u.push(G.aY[s].a)
return I.b3(L.D,B.a([new B.u(l,m,t,m),new B.u(l,m,E.oDC(x.a.c.a.c.gjc(),r.u(0,"assignee"),w,o,new A.jhg(q,v),u,!0,v.e,p),m)],y.p),L.aq,C.w,L.D,12,10,m)},
$S:z+26}
A.jhf.prototype={
$1(d){var x=this.a
x.c=this.b.pg(d)
x.O()
return null},
$S:1}
A.jhg.prototype={
$1(d){var x=this.a
x.c=this.b.pd(d)
x.O()
return null},
$S:1}
A.jkw.prototype={
$1(d){var x
if(d!=null){x=this.a
x.c=this.b.pe(C.h.a0(d))
x.O()}},
$S:103}
A.jkF.prototype={
$1(d){var x=this.a
x.c=this.b.pf(d)
x.O()
return null},
$S:z+39}
A.jkx.prototype={
$1(d){return this.a.nA(this.b)},
$S:3}
A.jkz.prototype={
$0(){var x=this.a,w=this.b
x.c=w.nu(!w.y)
x.O()
return null},
$S:0}
A.jkA.prototype={
$1(d){var x=this.a
x.c=this.b.nu(d===!0)
x.O()
return null},
$S:26}
A.jkB.prototype={
$0(){var x=this.a,w=this.b
x.c=w.nK(!w.z)
x.O()
return null},
$S:0}
A.jkC.prototype={
$1(d){var x=this.a
x.c=this.b.nK(d)
x.O()
return null},
$S:3}
A.jkD.prototype={
$1(d){var x
if(d!=null){x=this.a
x.c=x.c.ph(d.a*60+d.b)
x.O()}},
$S:z+4}
A.jkH.prototype={
$2(d,e){if(!d)this.a.ce()},
$S:47}
A.jkG.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=y.p,n=B.a([],o),m=q.b,l=!m.b
if(l&&q.c){x=q.d.q(y.D).w===C.C?5:-5
w=q.a
v=w.a.c.a.c
u=v.b.b
t=new D.e(u).i("Breadcrumb","\u0645\u0633\u0627\u0631 \u0627\u0644\u062a\u0646\u0642\u0644","\u30d1\u30f3\u304f\u305a\u30ea\u30b9\u30c8","Navigationspfad")
s=m.a
C.d.D(n,B.a([B.eo(new E.bZ3(B.a([new E.Yf(new D.e(u).i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),w.gl2()),new E.Yf(v.bl(s.d),new A.jhM(w,m)),new E.Yf(D.am(s.b,w.a.c.a.c.b.b),p)],y.r),t,p),new B.p(x,0),!0),T.au],o))}if(l){m=q.a
l=m.a.c.a.c
x=l.b.b
w=new D.e(x).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
v=new D.e(x).i("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details")
x=new D.e(x).i("Comments","\u0627\u0644\u062a\u0639\u0644\u064a\u0642\u0627\u062a","\u30b3\u30e1\u30f3\u30c8","Kommentare")
r=l.py(q.e.a)
A:{if(0===r){l=p
break A}l=E.hur(new D.e(m.a.c.a.c.b.b).cF(r),new D.e(m.a.c.a.c.b.b).q2(r),K.PO)
break A}n.push(new E.a4C(B.a([new E.OU(v,p),new E.OU(x,l)],y.g),m.a.c.a.c.x.a,new A.jhe(m),w,p))}n.push(Q.m)
if(q.f)n.push(q.a.cGq())
else for(m=H.a1(q.r,0,y.l),l=J.S(m.a),m=m.b,x=new H.a2(l,m);x.B();){w=x.c
w=w>=0?new B.v(m+w,l.gF()):B.N(B.Z())
v=B.a([],o)
if(w.a>0)v.push(Q.m)
v.push(w.b)
C.d.D(n,v)}return B.h(n,C.k,p,C.b,C.j,0,C.c)},
$S:217}
A.jhM.prototype={
$0(){return this.a.dt(this.b.a.d)},
$S:0}
A.jhe.prototype={
$1(d){return this.a.a.c.a.c.rV(B8.mp[d])},
$S:2}
A.nc0.prototype={
$2(a4,a5){var x,w,v=this,u=null,t="Remove file",s="\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0644\u0641",r="Datei entfernen",q="Schlie\xdfen",p=v.b,o=v.a,n=p[C.q.E(o.ge0().b,0,p.length-1)],m=new A.ncJ(o,a4,n),l=new A.nd3(a4),k=v.c,j=E.km(B.d(k.i(t,s,"\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664",r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!0,u,m,!1),i=E.BH(!1,B.d(k.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b",q),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!1,u,l),h=v.d,g=v.e,f=v.f,e=k.jL(n.d),d=k.a,a0=d===G.a5,a1=a0?"\u060c ":" \xb7 ",a2=v.r,a3=a2.aN(n.e)
a2=a2.a.f.$0()
a0=a0?"\u060c ":" \xb7 "
x=y.p
f=B.a([new H.a4(new A.nbT(o,h,p,k,g,f),u),B.d(e+a1+(a3+a0+k.hQ(n.f,a2)),u,u,u,u,u,u,u,u,u,f.b.r.v(f.a.f),u,u,u,u,u)],x)
if(h)f.push(new B.n(B2.ej,I.E(B.a([I.P(j,1),I.P(i,1)],x),C.i,u,C.b,C.j,8,u,u),u))
w=B.h(f,C.k,u,C.b,C.f,10,C.c)
p=h?400:g+44
d=B.d(D.am(n.c,d),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
o=v.w
g=B.U(o,C.a2,y.w).w
o=B.O(o,C.z)
o=o==null?u:o.gP()
o=Math.max(160,g.a.b-80-(o==null?C.x:o).W(184))
g=I.a7(w,C.l,u,C.t,u,u,u,u,u,u,!1,C.y)
m=h?C.ar:B.a([E.km(B.d(k.i(t,s,"\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664",r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!0,u,m,!1),E.BH(!1,B.d(k.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b",q),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!1,u,l)],x)
return new E.Jt(d,new B.t(new B.A(0,1/0,0,o),g,u),m,p,u)},
$S:z+11}
A.ncJ.prototype={
$0(){B.aE(this.b,!1).aP(null)
this.a.a.kf(this.c)},
$S:0}
A.nd3.prototype={
$0(){B.aE(this.a,!1).aP(null)
return null},
$S:0}
A.nbT.prototype={
$2(d,e){var x,w,v=this,u=null,t="Attachments",s="\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a",r=v.a,q=v.c,p=v.d,o=v.e
if(v.b)r=An.nr(!1,u,C.l,r.ge0(),u,0,new A.nat(r,q),q.length,u,new A.nau(e,o,p,v.f),!1,B0.hn,u,p.i(t,s,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),u,C.J,1)
else{x=r.ge0()
w=q.length
p=E.p9x(x,Math.min(e.b,o)*3/4,new A.nav(r,q),w,p.i(t,s,"\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"))
r=p}return r},
$S:8}
A.nat.prototype={
$2(d,e){return this.a.biP(this.b[e])},
$S:56}
A.nau.prototype={
$3(d,e,f){var x=this,w=null,v=x.a.b,u=B.a([new B.u(w,Math.min(v,x.b)*3/4,e,w)],y.p),t=f.b,s=f.a
if(t*48<=v)u.push(E.oDH(f.f,s,t))
else{v=x.d
u.push(B.d(x.c.qg(s+1,t),w,w,w,w,w,w,w,w,w,v.b.r.v(v.a.f),C.a1,w,w,w,w))}return B.h(u,C.i,w,C.b,C.f,8,C.c)},
$S:z+12}
A.nav.prototype={
$2(d,e){return this.a.biP(this.b[e])},
$S:56}
A.kNr.prototype={
$1(d){var x=this.a.r.gaL()
return x==null?null:x.hd()},
$S:52}
A.kO6.prototype={
$1(d){return A_.nB(!1,new A.kNi(this.a),C.ab,null,C.ab,A_.nZ(),y.H)},
$S:z+5}
A.kNi.prototype={
$3(d,e,f){var x=this.a
return new B.aY(new A.kMW(x),null,x.a.c,null)},
$S:93}
A.kMW.prototype={
$2(d,e){return new H.a4(new A.kMz(this.a),null)},
$S:z+6}
A.kMz.prototype={
$2(d,e){var x,w=this.a,v=w.a.c
if(v.z===G.fQ)return A.q8N(w)
x=e.b>=840
return Ag.mQ(new A.kKZ(x,w),new A.kL_(),new A.kL0(w),new A.kL1(w,x),400,new A.kL2(w),v.Q,x,y.N)},
$S:8}
A.kL2.prototype={
$1(d){var x
if(d==null){x=this.a.a.c
x.Q=null
x.O()}},
$S:39}
A.kL1.prototype={
$1(d){var x=this.b,w=this.a
return new A.cvx(x,x?new A0.fg(A.pjT(w,!0),null):A.pjT(w,!1),null)},
$S:7}
A.kL_.prototype={
$1(d){return E.hvW(d,null,y.H)},
$S:z+7}
A.kKZ.prototype={
$2(d,e){var x=this.b
return this.a?new A0.fg(A.pkg(x,e,!1),null):A.pkg(x,e,!0)},
$S:48}
A.kL0.prototype={
$1(d){var x,w,v=null,u=this.a,t=B.d(new D.e(u.a.c.b.b).i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),s=u.c
s.toString
s=B.U(s,C.a2,y.w).w.a.a<600?16:24
u=u.a.c
x=u.at
u=u.b.b
w=B.d(new D.e(u).i("Choose a project","\u0627\u062e\u062a\u0631 \u0645\u0634\u0631\u0648\u0639\u064b\u0627","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3092\u9078\u629e","Projekt ausw\xe4hlen"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return B.h(B.a([new E.a4y(t,v,C.ar,!0,s,v),I.P(H.ek(!0,A.prG(Aq.jQ(E.acR(C.ar,F.eJ2,B.d(new D.e(u).i("Its stage, budget and hours show here.","\u062a\u0638\u0647\u0631 \u0647\u0646\u0627 \u0645\u0631\u062d\u0644\u062a\u0647 \u0648\u0645\u064a\u0632\u0627\u0646\u064a\u062a\u0647 \u0648\u0633\u0627\u0639\u0627\u062a\u0647.","\u9032\u884c\u6bb5\u968e\u30fb\u4e88\u7b97\u30fb\u4f5c\u696d\u6642\u9593\u304c\u3053\u3053\u306b\u8868\u793a\u3055\u308c\u307e\u3059\u3002","Hier stehen Phase, Budget und Stunden."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w,v),!1,!1,!1,!1,x===N.cY)),!0,!1,C.J,!0,!1),1)],y.p),C.k,v,C.b,C.j,0,C.c)},
$S:154}
A.kKh.prototype={
$1(d){var x=this.a.a.c
x.z=B9.mT[d]
x.O()
return null},
$S:2}
A.kG1.prototype={
$1(d){var x=this.a
return B.h(B.a([A.pkH(x),x.iu(new A.kFD(this.b,x))],y.p),C.k,null,C.b,C.j,16,C.c)},
$S:217}
A.kFD.prototype={
$0(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=null
if(this.a){x=this.b
w=x.ghW()
x=new E.aJv(w.b,w.gun(),new A.kEY(x),w.gu3(),new D.e(x.a.c.b.b).i("Projects by client","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639 \u062d\u0633\u0628 \u0627\u0644\u0639\u0645\u064a\u0644","\u30af\u30e9\u30a4\u30a2\u30f3\u30c8\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte nach Kunden"),f,y.A)}else{x=y.p
w=B.a([],x)
for(v=this.b,u=M.tc(v.a.c),t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.B)(u),++r){q=u[r].a
p=B.a([],x)
for(o=M.pU(v.a.c,q),n=o.length,m=0;m<o.length;o.length===n||(0,B.B)(o),++m){l=o[m]
k=l.a
j=v.a.c.bl(k)
i=v.a.c
h=i.b.b
g=new D.e(h)
k=B.a([[g.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),g.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit"),g.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),g.i("Delivered","\u062a\u0645 \u0627\u0644\u062a\u0633\u0644\u064a\u0645","\u7d0d\u54c1\u6e08\u307f","Ausgeliefert")][l.c.a],new D.e(h).jk(M.ks(i,k),l.f)],s)
if(h===G.a5)i="\u060c "
else i=" \xb7\xa0"
p.push(new E.OT(new B.K(j,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f),new B.K(C.d.an(k,i),f,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f),f,A.pjq(v,l,3),new A.kEZ(v,l),!1,f))}w.push(new A.AV(M.kL(v.a.c,q),p,f))}x=B.h(w,C.k,f,C.b,C.j,24,C.c)}return x},
$S:28}
A.kEY.prototype={
$2$expanded(d,e){var x=null
return new E.j0(J.fK(this.a.ghW().b.a.$1(d))?F.eIE:F.a2v,x,x,x,x)},
$S:z+16}
A.kEZ.prototype={
$0(){var x=this.a.a.c
x.Q=this.b.a
x.O()
return null},
$S:0}
A.kEP.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=this.b,m=o.c
m.toString
x=E.dT(m)
w=x.b
v=o.a.c.fd(n)
m=w.d
u=B.d(o.a.c.aN(n),p,p,p,p,p,p,p,p,p,m,p,p,p,p,p)
t=o.a.c.b.b
s=N.ed.u(0,n)
s.toString
r=w.f
q=x.a.f
t=B.d(D.am(s,t),p,p,p,p,p,p,p,p,p,r.v(q),p,p,p,p,p)
s=o.a
if(v==null)s=new D.e(s.c.b.b).i("No timer running","\u0644\u0627 \u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u306f\u6b62\u307e\u3063\u3066\u3044\u307e\u3059","Kein Timer l\xe4uft")
else{s=s.c.b.b
s=new D.e(s).mC(D.am(v.b,s))}m=B.d(s,p,p,p,p,p,p,p,p,p,m,p,p,p,p,p)
o=o.a.c
return B.h(B.a([u,t,m,B.d(new D.e(o.b.b).yw(M.JQ(o,n)),p,p,p,p,p,p,p,p,p,r.v(q),p,p,p,p,p)],y.p),C.v,p,C.b,C.f,4,C.c)},
$S:7}
A.kIN.prototype={
$2(a2,a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Hours used",e="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062a\u062e\u062f\u0645\u0629",d="Verbrauchte Stunden",a0=this.a,a1=this.b
if(a0.a.c.ax.a[5].u(0,a1)==null)return C.ae
x=M.pT(a0.a.c,a1)
w=M.ks(a0.a.c,a1)
v=E.dT(a2)
u=v.b
t=v.a
s=x.c.gjK()
r=V.x_(a0.a.c,a1)
q=y.w
p=B.U(a2,C.a2,q).w
o=a0.gfp()
n=o.pC(a1)
m=a0.a.c.b.b
l=new D.e(m).i("Budget","\u0627\u0644\u0645\u064a\u0632\u0627\u0646\u064a\u0629","\u4e88\u7b97","Budget")
m=B.d(new D.e(m).i("h","\u0633\u0627\u0639\u0629","\u6642\u9593","h"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
k=E.OV(C.am,!1,n,!0,o.ch,g,g,g,L.dF,l,g,1,g,!1,o.gpL(),g,g,g,m)
m=B.d(new D.e(a0.a.c.b.b).i(f,e,"\u4f7f\u7528\u3057\u305f\u6642\u9593",d),g,g,g,g,g,g,g,g,g,u.f.tv(t.f,K.Oz),g,g,g,g,g)
o=x.f
l=new D.e(a0.a.c.b.b).jk(w,o)
n=a0.c
n.toString
j=y.p
n=I.b3(L.dU,B.a([m,B.d(l,g,g,g,g,g,g,g,g,g,E.dT(n).b.f,g,g,g,g,g)],j),L.aq,C.w,L.D,0,8,g)
l=Math.min(w,o)
m=a0.a.c.b.b
i=B.h(B.a([new B.a_(!0,n,g),E.p9L(o*0.9/60,o/60,0,new D.e(m).i(f,e,"\u4f7f\u7528\u3057\u305f\u6642\u9593",d),new D.e(m).jk(w,o),l/60)],j),C.k,g,C.b,C.j,8,C.c)
l=new D.e(a0.a.c.b.b).i("Dates","\u0627\u0644\u062a\u0648\u0627\u0631\u064a\u062e","\u671f\u9593","Zeitraum")
o=B.T(2026,1,1,0,0,0,0)
m=B.T(2027,12,31,0,0,0,0)
h=E.p9B($.cK(),o,l,m,new A.kHg(a0,a1),new E.SP(x.d,x.e))
m=B.d(a0.a.c.bl(a1),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
o=a0.c
o.toString
q=B.U(o,C.a2,q).w.a.a<600?16:24
o=this.c
if(o){n=a0.c
n.toString
n=E.Ju(!0,K.ais,new A.kHh(a0),g,P.W(n).gdE(),!1)}else n=g
l=B.a([],j)
if(o)l.push(a0.gfJ())
return I.ko(!1,B.h(B.a([new E.a4y(m,n,l,!1,q,g),I.P(H.ek(!0,a0.AX(new A.kHi(a0,x,u,t,s,a1,p.a.a>=600,k,h,i,r,w,new A.kIZ()),720),!0,!1,C.J,!0,!1),1)],j),C.k,g,C.b,C.j,0,C.c),new A.kHj(a0),y.X)},
$S:11}
A.kIZ.prototype={
$1(d){var x,w,v,u,t=B.a([],y.e)
for(x=H.a1(d,0,y.i),w=J.S(x.a),x=x.b,v=new H.a2(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.N(B.Z())
t.push(new P.cB(u.a,u.b))}return t},
$S:z+17}
A.kHg.prototype={
$1(d){return this.a.a.c.oZ(this.b,d.a,d.b)},
$S:z+10}
A.kHj.prototype={
$2(d,e){var x
if(!d){x=this.a.a.c
x.Q=null
x.O()}},
$S:47}
A.kHh.prototype={
$0(){var x=this.a.a.c
x.Q=null
x.O()
return null},
$S:0}
A.kHi.prototype={
$1(a0){var x,w,v,u,t,s,r,q,p,o=this,n=null,m="Hours to date",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u062d\u062a\u0649 \u0627\u0644\u0622\u0646",k="Stunden bisher",j=o.a,i=o.b,h=o.c,g=y.p,f=I.E(B.a([I.P(B.d(M.kL(j.a.c,i.b),n,n,n,n,n,n,n,n,n,h.f.v(o.d.f),n,n,n,n,n),1),A.pjq(j,i,4)],g),C.i,n,C.b,C.j,16,n,n),e=y.s,d=B.a([],e)
for(x=0;x<4;++x){w=G.ly[x]
v=new D.e(j.a.c.b.b)
d.push([v.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),v.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit"),v.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),v.i("Delivered","\u062a\u0645 \u0627\u0644\u062a\u0633\u0644\u064a\u0645","\u7d0d\u54c1\u6e08\u307f","Ausgeliefert")][w.a])}f=B.a([f,new E.bk9(d,i.c.a,n)],g)
d=o.e
if(d!=null)f.push(new B.a6(C.B,n,n,E.km(B.d(new D.e(j.a.c.b.b).pq(d),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),F.eIV,!1,n,new A.kG8(j,o.f),!1),n))
f=B.a([B.h(f,C.k,n,C.b,C.j,16,C.c)],g)
d=o.w
v=o.x
u=o.y
if(o.r)f.push(B.h(B.a([I.E(B.a([I.P(d,1),I.P(v,1)],g),C.v,n,C.b,C.j,24,n,n),u],g),C.k,n,C.b,C.j,16,C.c))
else f.push(B.h(B.a([d,v,u],g),C.k,n,C.b,C.j,16,C.c))
d=j.a.c.b.b
v=o.z
u=v.c
t=o.as
f.push(B.h(B.a([new A.a_I(new D.e(d).i(m,l,"\u3053\u308c\u307e\u3067\u306e\u6642\u9593",k),n),E.p9t(u,new A.kG9(j),220,new D.e(d).i(m,l,"\u3053\u308c\u307e\u3067\u306e\u6642\u9593",k),new D.e(d).Ix(o.Q,i.f,u.length),B.a([new P.dj(new D.e(j.a.c.b.b).i("Budget","\u0627\u0644\u0645\u064a\u0632\u0627\u0646\u064a\u0629","\u4e88\u7b97","Budget"),t.$1(v.a)),new P.dj(new D.e(j.a.c.b.b).i("Hours","\u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u4f5c\u696d\u6642\u9593","Stunden"),t.$1(v.b))],y.c),S.eI)],g),C.k,n,C.b,C.j,16,C.c))
v=new D.e(j.a.c.b.b).i("Team","\u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0","Team")
t=B.a([],g)
for(i=H.a1(i.r,0,y.N),d=J.S(i.a),i=i.b,u=new H.a2(d,i),h=h.d;u.B();){s=u.c
s=s>=0?new B.v(i+s,d.gF()):B.N(B.Z())
r=s.b
q=A.bDt(j.a.c.aN(r))
p=j.a
if(s.a===0){s=p.c
p=s.b.b
s=B.a([s.aN(r),new D.e(j.a.c.b.b).i("Lead","\u0627\u0644\u0645\u0633\u0624\u0648\u0644","\u30ea\u30fc\u30c0\u30fc","Leitung")],e)
if(p===G.a5)p="\u060c "
else p=" \xb7\xa0"
p=C.d.an(s,p)
s=p}else s=p.c.aN(r)
t.push(A.q8f(j,r,new I.b6(C.w,C.b,C.f,C.i,n,C.c,n,8,B.a([new B.a_(!0,new E.Jr(q,32,n,n),n),new I.au(1,C.Q,new B.K(s,n,h,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n)],g),n)))}f.push(B.h(B.a([new A.a_I(v,n),I.b3(L.D,t,L.aq,C.w,L.D,8,24,n)],g),C.k,n,C.b,C.j,16,C.c))
i=j.a.c
e=i.b.b
d=o.f
f.push(B.h(B.a([new A.a_I(new D.e(e).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n),B.d(new D.e(e).ps(M.vL(i,d)),n,n,n,n,n,n,n,n,n,h,n,n,n,n,n),new B.a6(C.B,n,n,E.km(B.d(new D.e(j.a.c.b.b).i("Show tasks","\u0639\u0631\u0636 \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u8868\u793a","Aufgaben anzeigen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),F.b3R,!1,n,new A.kGa(j,d),!1),n)],g),C.k,n,C.b,C.j,16,C.c))
return B.h(f,C.k,n,C.b,C.j,24,C.c)},
$S:217}
A.kG8.prototype={
$0(){return this.a.a.c.p8(this.b)},
$S:0}
A.kG9.prototype={
$1(d){return new D.e(this.a.a.c.b.b).ti(C.h.a0(d*60))},
$S:5}
A.kGa.prototype={
$0(){return this.a.a.c.p_(this.b)},
$S:0}
A.kJO.prototype={
$1(d){var x=this.a
return B.h(B.a([A.pkH(x),x.iu(new A.kJt(x))],y.p),C.k,null,C.b,C.j,16,C.c)},
$S:217}
A.kJt.prototype={
$0(){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=B.a([],y.p)
for(x=this.a,w=y.s,v=0;v<5;++v){u=G.aY[v].a
t=A.bDt(x.a.c.aN(u))
s=x.a.c.aN(u)
r=x.a.c.b.b
q=N.ed.u(0,u)
q.toString
q=D.am(q,r)
p=x.a.c
o=new D.e(p.b.b)
if(u==="maya"){n=$.cK()
n=p.fI(B.T(B.ag(n),B.ao(n),B.aB(n)+(1-B.b_(n)),0,0,0,0))
p=n}else{p=N.hK.u(0,u)
if(p==null)p=0}p=B.a([q,o.i(o.ap(p)+" this week",o.ap(p)+" \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031"+o.ap(p),o.ap(p)+" diese Woche")],w)
if(r===G.a5)r="\u060c "
else r=" \xb7\xa0"
l.push(new E.OT(new B.K(s,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),new B.K(C.d.an(B.a([C.d.an(p,r),A.q80(x,u)],w),"\n"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),new B.a_(!0,new E.Jr(t,36,m,m),m),m,m,!1,m))}return new A.AV(m,l,m)},
$S:z+19}
A.ljW.prototype={
$1(d){return new D.e(this.a.a.c.b.b).ap(C.h.a0(d))},
$S:5}
A.ljM.prototype={
$1(d){return new D.e(this.a.a.c.b.b).ap(C.h.a0(d*60))},
$S:5}
A.ljN.prototype={
$1(d){return new D.e(this.a.a.c.b.b).ap(C.h.a0(d*60))},
$S:5}
A.mBh.prototype={
$1(d){var x=this.a.f.gaL()
return x==null?null:x.hd()},
$S:52}
A.mB8.prototype={
$1(d){return A_.nB(!1,new A.mAs(this.a),C.ab,null,C.ab,A_.nZ(),y.H)},
$S:z+5}
A.mAs.prototype={
$3(d,e,f){var x=this.a
return new B.aY(new A.mAd(x),null,x.a.c,null)},
$S:93}
A.mAd.prototype={
$2(d,e){return new H.a4(new A.mzZ(this.a),null)},
$S:z+6}
A.mzZ.prototype={
$2(d,e){var x=e.b>=840,w=x&&this.a.a.c.y===G.dP,v=x&&!w,u=this.a,t=u.a.c.ch
t=t==null?null:t.c.a
return Ag.mQ(new A.mzW(u,v),new A.myO(),new A.myP(u),new A.myQ(u,v,x,w),464,new A.myR(u),t,v,y.N)},
$S:z+20}
A.myR.prototype={
$1(d){if(d==null)this.a.a.c.ef(null)},
$S:39}
A.myQ.prototype={
$1(d){var x=this,w=x.a,v=x.b
return w.ger().rj(new A.cvx(v,A.qeu(w,x.d,x.c),null),v)},
$S:7}
A.myO.prototype={
$1(d){return E.hvW(d,null,y.H)},
$S:z+7}
A.mzW.prototype={
$2(d,e){var x=this.a
return x.ger().ue(new H.a4(new A.myA(e,x),null),this.b)},
$S:48}
A.myA.prototype={
$2(d,e){var x
if(e.b<96)x=C.ae
else{x=this.a
x=new A.cdL(this.b,x,new H.ax(x,y.O))}return x},
$S:8}
A.myP.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=new D.e(t.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
t=t.at===N.cY&&t.gje().length!==0
x=u.a.c.b.b
w=B.d(new D.e(x).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return u.YM(s,A.prG(Aq.jQ(E.acR(C.ar,F.eIX,B.d(new D.e(x).i("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w,v),!1,!1,!1,!1,t)))},
$S:7}
A.mt9.prototype={
$0(){return A.poU(this.a)},
$S:0}
A.muP.prototype={
$1(d){return d.lr()},
$S:z+0}
A.msF.prototype={
$0(){return A.ml_(this.a)},
$S:9}
A.mtk.prototype={
$1(d){return A.mvj(this.a,d)},
$S:z+22}
A.mwS.prototype={
$1(d){var x=this.a.a.c
new A.mvC(d).$1(x.c)
x.O()
return null},
$S:1}
A.mvC.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.mwT.prototype={
$0(){return this.a.a.c.oc()},
$S:0}
A.mwU.prototype={
$1(d){var x=this.a.a.c
new A.mvB().$1(x.c)
x.O()
return null},
$S:3}
A.mvB.prototype={
$1(d){return d.a=G.fW},
$S:z+0}
A.mwV.prototype={
$1(d){var x=this.a.a.c
new A.mvA(this.b).$1(x.c)
x.O()
return null},
$S:3}
A.mvA.prototype={
$1(d){var x=B.aV(d.d,y.N)
x.aw(0,this.a)
return d.d=x},
$S:z+0}
A.mwW.prototype={
$1(d){var x=this.a.a.c
new A.mvz(this.b).$1(x.c)
x.O()
return null},
$S:3}
A.mvz.prototype={
$1(d){var x=B.aV(d.e,y.N)
x.aw(0,this.a)
return d.e=x},
$S:z+0}
A.mwX.prototype={
$1(d){var x=this.a.a.c
new A.mvy(this.b).$1(x.c)
x.O()
return null},
$S:3}
A.mvy.prototype={
$1(d){var x=B.aV(d.f,y.n)
x.aw(0,this.a)
return d.f=x},
$S:z+0}
A.my5.prototype={
$1(d){var x,w,v,u,t,s=y.p,r=B.a([],s)
for(x=H.a1(d,0,y.l),w=J.S(x.a),x=x.b,v=new H.a2(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.N(B.Z())
t=B.a([],s)
if(u.a>0)t.push(W.jk)
t.push(u.b)
C.d.D(r,t)}return B.h(r,C.k,null,C.b,C.j,0,C.c)},
$S:73}
A.mwY.prototype={
$1(d){var x=this,w=B.aL(x.b,y.l)
w.push(x.c.iu(new A.mvx(x.d)))
return x.a.$1(w)},
$S:66}
A.mvx.prototype={
$0(){return this.a},
$S:z+23}
A.mwZ.prototype={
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
else r.push(new A.a_I(new D.e(l.a.c.b.b).ms(p),n))
p=y.p
r=B.a([new A8.m5(o.b.$1(r),n)],p)
if(o.f&&q.length!==0)r.push(new A8.m5(A.qeE(l),n))
else r.push(Aw.Mp(new A.mvw(q,l),q.length,n))
return I.uC(0,n,C.l,n,C.t,n,L.i1,n,n,n,!1,n,C.y,!1,B.a([new I.D4(new B.ae(k,v,m-u-w,t+x.r.d+s),new B6.Pi(r,n),n)],p))},
$S:z+24}
A.mvw.prototype={
$2(d,e){var x=this.a[e]
return new A.brO(e===0,A.qcS(this.b,x),new H.ax("task-well-row-"+x.a,y.O))},
$S:z+25}
A.mjE.prototype={
$1(d){},
$S:26}
A.mjF.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.lW(v.a):x.d2(v)},
$S:0}
A.mjG.prototype={
$0(){var x=this.a,w=this.b
return A.bB7(x,w,new A.miS(x,w,this.c))},
$S:0}
A.miS.prototype={
$0(){return this.a.a.c.iM(this.b,!this.c.y)},
$S:0}
A.mjH.prototype={
$0(){return A.poI(this.a,this.b)},
$S:0}
A.mkA.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.mkB.prototype={
$1(d){return d.y},
$S:z+1}
A.mkC.prototype={
$0(){var x=this.a,w=this.b
return A.bB7(x,w,new A.mkj(x,w,this.c))},
$S:0}
A.mkj.prototype={
$0(){return this.a.a.c.iM(this.b,!this.c)},
$S:0}
A.mkD.prototype={
$0(){return A.eFg(this.a,this.b)},
$S:0}
A.mkE.prototype={
$0(){return A.poI(this.a,this.b)},
$S:0}
A.mv_.prototype={
$2(d,e){var x=this.a
return E.dcS(E.Ju(!0,F.eJ0,e.e,null,x,!1),x)},
$S:z+27}
A.muy.prototype={
$0(){var x=null,w=this.a,v=w.a.c.pP(this.b),u=w.ger(),t=w.c
t.toString
u=$.aD.CW$.x.u(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.eVe(u,B.d(new D.e(t).i("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.mum(w,v))},
$S:0}
A.mum.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pZ(this.b)
x.ax=w.gfA()
x.O()
return null},
$S:0}
A.muc.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bo[w]
t.push(new E.OT(new B.K(D.am(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.K8(24,new A.bx9(v.a,u),u),u,new A.mtO(d,v),!1,u))}return B.h(t,C.k,u,C.b,C.f,0,C.c)},
$S:154}
A.mtO.prototype={
$0(){B.aE(this.a,!1).aP(this.b.a)
return null},
$S:0}
A.mud.prototype={
$0(){return this.a.a.c.pb(this.b,this.c)},
$S:0}
A.myp.prototype={
$3(d,e,f){var x=null
return B.d(this.a.a.c.gfF().vL(e,f.a),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)},
$S:z+28}
A.myq.prototype={
$1(d){return d.a==="title"?3:2},
$S:z+29}
A.mrv.prototype={
$1(d){var x=null,w=this.a,v=w.gj3(),u=this.b.a
if(v===0)w=new D.e(u.c.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{v=u.c.b.b
w=new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(v).cF(w.gj3())+")"}return E.km(B.d(w,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),F.eJ3,!1,x,d,!1)},
$S:51}
A.mrm.prototype={
$2(d,e){return this.a.$1(e.e)},
$S:z+30}
A.mrn.prototype={
$2(d,e){var x=this.a
return new B.t(new B.A(0,1/0,0,C.h.E(B.U(d,C.a2,y.w).w.a.b-240,240,1/0)),new B.aY(new A.mqN(x),null,x.a.c,null),null)},
$S:181}
A.mqN.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.a.c
u=A.pog(v,u.c,u.gi4(),!0)
x=A.poq(v)
return I.a7(B.h(B.a([u,Q.m,new B.a6(C.B,w,w,E.acL(B.d(new D.e(v.a.c.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x,!1),w)],y.p),C.k,w,C.b,C.f,0,C.c),C.l,w,C.t,w,w,w,w,w,w,!1,C.y)},
$S:z+31}
A.moe.prototype={
$1(d){return this.a.$1(new A.mmQ(d))},
$S:19}
A.mmQ.prototype={
$1(d){return d.d=this.a},
$S:z+0}
A.mof.prototype={
$1(d){return this.a.$1(new A.mmP(d))},
$S:z+32}
A.mmP.prototype={
$1(d){return d.a=this.a},
$S:z+0}
A.mog.prototype={
$1(d){return this.a.$1(new A.mmO(d))},
$S:z+33}
A.mmO.prototype={
$1(d){return d.b=this.a},
$S:z+0}
A.moi.prototype={
$1(d){return this.a.$1(new A.mmN(d))},
$S:z+52}
A.mmN.prototype={
$1(d){return d.f=this.a},
$S:z+0}
A.moj.prototype={
$1(d){return this.a.$1(new A.mmM(d))},
$S:19}
A.mmM.prototype={
$1(d){return d.e=this.a},
$S:z+0}
A.mok.prototype={
$1(d){return this.a.$1(new A.mmL(d))},
$S:68}
A.mmL.prototype={
$1(d){return d.e=J.nJ(this.a)},
$S:z+0}
A.mol.prototype={
$1(d){return this.a.$1(new A.mmK(d))},
$S:z+35}
A.mmK.prototype={
$1(d){return d.f=J.nJ(this.a)},
$S:z+0}
A.msO.prototype={
$0(){return A.moX(this.a)},
$S:9}
A.mqo.prototype={
$1(d){return new AX.f8(new A.mq3(this.a,this.b),null)},
$S:z+36}
A.mq3.prototype={
$2(d,e){var x=this.b
return A.pog(this.a,x,new A.mpv(e,x),!1)},
$S:170}
A.mpv.prototype={
$1(d){return this.a.$1(new A.mp7(d,this.b))},
$S:z+37}
A.mp7.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.mqn.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b
return B.a([E.acL(B.d(new D.e(v).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.mq4(w,d),!1),E.BH(!1,B.d(new D.e(v).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.mq5(w,this.b,d))],y.p)},
$S:213}
A.mq4.prototype={
$0(){A.poU(this.a)
this.b.$0()},
$S:0}
A.mq5.prototype={
$0(){var x=this.a.a.c
new A.mpw(this.b).$1(x.c)
x.O()
this.c.$0()},
$S:0}
A.mpw.prototype={
$1(d){return d.ko(0,this.a)},
$S:z+0}
A.npx.prototype={
$2(d,e){var x=null
return I.a7(new B.t(new B.A(0,1/0,e.d,1/0),B.R(this.a,x,x),x),C.l,x,C.t,x,x,x,x,x,x,!1,C.y)},
$S:z+9}
A.nyp.prototype={
$1(d){return this.a.aP(d)},
$0(){return this.$1(null)},
$S(){return this.b.m("~([0?])")}}
A.nyq.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.nxS(d,u.e))
if(r==null)r=C.ar
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cF(r)
if(v.gaf(r)>1)C.d.D(w,v.ko(r,v.gaf(r)-1))
w.push(E.acL(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.nxT(d),!1))
if(v.gf9(r))w.push(v.gb1(r))
return new E.Jt(s,x,w,400,t)},
$S:z+2}
A.nxS.prototype={
$1(d){B.aE(this.a,!1).aP(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.m("~([0?])")}}
A.nxT.prototype={
$0(){B.aE(this.a,!1).aP(null)
return null},
$S:0}
A.mMY.prototype={
$1(d){var x,w,v,u,t=null,s=d>=760,r=this.a,q=new D.e(r.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p=B.a([],y.g)
for(x=0;x<2;++x){w=Ap.f9[x]
v=new D.e(r.a.c.b.b)
p.push(new E.OU([v.i("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.i("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],t))}u=new E.a4C(p,r.a.c.w.a,new A.mMO(r),q,t)
q=y.p
p=B.a([],q)
if(s)p.push(I.E(B.a([I.P(u,1),Ad.kB,new B.u(320,t,A.ppj(r),t)],q),C.i,t,C.b,C.j,0,t,t))
else C.d.D(p,B.a([u,Q.m,A.ppj(r)],q))
p.push(Q.m)
p.push(r.iu(new A.mMP(r,d,s)))
return B.h(p,C.k,t,C.b,C.j,0,C.c)},
$S:217}
A.mMO.prototype={
$1(d){var x=this.a.a.c
x.w=Ap.f9[d]
x.O()
return null},
$S:2}
A.mMP.prototype={
$0(){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.a.c.w
A:{if(B4.Gn===o){x=A.qaF(p)
w=A.qaN(p)
if(this.c){v=B.aL(A.pmE(p),y.l)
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
s=B.a([new X.hk(v,150*(u/15),16,q),O.b0,new X.hk(B.a([w,A.pm1(p,264)],s),300*(t/15),16,q)],s)
p=s}else{v=A.pmE(p)
u=p.c
u.toString
u=B.O(u,C.z)
u=u==null?q:u.gP()
t=y.p
u=B.a([new X.hk(v,150*((u==null?C.x:u).W(15)/15),16,q),O.b0,w,O.b0],t)
if(x!=null)C.d.D(u,B.a([x,O.b0],t))
u.push(A.pm1(p,220))
p=u}p=B.h(p,C.k,q,C.b,C.j,0,C.c)
break A}r=G.Gm===o
if(r&&this.c){p=I.E(B.a([I.P(A.ppg(p),2),A6.eJ,I.P(A.ppd(p,!0),3)],y.p),C.v,q,C.b,C.j,0,q,q)
break A}if(r){p=B.h(B.a([A.ppg(p),O.b0,A.ppd(p,!1)],y.p),C.k,q,C.b,C.j,0,C.c)
break A}p=q}return p},
$S:28}
A.mGB.prototype={
$0(){return this.a.a.c.jU(-1)},
$S:0}
A.mGC.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.c
s.toString
s=E.dT(s)
x=t.c
x.toString
w=s.b.e.v(E.dT(x).a.e)
t=t.a.c
v=new D.e(t.b.b).qv(t.ay,!0)
t=this.b
return B.d(A9.uy(d,t,w)<=e.b?t:C.A.kN(v," \u2013 "," \u2013\n"),u,u,u,u,u,u,u,u,u,w,C.a1,u,u,u,u)},
$S:108}
A.mGD.prototype={
$0(){return this.a.a.c.jU(1)},
$S:0}
A.mGs.prototype={
$1(d){var x=this.a.a.c
return new D.e(x.b.b).ap(x.hr(this.b)[B.b_(d)-1])},
$S:210}
A.mGl.prototype={
$1(d){var x=this.a.a.c
x.fx.a2(0,this.b,d)
x.O()
return null},
$S:126}
A.mGk.prototype={
$1(d){return d.a[0].j(0,this.a)},
$S:95}
A.mNh.prototype={
$1(d){return new D.e(this.a.a.c.b.b).ap(C.h.a0(d*60))},
$S:5}
A.mIc.prototype={
$0(){return A.mHf(this.a)},
$S:9}
A.mHX.prototype={
$1(d){return new A.b2A(this.a.a.c,this.b)},
$S:z+40}
A.mHW.prototype={
$1(d){var x=null
return B.a([E.BH(!1,B.d(new D.e(this.b.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),K.xb,!1,x,new A.mHt(this.a,d))],y.p)},
$S:221}
A.mHt.prototype={
$0(){var x=this.a.gaL()
x=x==null?null:x.a.c.pJ(x.gcj())
if(x===!0)this.b.$1(!0)},
$S:0}
A.mIq.prototype={
$0(){return A.mM_(this.a)},
$S:9}
A.mMw.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.Jt(B.d(new D.e(w).i("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,B.a([E.acL(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.mMn(d),!1),E.BH(!1,B.d(new D.e(w).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.mMo(d))],y.p),400,x)},
$S:z+2}
A.mMn.prototype={
$0(){B.aE(this.a,!1).aP(!1)
return null},
$S:0}
A.mMo.prototype={
$0(){B.aE(this.a,!1).aP(!0)
return null},
$S:0}
A.mFT.prototype={
$0(){return this.bAe()},
bAe(){var x=0,w=B.ak(y.H),v=this,u,t,s,r,q,p,o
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
return B.aa(A.nxs(new A.mFJ(p,u,r),new A.mFK(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ai(null,w)}})
return B.aj($async$$0,w)},
$S:9}
A.mFK.prototype={
$1(d){var x=this,w=x.f
return new A.b4a(x.b,x.c,x.d,x.e,new A.mFw(x.a,w),null,w.m("b4a<0>"))},
$S(){return this.f.m("b4a<0>(c)")}}
A.mFw.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.m("~(0)")}}
A.mFJ.prototype={
$1(d){var x=null
return B.a([E.BH(!1,B.d(new D.e(this.b.a.c.b.b).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.mFx(this.a,d))],y.p)},
$S(){return this.c.m("V<b>(~([0?]))")}}
A.mFx.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.mKr.prototype={
$1(d){var x=this.a
new A.mIF(x,d).$0()
x.O()
return null},
$S:z+41}
A.mIF.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.mKs.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).i("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).tF(d)},
$S:5}
A.mKt.prototype={
$1(d){var x=this.a
new A.mIE(x,d).$0()
x.O()
return null},
$S:10}
A.mIE.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.mKu.prototype={
$1(d){return d.c},
$S:z+42}
A.mKv.prototype={
$1(d){var x=this.a
new A.mJF(x,d).$0()
x.O()
return null},
$S:z+43}
A.mJF.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.mKw.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).ap(C.h.a0(d*60))},
$S:z+44}
A.mKx.prototype={
$1(d){var x=this.a
new A.mJE(x,d).$0()
x.O()
return null},
$S:10}
A.mJE.prototype={
$0(){return this.a.e=C.h.a0(this.b*60)},
$S:0}
A.mLP.prototype={
$1(d){var x,w,v,u,t,s=y.p,r=B.a([],s)
for(x=H.a1(d,0,y.l),w=J.S(x.a),x=x.b,v=new H.a2(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.N(B.Z())
t=B.a([],s)
if(u.a>0)t.push(O.b0)
t.push(u.b)
C.d.D(r,t)}return B.h(r,C.k,null,C.b,C.j,0,C.c)},
$S:73}
A.mKy.prototype={
$1(d){var x=this,w=x.a,v=x.b,u=x.d,t=x.e,s=y.p
if(d>=760)w=I.E(B.a([I.P(w.$1(B.a([v,x.c],s)),1),Ad.kB,I.P(w.$1(B.a([u,t,x.f],s)),1)],s),C.v,null,C.b,C.j,0,null,null)
else{v=B.a([v,u,t],s)
u=x.r.c
u.toString
if(!(B.U(u,C.a2,y.w).w.a.a<600))v.push(x.f)
v.push(x.c)
w=w.$1(v)}return w},
$S:66}
A.kx8.prototype={
$1(d){var x
if(d==null)return
x=this.a
x.n(new A.kx_(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.m("~(1)")}}
A.kx_.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.jpp.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gcj(),p=q.f?q.jE(r):C.dN,o=r.i("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.pz(q.a,q.b),m=B.T(2020,1,1,0,0,0,0),l=B.T(2040,12,31,0,0,0,0)
n=E.p9C($.cK(),p.u(0,"start"),m,u,o,l,q.gqy(),n)
l=r.i("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
o=q.c
m=C.q.cp(o,60)
o=C.q.a7(o,60)
o=E.oDN(p.u(0,"end"),l,new A.jpi(t),new P.eB(m,o,0))
m=r.i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
l=B.a([],y.v)
for(x=y.m,w=0;w<3;++w){v=G.bo[w]
l.push(new E.CV(v.a,D.am(v.b,s),x))}s=E.hwf(l,m,new A.jpj(t),q,y.N)
q=r.i("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
m=r.i("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,W.jk,o,W.jk,s,W.jk,E.OV(C.am,!1,u,!0,p.u(0,"note"),u,u,m,u,q,u,5,2,!1,new A.jpk(t),u,u,u,u)],y.p),C.k,u,C.b,C.f,0,C.c)},
$S:62}
A.jpi.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gcj()
new A.joO(x,d).$0()
w.O()}},
$S:z+4}
A.joO.prototype={
$0(){var x=this.b
return this.a.gcj().c=x.a*60+x.b},
$S:0}
A.jpj.prototype={
$1(d){var x=this.a,w=x.gcj()
new A.joN(x,d).$0()
w.O()
return null},
$S:1}
A.joN.prototype={
$0(){return this.a.gcj().d=this.b},
$S:0}
A.jpk.prototype={
$1(d){var x=this.a,w=x.gcj()
new A.joM(x,d).$0()
w.O()
return null},
$S:1}
A.joM.prototype={
$0(){return this.a.gcj().e=this.b},
$S:0}
A.n4y.prototype={
$1(d){var x=this.a
return x.iu(new A.n3W(x,d))},
$S:66}
A.n3W.prototype={
$0(){return A.qii(this.a,this.b)},
$S:28}
A.n__.prototype={
$1(d){return D.am(d.b,this.a.a.c.b.b)},
$S:z+45}
A.mZZ.prototype={
$2(d,e){return A.qhF(this.a,e)},
$S:z+46}
A.n_0.prototype={
$1(d){return d.y},
$S:z+1}
A.n_1.prototype={
$0(){return this.a.bo(G.cu)},
$S:0}
A.n_2.prototype={
$0(){return this.a.bo(G.eW)},
$S:0}
A.mZO.prototype={
$0(){return this.a.d2(this.b)},
$S:0}
A.mZP.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=this.a,l=new D.e(m.a.c.b.b).i("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),k=B.a([],y.p)
if(J.fA(m.a.c.ax.a[0]))k.push(E.AF(n,n,!1,n,B.d(new D.e(m.a.c.b.b).i("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n))
else{x=B.a([],y.T)
for(w=J.S(m.a.c.ax.a[0]),v=this.b,u=e.b;w.B();){t=w.gF()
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
q=p}x.push(new E.acT(s,q,r))}k.push(new B.n(C.cl,new E.bZK(x,B7.ld),n))}return new A.AV(l,k,n)},
$S:z+47}
A.n_4.prototype={
$3$level(d,e,f){var x=f?A4.hO:A4.oa,w=this.a
w=B.bN([0,new Ak.yr(w),1,AE.Wp,2,new Ak.yr(w)],y.S,y.bA)
return Aj.n2(null,B.a([new Aj.hb(null,null,B.a([d,C.ae,e],y.p))],y.Y),w,A4.e6,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:196}
A.mX7.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.mY2.prototype={
$0(){var x,w,v,u,t,s,r,q,p,o,n,m=this.a,l=m.c
l.toString
x=new D.e(m.a.c.b.b).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
w=B.a([],y.B)
for(v=this.b,u=v.length,t=y.s,s=this.c,r=0;r<v.length;v.length===u||(0,B.B)(v),++r){q=v[r]
p=m.a.c
o=p.b.b
n=D.am(q.b,o)
o=s?new D.e(o).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(o).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
w.push(new E.Js(n,new A.mYE(m,q),null,o,B.a([p.bl(q.d)],t),null))}return E.cJM(l,w,x)},
$S:0}
A.mYE.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oV(this.b.a)
x.ax=w.gfA()
x.O()
return null},
$S:0}
A.mWU.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ab:d.dK(s.a)
x=new D.e(t).oF(s)
u=new D.e(u.a.c.b.b).pj(x)
t=w.e
t=w.d?t.e:t.f
return B.J(v,v,v,new B.a6(C.B,v,v,B.jq(B.d(x,N.jM,v,1,v,v,v,v,v,v,w.c.a.cR(t,AC.aa),v,v,v,v,v),C.U),v),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.n,v)},
$S:97}
A.mX8.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.a.c,s=e.b
s.toString
x=t.qe(s)
A:{if(x!=null){t=x.b
s=x.a
w=C.h.E(t/s,0,1)
u=u.a.c.b.b
s=new B.n(AR.dV,B.h(B.a([new E.aJm(w,new D.e(u).i("Time against estimate","\u0627\u0644\u0648\u0642\u062a \u0645\u0642\u0627\u0628\u0644 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u306b\u5bfe\u3059\u308b\u6642\u9593","Zeit gegen\xfcber Sch\xe4tzung"),v),B.d(new D.e(u).pG(t,s),v,v,v,v,v,v,v,v,v,this.b.r.v(this.c.f),v,v,v,v,v)],y.p),C.k,v,C.b,C.j,6,C.c),v)
u=s
break A}u=C.ae
break A}return u},
$S:125}
A.mX9.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:90}
A.mXa.prototype={
$2(d,e){var x,w,v,u,t=this,s=null
if(t.a){x=t.b.a.c
w=x.b.b
x=E.BH(!1,B.d(new D.e(w).i("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),F.eJ4,!1,Ai.iu,x.gp5())
v=t.c.length===0?s:t.d
u=Ah.v0(x,s,s,6,E.km(B.d(new D.e(w).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),F.eJa,!1,Ai.iL,v,!1),8)}else{x=t.c.length===0?s:t.d
u=E.BH(!1,B.d(new D.e(t.b.a.c.b.b).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),F.eJ_,!1,s,x)}x=e.d<1/0?C.ad:C.Q
return new B.u(t.e,s,B.h(B.a([new I.au(1,x,t.f,s),T.au,u],y.p),C.k,s,C.b,C.f,0,C.c),s)},
$S:32}
A.n_X.prototype={
$0(){return this.a.bo(G.cu)},
$S:0}
A.n_Y.prototype={
$0(){return this.a.bo(G.eW)},
$S:0}
A.n_W.prototype={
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
if(p)r.push(B.h(B.a([x,T.au,w],s),C.k,u,C.b,C.j,0,C.c))
else{p=v.e
r.push(new AI.em(I.E(B.a([new B.u(p,u,x,u),Ab.aB,new B.u(p,u,w,u)],s),C.k,u,C.b,C.j,0,u,u),u))}r.push(T.au)
if(e.d<1/0)r.push(I.P(v.f,1))
else{s=q.c
s.toString
s=B.O(s,C.z)
s=s==null?u:s.gP()
r.push(new B.u(u,140*Math.min((s==null?C.x:s).W(15)/15,1.5),v.f,u))}return new B.u(t,u,B.h(r,C.k,u,C.b,C.j,0,C.c),u)},
$S:32}
A.mVG.prototype={
$0(){var x=this.b
return this.a.a.c.iM(B.a([x.a],y.s),!x.y)},
$S:0}
A.mVF.prototype={
$1(d){},
$S:26}
A.neZ.prototype={
$2(d,e){return d>e?d:e},
$S:42}
A.nf_.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=this,a1=null,a2=B.a([],y.s)
for(x=a0.a,w=x.c,v=a0.b,u=w.a===G.a5,t=0;t<7;++t){s=B.T(B.ag(v),B.ao(v),B.aB(v)+t,0,0,0,0)
a2.push(u?G.cj[B.b_(s)-1]:w.gcC()[B.b_(s)-1])}s=a0.c
r=C.d.c2(a2,new A.neT(a3,s,a4.b/7))
a2=y.p
q=B.a([],a2)
for(x=H.a1(x.d,0,y.S),p=J.S(x.a),x=x.b,o=new H.a2(p,x),n=a0.e,m=n.f,l=y.O,k=a0.d,n=n.e;o.B();){j=o.c
j=j>=0?new B.v(x+j,p.gF()):B.N(B.Z())
t=j.a
i=j.b
j=B.T(B.ag(v),B.ao(v),B.aB(v)+t,0,0,0,0)
j=w.gcC()[B.b_(j)-1]
h=w.ap(i)
g=B.T(B.ag(v),B.ao(v),B.aB(v)+t,0,0,0,0)
f=$.cK()
g=g.a===f.a&&g.b===f.b&&g.c===f.c
if(r){e=B.T(B.ag(v),B.ao(v),B.aB(v)+t,0,0,0,0)
e=(u?G.cj[B.b_(e)-1]:w.gcC()[B.b_(e)-1])[0]}else{e=B.T(B.ag(v),B.ao(v),B.aB(v)+t,0,0,0,0)
e=u?G.cj[B.b_(e)-1]:w.gcC()[B.b_(e)-1]}d=B.T(B.ag(v),B.ao(v),B.aB(v)+t,0,0,0,0)
g=B.h(B.a([new I.bw(1,C.ad,new A.dJs(t,i/k,g,a1),a1),A2.eK,new B.K(e,a1,s.v(d.a===f.a&&d.b===f.b&&d.c===f.c?n:m),a1,C.a1,a1,a1,a1,a1,a1,1,a1,a1,a1,a1,a1,new H.ax("today-day-label-"+t,l))],a2),C.k,a1,C.b,C.j,0,C.c)
q.push(new I.bw(1,C.ad,new B.dk(new B.h2(a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,j+", "+h,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,a1,C.n,a1,a1,a1,a1),!1,!1,a1,!0,!1,g,a1),a1))}return I.E(q,C.i,a1,C.b,C.j,0,a1,a1)},
$S:z+48}
A.neT.prototype={
$1(d){return A9.uy(this.a,d,this.b)>this.c-2},
$S:20}
A.j4X.prototype={
$2(d,e){var x,w,v,u,t,s=null,r=C.h.E(e.b*0.45,6,18),q=e.d-1,p=this.a,o=q*C.h.E(p.d,0,1),n=o<2,m=B.a([],y.p)
for(x=this.b,w=x.w,v=0;v<4;++v)m.push(new B.ky(0,q*v/4,0,s,s,s,new B.aG(w,!0,Am.n9,s),s))
q=x.r
m.push(B.dy(0,new B.aG(q,!0,Am.n9,s),s,s,0,0,s,s))
w=n?3:1
if(!n)q=p.e?x.x:x.f
x=n?2:Math.min(r/2,4)
u=n?2:0
x=AH.Ba(new B.aq(u,u),new B.aq(x,x))
u=n?4:r
t=n?4:o
m.push(new B.a6(AB.bk,s,s,new B.n(new B.L(0,0,0,w),new B.af(new B.at(q,s,s,x,s,s,s,C.V),C.R,new B.u(u,t,s,s),new H.ax("today-day-slot-"+p.c,y.O)),s),s))
return new B.ab(C.L,s,C.Y,C.l,m,s)},
$S:142}
A.nlh.prototype={
$1(d){return new E.acU(d,null)},
$S:z+51}
A.nl_.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.Jt(B.d(new D.e(w).i("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(w).i("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.a([E.acL(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.nkL(d),!1),E.km(B.d(new D.e(w).i("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.nkM(d),!1),E.BH(!1,B.d(new D.e(w).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.njZ(d))],y.p),400,x)},
$S:z+2}
A.nkL.prototype={
$0(){B.aE(this.a,!1).aP(null)
return null},
$S:0}
A.nkM.prototype={
$0(){B.aE(this.a,!1).aP(!1)
return null},
$S:0}
A.njZ.prototype={
$0(){B.aE(this.a,!1).aP(!0)
return null},
$S:0}
A.nlY.prototype={
$0(){return this.a.bo(this.b)},
$S:0}
A.nm9.prototype={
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
A.ni2.prototype={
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
x=v?C.I:C.B
return new B.n(new B.ae(r,0,s,0),new B.a6(x,t,t,new B.u(w,t,new B.a6(C.aL,t,t,u.d,t),t),t),t)},
$S:138}
A.njB.prototype={
$2(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Settings",g="Add entry",f="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",e="\u8a18\u9332\u3092\u8ffd\u52a0",d="Eintrag hinzuf\xfcgen",a0="Fieldwork Studio",a1=this.a,a2=a1.a.c
if(!a2.f){a2=a2.b.b
x=B.d(new D.e(a2).i("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return H.ek(!0,B.R(I.a7(E.acR(B.a([E.BH(!1,B.d(new D.e(a2).i("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i,new A.nih(a1))],y.p),F.eJ6,i,x,K.ait),C.l,i,C.t,i,i,new B.L(24,24,24,24),i,i,i,!1,C.y),i,i),!0,!1,C.J,!0,!0)}w=a2.aN("maya")
a2=y.w
x=B.U(a3,C.a2,a2).w.a.a
if(x<600)x=U.bv
else x=x<1024?U.cL:U.bZ
v=x===U.bv
x=B.a([],y.V)
for(u=H.a1(B.a([new B.v(a1.z,S.aM),new B.v(a1.Q,S.by),new B.v(a1.as,S.by),new B.v(a1.at,S.aM)],y.U),0,y.b),t=J.S(u.a),u=u.b,s=new H.a2(t,u);s.B();){r=s.c
r=r>=0?new B.v(u+r,t.gF()):B.N(B.Z())
q=r.a
p=r.b
r=a1.a.c.b.b
x.push(new E.acV(p.a,new B.K(new D.e(r).gkG()[q].a,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.K(new D.e(r).gkG()[q].b,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),p.b))}u=a1.a.c
t=u.dx
s=B.a([],y.E)
for(o=0;o<5;++o){n=G.bJ[o]
r=n.a
m=F.aQV[r]
A:{if(G.eW===n&&v){r=new D.e(a1.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Stunden")
break A}if(G.l1===n&&v){r=new D.e(a1.a.c.b.b).i(h,"\u0627\u0644\u0636\u0628\u0637","\u8a2d\u5b9a","Optionen")
break A}l=new D.e(a1.a.c.b.b)
r=[l.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),l.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),l.i("Projects","\u0627\u0644\u0645\u0634\u0627\u0631\u064a\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekte"),l.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),l.i(h,"\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][r]
break A}s.push(new E.aJg(new E.j0(m,i,i,i,i),r))}r=a1.a.c
m=r.r
r=r.ch==null&&r.Q==null
a2=B.U(a3,C.a2,a2).w.a.a
if(a2<600)a2=U.bv
else a2=a2<1024?U.cL:U.bZ
l=a1.a
if(a2===U.bZ){a2=A.mI4(a1)
a2=E.BH(!1,B.d(new D.e(l.c.b.b).i(g,f,e,d),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),K.xb,!1,i,a2)}else{a2=l.c.b.b
l=new D.e(a2).i(g,f,e,d)
a2=new D.e(a2).i(g,f,e,d)
l=E.dcS(E.Ju(!1,K.xb,A.mI4(a1),i,a2,!1),l)
a2=l}l=A.bDt(w)
k=B.d(w,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
j=a1.a.c
k=E.AF(new AD.aVE(4,18,new E.Jr(l,24,i,i),i),new A.nii(a1),!1,B.d(new D.e(j.b.b).i(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),k,i)
switch(j.r.a){case 0:l=A.qj0(a1)
break
case 1:l=A.qeV(a1)
break
case 2:l=A.q9c(a1)
break
case 3:l=A.qfP(a1)
break
case 4:l=A.qfB(a1)
break
default:l=i}return E.p9Y(new E.bk5(s,m.a,new A.nij(a1),new A0.fg(l,i),i,F.eFb,a2,k,r,i),u.gqA(),t,x)},
$S:141}
A.nih.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.e_(G.bj)
return null},
$S:0}
A.nij.prototype={
$1(d){return this.a.bo(G.bJ[d])},
$S:2}
A.nii.prototype={
$0(){return this.a.bo(G.l1)},
$S:0}
A.nto.prototype={
$1(d){return d.length!==0},
$S:20}
A.nt6.prototype={
$1(d){return(d.length===0?C.dd:new B.hE(d)).gah(0).toUpperCase()},
$S:12}
A.kEh.prototype={
$1(d){return d.a===this.a.c},
$S:113}
A.lUz.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.gfV(),s=t.b,r=B.U(d,v,y.w).w,q=s.d
if(q==null){q=B.O(d,C.z)
q=q==null?v:q.gP()
if(q==null)q=C.x}else q=new B.c1(q)
q=r.qc(!0,q)
r=E.oOe(s.r,s.f,C.a8)
x=E.oOe(s.r,s.f,C.G)
w=v
switch(s.a.a){case 0:break
case 1:w=C.a8
break
case 2:w=C.G
break}return B.fO(E.p9s(w,new A.lUy(u,s),x,!1,new A.cCW(t,u.e),new B.lI(s.b.b,v,v),v,N.il,r,"Stint"),q)},
$S:334}
A.lUy.prototype={
$2(d,e){var x,w,v,u=this.a,t=B.av(y.cl,y.aI)
for(x=[!1,!0],w=0;w<2;++w){v=x[w]
t.a2(0,new B.cM(C.d1,!v,!1,!1,v,C.aS),new A.lUw(u))}e.toString
return new M.hV(this.b,Ay.FF(new At.hf(t,e,null),new A.lUx(u)),null)},
$S:z+34}
A.lUx.prototype={
$0(){var x=this.a.e.gaL()
return x==null?null:x.iK()},
$S:0}
A.lUw.prototype={
$0(){var x=this.a.e.gaL()
return x==null?null:x.hB()},
$S:0};(function installTearOffs(){var x=a._instance_0u,w=a.installInstanceTearOff,v=a._instance_1u
var u
x(u=A.ce2.prototype,"gj_","ce",8)
w(u,"gl2",0,0,null,["$1","$0"],["dt","l3"],38,0,0)
v(u,"gcGs","cGt",50)
x(u=A.bCT.prototype,"giQ","eo",8)
v(u,"gkE","d2",49)
x(u,"gir","hB",3)
x(u,"gln","iK",3)})();(function inheritance(){var x=a.inheritMany
x(B.k,[A.cdL,A.b6b,A.b4a,A.b2A,A.c3C,A.cCW])
x(B.l,[A.ce2,A.eKX,A.cok,A.cej,A.bCT,A.ezz])
x(B.dX,[A.jf5,A.jf6,A.jet,A.jmo,A.jlK,A.jkE,A.jkH,A.nc0,A.nbT,A.nat,A.nav,A.kMW,A.kMz,A.kKZ,A.kIN,A.kHj,A.mAd,A.mzZ,A.mzW,A.myA,A.mwZ,A.mvw,A.mv_,A.mrm,A.mrn,A.mqN,A.mq3,A.npx,A.mGC,A.mKw,A.jpp,A.mZZ,A.mZP,A.mX8,A.mX9,A.mXa,A.n_W,A.neZ,A.nf_,A.j4X,A.nm9,A.ni2,A.njB,A.lUz,A.lUy])
x(B.d7,[A.jh8,A.jh9,A.jes,A.jgt,A.jku,A.jkv,A.jhf,A.jhg,A.jkw,A.jkF,A.jkx,A.jkA,A.jkC,A.jkD,A.jkG,A.jhe,A.nau,A.kNr,A.kO6,A.kNi,A.kL2,A.kL1,A.kL_,A.kL0,A.kKh,A.kG1,A.kEY,A.kEP,A.kIZ,A.kHg,A.kHi,A.kG9,A.kJO,A.ljW,A.ljM,A.ljN,A.mBh,A.mB8,A.mAs,A.myR,A.myQ,A.myO,A.myP,A.muP,A.mtk,A.mwS,A.mvC,A.mwU,A.mvB,A.mwV,A.mvA,A.mwW,A.mvz,A.mwX,A.mvy,A.my5,A.mwY,A.mjE,A.mkA,A.mkB,A.muc,A.myp,A.myq,A.mrv,A.moe,A.mmQ,A.mof,A.mmP,A.mog,A.mmO,A.moi,A.mmN,A.moj,A.mmM,A.mok,A.mmL,A.mol,A.mmK,A.mqo,A.mpv,A.mqn,A.mpw,A.nyp,A.nyq,A.nxS,A.mMY,A.mMO,A.mGs,A.mGl,A.mGk,A.mNh,A.mHX,A.mHW,A.mMw,A.mFK,A.mFw,A.mFJ,A.mKr,A.mKs,A.mKt,A.mKu,A.mKv,A.mKx,A.mLP,A.mKy,A.kx8,A.jpi,A.jpj,A.jpk,A.n4y,A.n__,A.n_0,A.n_4,A.mX7,A.mWU,A.mVF,A.neT,A.nlh,A.nl_,A.nij,A.nto,A.nt6,A.kEh])
x(B.dZ,[A.jfQ,A.jfR,A.jdK,A.jg5,A.jkz,A.jkB,A.jhM,A.ncJ,A.nd3,A.kFD,A.kEZ,A.kHh,A.kG8,A.kGa,A.kJt,A.mt9,A.msF,A.mwT,A.mvx,A.mjF,A.mjG,A.miS,A.mjH,A.mkC,A.mkj,A.mkD,A.mkE,A.muy,A.mum,A.mtO,A.mud,A.msO,A.mp7,A.mq4,A.mq5,A.nxT,A.mMP,A.mGB,A.mGD,A.mIc,A.mHt,A.mIq,A.mMn,A.mMo,A.mFT,A.mFx,A.mIF,A.mIE,A.mJF,A.mJE,A.kx_,A.joO,A.joN,A.joM,A.n3W,A.n_1,A.n_2,A.mZO,A.mY2,A.mYE,A.n_X,A.n_Y,A.mVG,A.nkL,A.nkM,A.njZ,A.nlY,A.nih,A.nii,A.lUx,A.lUw])
x(B.i,[A.dS1,A.cfh,A.cis,A.cvx,A.brO,A.cqb,A.eLD,A.dJs,A.a_I,A.AV,A.K8,A.bx9])})()
B.cw(b.typeUniverse,JSON.parse('{"cdL":{"k":[],"b":[]},"b6b":{"k":[],"b":[]},"brO":{"i":[],"b":[]},"b4a":{"k":[],"b":[]},"b2A":{"k":[],"b":[]},"cej":{"l":["b2A"]},"bCT":{"l":["cCW"]},"AV":{"i":[],"b":[]},"c3C":{"k":[],"b":[]},"cCW":{"k":[],"b":[]},"ce2":{"l":["cdL"]},"dS1":{"i":[],"b":[]},"cfh":{"i":[],"b":[]},"eKX":{"l":["b6b"]},"cis":{"i":[],"b":[]},"cvx":{"i":[],"b":[]},"cok":{"l":["b4a<1>"]},"cqb":{"i":[],"b":[]},"eLD":{"i":[],"b":[]},"dJs":{"i":[],"b":[]},"a_I":{"i":[],"b":[]},"K8":{"i":[],"b":[]},"bx9":{"i":[],"b":[]},"ezz":{"l":["c3C"]}}'))
var y=(function rtii(){var x=B.M
return{h:x("f2"),k:x("aW"),D:x("e7"),J:x("o<fV>"),L:x("o<dK>"),B:x("o<Js>"),r:x("o<Yf>"),j:x("o<SQ>"),E:x("o<aJg>"),x:x("o<Yh>"),v:x("o<CV<m>>"),M:x("o<CV<e4>>"),Q:x("o<CV<e5>>"),Z:x("o<acQ>"),g:x("o<OU>"),T:x("o<acT>"),q:x("o<wa<ew>>"),F:x("o<wa<eC>>"),V:x("o<acV>"),e:x("o<cB>"),c:x("o<dj>"),C:x("o<eq>"),U:x("o<+(dM<l<k>>,k5)>"),K:x("o<+glyph,label,run(kn,m,~())>"),s:x("o<m>"),Y:x("o<hb>"),p:x("o<b>"),n:x("dK"),d:x("ar<fC>"),z:x("ar<l<k>>"),f:x("ar<cej>"),t:x("ar<bCT>"),a:x("V<m>"),w:x("f1"),W:x("SR<ew>"),o:x("SR<eC>"),m:x("CV<m>"),P:x("CV<e4>"),a3:x("CV<e5>"),b0:x("Ea"),R:x("wa<ew>"),u:x("wa<eC>"),A:x("aJv<m>"),b:x("+(dM<l<k>>,k5)"),_:x("+date,end,id,note,project,start(aW,w,m,+(m,m,m,m),m,w)"),cl:x("ha"),aa:x("el"),I:x("fk<aW>"),N:x("m"),bA:x("qo"),G:x("br"),cL:x("e4"),b3:x("e5"),aF:x("mv<m>"),O:x("ax<m>"),bw:x("aT<m>"),l:x("b"),y:x("z"),i:x("q"),S:x("w"),X:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){var x=a.makeConstList
F.czj=new B.ae(0,0,0,8)
F.cAp=new B.ae(16,18,16,12)
F.aio=new E.kn("M3 6h.5M8 6h13M3 12h.5M8 12h13M3 18h.5M8 18h13",!1)
F.a2v=new E.kn("M3 6a1 1 0 0 1 1-1h5l2 2h9a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1Z",!1)
F.eIA=new E.kn("M3 7h3m5 0h10M3 17h10m5 0h3M11 7a2.5 2.5 0 1 1-5 0 2.5 2.5 0 1 1 5 0M18 17a2.5 2.5 0 1 1-5 0 2.5 2.5 0 1 1 5 0",!1)
F.aQV=x([K.b3G,F.aio,F.a2v,K.PK,F.eIA],B.M("o<kn>"))
F.eFb=new B.n(B3.ok,Az.Ra,null)
F.b3B=new E.kn("M6 3h8l5 5v13H6ZM14 3v5h5M9 13h6M9 17h6",!1)
F.b3C=new E.kn("M4 5h16v14H4ZM4 16l5-5 5 5 2-2 4 4M17 9a1.5 1.5 0 1 1-3 0 1.5 1.5 0 1 1 3 0",!1)
F.eIB=new E.kn("M10 2h4M12 14V9M20 14a8 8 0 1 1-16 0 8 8 0 1 1 16 0",!1)
F.eIE=new E.kn("M3 6h18v14H3ZM9 6V3h6v3M3 11q9 4 18 0M12 12v3",!1)
F.b3H=new E.kn("M10 4H5a1 1 0 0 0-1 1v14a1 1 0 0 0 1 1h5M15 8l4 4-4 4M19 12H9",!0)
F.eIQ=new E.kn("M15 6v12a3 3 0 1 0 3-3H6a3 3 0 1 0 3 3V6a3 3 0 1 0-3 3h12a3 3 0 1 0-3-3",!1)
F.eIR=new E.kn("M3 6h18M9 6V3h6v3M6 6l1 15h10l1-15M10 10v7m4-7v7",!1)
F.eIT=new E.kn("M20 12a8 8 0 1 1-2.34-5.66M20 3v4h-4",!1)
F.eIV=new E.j0(K.b3I,null,null,null,null)
F.eID=new E.kn("M6 3h8l5 5v13H6ZM14 3v5h5",!1)
F.eIX=new E.j0(F.eID,null,null,null,null)
F.eIP=new E.kn("M5 3h11l3 3v14a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1ZM8 3v5h7V3M8 21v-7h8v7",!1)
F.b3O=new E.j0(F.eIP,null,null,null,null)
F.eIz=new E.kn("M7 4v16l13-8Z",!1)
F.eJ_=new E.j0(F.eIz,null,null,null,null)
F.eJ0=new E.j0(K.b3D,null,null,null,null)
F.b3P=new E.j0(K.PK,null,null,null,null)
F.eJ1=new E.j0(K.PL,null,null,null,null)
F.eJ2=new E.j0(F.a2v,null,null,null,null)
F.eIN=new E.kn("M3 5h18M6 12h12m-9 7h6",!1)
F.eJ3=new E.j0(F.eIN,null,null,null,null)
F.eIL=new E.kn("M6 6h12v12H6Z",!1)
F.eJ4=new E.j0(F.eIL,null,null,null,null)
F.b3Q=new E.j0(K.a2u,null,null,null,null)
F.eIC=new E.kn("M4 5h16v11H9l-5 4Z",!1)
F.eJ5=new E.j0(F.eIC,null,null,null,null)
F.b3R=new E.j0(F.aio,null,null,null,null)
F.eJ6=new E.j0(F.b3H,null,null,null,null)
F.eIS=new E.kn("M3 3l18 18M17.5 18H7a4 4 0 0 1-.6-8A6 6 0 0 1 9 6.3M13 6a6 6 0 0 1 4.6 4.4A4 4 0 0 1 20.8 16",!1)
F.eJ7=new E.j0(F.eIS,null,null,null,null)
F.eII=new E.kn("M4 11V9a3 3 0 0 1 3-3h13m-3-3 3 3-3 3M20 13v2a3 3 0 0 1-3 3H4m3-3-3 3 3 3",!1)
F.eJa=new E.j0(F.eII,null,null,null,null)
F.eJt=new E.aJp(null,26,null)
F.eJv=new E.acP(24,null,null)
F.fRd=new A.K8(24,F.b3P,null)
F.fRj=new A.K8(40,F.b3R,AV.pT)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"qZE","pNL",()=>{var w,v=B.a([],B.M("o<ee>"))
for(w=0;w<6;++w)v.push(K.afM[w].gQU())
return v})
x($,"qWi","pMa",()=>{var w,v,u,t,s=B.a([],B.M("o<pv>"))
for(w=$.pNL(),v=w.length,u=0;u<w.length;w.length===v||(0,B.B)(w),++u){t=w[u]
s.push(M.wZ(t.a,C.d.gah(t.c),t.b))}return s})})()};
(a=>{a["qkX6u6k9ZplOiCqnDxmSov+p47U="]=a.current})($__dart_deferred_initializers__);