((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ap,Aq,A2,Ar,As,G,At,Au,S,A3,Av,Aw,A4,Ax,Ay,A5,Y,Az,T,AA,AB,A6,AC,A7,AD,A8,A9,AE,AF,AG,D,O,A={
nOr(d){var x,w,v,u,t=Q.wf(d.a.c).a,s=t[3],r=t[1],q=t[0],p=t[2]
t=d.a.c.b.b
x=new D.e(t).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
t=new D.e(t).aX(s)
w=new D.e(d.a.c.b.b).mF(s)
v=r===0
u=v?null:new D.e(d.a.c.b.b).aX(Math.abs(r))
v=v?null:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche")
w=A.ng1(u,r>0,v,x,t,w)
t=d.a.c.b.b
x=new D.e(t).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
t=new D.e(t).aX(q)
v=new D.e(d.a.c.b.b).mF(q)
return B.a([w,A.ng1(null,!0,new D.e(d.a.c.b.b).pZ(p),x,t,v)],y.d)},
owX(d){var x,w,v,u=d.a.c.glk().length
A:{if(0===u){x=null
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpz(),u)
x=A.ng1(null,!0,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,x,null)
break A}return x},
nNL(d,e,f){var x=null
return E.bfM(B.h(B.a([B.J(x,x,x,new E.Js(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,x),!1,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),f],y.p),C.k,x,C.b,C.j,12,C.c),V.b3)},
nO8(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wd(d.a.c),t=d.a.c,s=t.b.b,r=new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),q=new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v)
s=new D.e(s).glb()
return A.nNL(d,r,E.nJc(u.b,60,0,u.a,q,Q.we(t),s,u.c))},
nNN(d,e){var x,w,v,u,t=null,s="Estimate and actual time",r="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",q="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",p="Gesch\xe4tzte und tats\xe4chliche Zeit",o=d.a.c.b.b,n=new D.e(o).j(s,r,q,p)
o=new D.e(o).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.bz(x)
if(x==null)x=$.by()
w=d.c
w.toString
w=E.bz(w)
if(w==null)w=$.by()
w=B.d(o,t,t,t,t,t,t,t,t,t,x.c.d.u(w.a.x),t,t,t,t,t)
x=d.a.c
o=new D.e(x.b.b).j(s,r,q,p)
x=Q.wb(x)
v=d.a.c
u=new D.e(v.b.b).glb()
v=Q.wc(v)
return A.nNL(d,n,B.h(B.a([w,E.nJj(new D.e(d.a.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.kfH(d),e,o,v,x,u)],y.p),C.k,t,C.b,C.j,12,C.c))},
oyl(d){var x=null
return B_.vH(B.J(x,x,x,B.tT(C.m,x,d.f,C.dZ,B.uL(),new A.l3z(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.l3A(d),y.H)},
oyc(d){return new A.l2C(d)},
nPk(d){var x
d.e.fK(V.ds)
x=d.a.c
new A.l2F().$1(x.c)
x.W()},
oyi(d){var x=null,w=d.a.c.gjo(),v=T.fI(d.a.c.d,y.N),u=d.a.c.c.gne()&&J.hg(d.a.c.z.a[3]),t=d.a.c,s=t.b.b,r=B.d(new D.e(s).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
r=E.d1H(B.a([E.xb(B4.v9,x,t.gdU(),x,x,new D.e(s).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.giC()],y.p),!1,x,r)
return A.d2w(d.lw(new A.l31(d,v,w,u)),x,!1,!0,r)},
oy3(d){var x,w,v,u,t=y.N,s=A.nPj(d,T.fI(d.a.c.d,t)),r=T.fI(d.a.c.d,t).gaf(0)===0
t=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
x=B.a([],y.p)
for(w=0;w<3;++w){v=s[w]
u=r?null:v.b
x.push(new E.B5(v.a,u,v.c,v.e,!1,K.Ob,null))}return E.nJw(x,new A.l1J(d,s,r),t)},
nPj(d,e){var x,w,v,u=null,t=B.aR(e,y.N),s=t.a!==0&&J.n9(d.a.c.z.a[3],new A.l1L(t)).cK(0,new A.l1M()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
r.toString
w=w.b.b
return B.a([new E.Jt(x,new A.l1N(d,t,s),Y.pk,!1),new E.Jt(B.d(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.l1O(d,t,s),A3.Cb,!1),new E.Jt(B.d(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.l1P(d,t,s),AB.TN,!0)],y.A)},
oyf(d,e,f){return E.nfZ(!0,new A.l2K(f),A.nPj(d,e),f)},
bpR(d,e,f,g){var x=0,w=B.ar(y.H),v,u,t,s,r,q,p,o,n,m,l
var $async$bpR=B.as(function(h,i){if(h===1)return B.ao(i,w)
for(;;)switch(x){case 0:m=d.a.c.as
l=e.k(0,m==null?null:m.b.a)
if(l){x=3
break}else i=l
x=4
break
case 3:x=5
return B.ae(d.cG(),$async$bpR)
case 5:i=!i
case 4:if(i){x=1
break}m=d.c
if(m==null){x=1
break}case 6:switch(f.a){case 0:x=8
break
case 2:x=9
break
case 1:x=10
break
default:x=7
break}break
case 8:d.a.c.iP(e,!g)
x=7
break
case 9:u=d.a.c.oH(e)
m=d.gfi()
t=d.c
t.toString
m=$.aE.CW$.x.v(0,m.b)
if(m==null)m=t
t=d.a.c.b.b
E.n4c(m,new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.l2N(d,u))
x=7
break
case 10:t=d.a.c.b.b
s=new D.e(t).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
t=new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen")
r=B.a([],y.a)
for(q=y.a2,p=0;p<3;++p){o=H.bh[p]
r.push(new E.Uh(new B.N(D.aW(o.b,d.a.c.b.b),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),o.a,A3.Cb,q))}x=11
return B.ae(E.o5_(r,t,m,s,y.N),$async$bpR)
case 11:n=i
if(d.c!=null&&n!=null)d.a.c.ow(e,n)
x=7
break
case 7:case 1:return B.ap(v,w)}})
return B.aq($async$bpR,w)},
l1R(d){return A.oy6(d)},
oy6(d){var x=0,w=B.ar(y.H),v,u,t
var $async$l1R=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v={}
u=d.a.c
t=u.c
v.a=t.a
v.b=t.b
v.c=t.d
v.d=t.e
x=2
return B.ae(d.bfY(new A.l2v(v,d),new A.l2w(v,d),new D.e(u.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$l1R)
case 2:return B.ap(null,w)}})
return B.aq($async$l1R,w)},
oy9(d){return new A.l2z(d)},
oGf(d){return new G.a5(new A.m3K(d),null)},
oBP(d){var x,w=null,v=d.a.c,u=new D.e(v.b.b).qg(v.Q)
v=d.a.c
x=new D.e(v.b.b).oZ(v.Q,!0)
v=d.a.c.b.b
return F.C(B.a([A.nJz(A4.G2,new A.lyL(d),48,new D.e(v).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),F.R(B.J(w,w,w,new B.a6(!0,new G.a5(new A.lyM(d,u,x),w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),1),A.nJz(Ax.TM,new A.lyN(d),48,new D.e(v).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,w,C.b,C.j,6,w,w)},
oBO(d){var x=d.a.c,w=x.w
return d.aIr(new D.e(x.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),d.lw(new A.lyK(w,d)))},
oBL(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.Q,j=l.hq(k),i=J.kz(7,y.k)
for(x=0;x<7;++x)i[x]=B.U(B.an(k),B.aw(k),B.aG(k)+x,0,0,0,0)
w=d.a.c.jc(k)
l=d.a.c
v=l.b.e
u=B0.vd(l)
l=d.c
l.toString
l=B.S(l,C.z)
l=l==null?m:l.gS()
t=(l==null?C.w:l).Z(1)
l=d.c
l.toString
l=E.bz(l)
s=(l==null?$.by():l).a
l=d.c
l.toString
l=E.bz(l)
r=(l==null?$.by():l).c
l=d.a.c.b.b
q=new D.e(l).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
p=new D.e(l).gn4()
o=E.nJb(m,q,m,u.b,m,new D.e(l).ps(w,v),160*C.i.G(t,1,1.6),u.a,p)
p=r.x
l=s.x
q=y.p
n=B.h(B.a([B.d(new D.e(d.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),m,m,m,m,m,m,m,m,m,p.u(l),m,m,m,m,m),B.d(new D.e(d.a.c.b.b).aX(v),m,m,m,m,m,m,m,m,m,r.c.u(s.w),m,m,m,m,m),B.d(new D.e(d.a.c.b.b).oV(w,v),m,m,m,m,m,m,m,m,m,p.u(l),m,m,m,m,m)],q),C.v,m,C.b,C.j,4,C.c)
l=B.a([],q)
if(t>1.4)C.d.D(l,B.a([B.Q(o,m,m),n],q))
else l.push(F.C(B.a([o,F.R(n,1)],q),C.h,m,C.b,C.j,18,m,m))
l.push(new G.a5(new A.lyn(d,i,j),m))
l.push(E.U9(B.d(new D.e(d.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),!1,A7.el,m,A.nQJ(d)))
return B.h(l,C.k,m,C.b,C.j,10,C.c)},
oBK(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1=a4.a.c,a2=a1.Q,a3=a1.ml(a2)
a1=a4.c
a1.toString
a1=B.S(a1,C.z)
a1=a1==null?a0:a1.gS()
x=(a1==null?C.w:a1).Z(1)>=1.6
if(a3.length===0)return E.bT4(a0,A2.rc,a0,a0,B.d(new D.e(a4.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0))
a1=a4.a.c.pt(a2,a5)
w=y.p
v=B.a([],w)
for(u=a4.a.c.nj(a2),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a4.a.c.b.b).ni(r)
p=a4.a.c
o=p.b.b
n=o===H.ao?"\u060c ":" \xb7 "
p=new D.e(o).aX(p.hq(a2)[B.b5(r)-1])
o=B.a([],w)
for(m=C.d.gaN(a3),l=new B.mc(m,new A.lyl(r));l.B();){k=m.gF()
j=a4.a.c.b.b
i=k.a
h=D.aW(i[3],j)
j=new D.e(j).fO(i[5])
g=new D.e(a4.a.c.b.b).fO(i[1])
f=a4.a.c
e=f.b.b===H.ao?"\u060c ":" \xb7 "
f=f.c4(i[4])
d=x?"\n"+new D.e(a4.a.c.b.b).aX(i[1]-i[5]):""
i=x?a0:new B.N(new D.e(a4.a.c.b.b).aX(i[1]-i[5]),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
o.push(new E.M2(new B.N(h,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),new B.N(j+"\u2013"+g+e+f+d,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),a0,i,a0,!1,!1,a0,a0,!1,a0,K.a1P,a0))}v.push(new E.a7K(r,new B.N(q+n+p,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),B.h(o,C.k,a0,C.b,C.j,0,C.c),!1,a0,a0))}return E.nJ_(v,a1,B9.dF,!0,new A.lym(a4,a2),y.k)},
lyo(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lyo=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=new B.al(null,y.cd)
x=2
return B.ae(d.bfY(new A.lyq(d,v),new A.lyr(d,v),new D.e(d.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lyo)
case 2:u=f
t=d.c
if(t!=null&&u===!0)E.n4c(t,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)
return B.ap(null,w)}})
return B.aq($async$lyo,w)},
nQJ(d){return new A.lys(d)},
oBM(d){return new A.lyt(d)},
lyE(d){var x=0,w=B.ar(y.H),v,u
var $async$lyE=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=d.c
u.toString
x=2
return B.ae(E.csn(new A.lyH(d),u,!0,y.y),$async$lyE)
case 2:v=f
if(d.c!=null&&v===!0){u=d.a.c
u.f=!1
u.fe(H.bj)}return B.ap(null,w)}})
return B.aq($async$lyE,w)},
oBN(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="System",f="Standard",e="Fieldwork Studio",d="Weekly target",a0="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a1="Wochenziel",a2=a5.a.c.b,a3=a2.b,a4=new D.e(a3).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a3=new D.e(a3).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a2.a
w=B.a([],y.J)
for(v=y.D,u=0;u<3;++u){t=L.ix[u]
s=new D.e(a5.a.c.b.b)
w.push(new E.pS(t,[s.j(g,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",g),s.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),s.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][t.a],v))}a3=E.aMP(w,a3,new A.lyy(a2),x,y.h)
x=a5.a.c.b.b
w=new D.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
v=a2.d
if(v==null)v=0
s=y.db
x=B.a([new E.pS(0,new D.e(x).j(g,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",g),s)],y.Y)
for(r=[1,1.5,2],u=0;u<3;++u){q=r[u]
p=new D.e(a5.a.c.b.b)
o=p.dI(C.i.a1(q*100))
n=o+"%"
x.push(new E.pS(q,p.j(n,o+"\u066a",n,o+"\xa0%"),s))}x=E.aMP(x,w,new A.lyz(a2),v,y.i)
w=new D.e(a5.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
v=a2.b
s=B.a([],y.V)
for(r=y.K,u=0;u<4;++u){m=H.i9[u]
s.push(new E.pS(m,m.c,r))}w=E.aMP(s,w,new A.lyA(a2),v,y.X)
v=new D.e(a5.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte")
s=a5.c
s.toString
s=E.bz(s)
if(s==null)s=$.by()
r=a5.a.c.b.b
p=y.Z
n=y.p
l=B.h(B.a([new A.a0y(a4,h),a3,x,w,E.aMP(B.a([new E.pS(X.xD,new D.e(r).j(f,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",f),p),new E.pS(A0.o8,new D.e(r).j("Comfortable","\u0645\u0631\u064a\u062d\u0629","\u3086\u3063\u305f\u308a","Komfortabel"),p),new E.pS(X.i_,new D.e(r).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),p)],y.Q),v,a5.a.d,s.e,y.by)],n),C.k,h,C.b,C.j,12,C.c)
s=a5.a.c
v=new D.e(s.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
s=B.d(s.cX("maya"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
p=a5.a.c
r=B.d(new D.e(p.b.b).j(e,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",e),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
s=E.DL(!1,h,E.nJ1(h,p.cX("maya"),36),h,h,h,h,r,s,h)
r=B.d(new D.e(a5.a.c.b.b).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
r=B.a([s,E.DL(!0,h,B1.G6,A.oBM(a5),h,!1,h,h,r,h)],n)
s=a5.a.c.b.b
p=new D.e(s).j(d,a0,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a1)
w=new D.e(s).j(d,a0,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a1)
x=a2.e
w=E.nJd(55,new A.lyB(a2),new A.lyC(a5),w,(x/60-5)/55)
x=E.hvc(new D.e(s).aX(x),0)
s=new D.e(a5.a.c.b.b).aX(300)
a3=new D.e(a5.a.c.b.b).aX(3600)
a4=a5.c
a4.toString
a4=E.bz(a4)
if(a4==null)a4=$.by()
k=a5.c
k.toString
k=E.bz(k)
if(k==null)k=$.by()
j=B.h(B.a([new A.a0y(p,h),E.bfM(F.C(B.a([w,F.R(new B.a6(!0,B.h(B.a([x,B.d(s+" \u2013 "+a3,h,h,h,h,h,h,h,h,h,a4.c.x.u(k.a.x),h,h,h,h,h)],n),C.v,h,C.b,C.j,6,C.c),h),1)],n),C.h,h,C.b,C.j,20,h,h),V.b3)],n),C.k,h,C.b,C.j,0,C.c)
k=a5.a.c.b.b
a4=new D.e(k).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
k=new D.e(k).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio.")
a3=a5.c
a3.toString
a3=E.bz(a3)
if(a3==null)a3=$.by()
x=a5.c
x.toString
x=E.bz(x)
if(x==null)x=$.by()
i=B.h(B.a([new A.a0y(a4,h),E.Jr(B.d(k,h,h,h,h,h,h,h,h,h,a3.c.d.u(x.a.at),h,h,h,h,h),h,h,!1)],n),C.k,h,C.b,C.j,0,C.c)
return a5.aIr(new D.e(a5.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),new G.a5(new A.lyD(l,new A.JI(v,r,16,h),j,i),h))},
nRe(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
oE4(d){return d.aIs(new D.e(d.a.c.b.b).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),d.lw(new A.lNB(d)),B.a([E.xb(Ak.C9,null,d.giq(),null,null,new D.e(d.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new G.cp(d.giC(),d.z)],y.p))},
oCQ(d,e,f,g){var x=null,w=new A.lEX(d),v=new A.lEY()
return B.h(B.a([v.$2(new A.a0y(e.c,x),new A.a0y(f.c,x)),v.$3$level(B.iy(new G.cp(w.$1(e),d.x),x,x,x),w.$1(f),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oDe(d,e){var x,w,v=null,u=d.c
u.toString
x=E.bz(u)
if(x==null)x=$.by()
u=d.c
u.toString
w=B.aB(u,!0)
if(E.bz(u)==null)$.by()
u=d.c
u.toString
if(E.bz(u)==null)$.by()
return w.dK(M.tW(v,v,x.a.gr5(),v,v,new A.lFS(x,e),v,v,!0,v,1,!1,new M.ch(1,650),v,v,v,1400,y.N))},
oDI(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj7()
v=B.aN(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lJm(j),v),v.l("b7.E"))
w=d.c
w.toString
w=E.bz(w)
t=(w==null?$.by():w).a
w=d.c
w.toString
w=E.bz(w)
s=(w==null?$.by():w).c
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gS()
q=(w==null?C.w:w).Z(1)
w=new A.lJl(d,j,s,x,t)
v=C.i.G(q,1,1.5)
p=d.a
p=B.d(x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
if(x)o=t.ch.cN()>0.4?t.ja(K.ez):t.j9(K.ev)
else o=t.at
n=y.p
o=F.C(B.a([new E.u3(x,l,8*v,AQ.nz),new F.au(1,C.R,new E.Js(p,o,1,AR.m8),l)],n),C.h,l,C.b,C.j,8,l,l)
v=d.a
if(k)k=w.$1(v.c.a.e.$0())
else{k=v.c.jw(C.eJ)
k=O.lm(new A.lJn(w),d.a.c.a.e.$0(),k,y.k)}w=i==null?l:i.a
v=t.gyX()
if(x)p=t.ch.cN()>0.4?t.ja(K.ez):t.j9(K.ev)
else p=t.at
m=d.c
m.toString
m=M.bS(m)!==N.ab?C.ac:C.fS
p=B.a([M.fn(new A.lJo(x,d,i,s),l,C.dt,m,new G.ax(w,y.cb),l,new B.k2(v,p),y.d1)],n)
if(x)p.push(B.d(d.a.c.c4(i.d)+A.nRe(d)+new D.e(d.a.c.b.b).oo(j.a),l,l,l,l,l,l,l,l,l,s.f.u(t.gyX()),l,l,l,l,l))
else{if(r!=null){w=r.a
w=w[1]===H.ld&&w[3]==="maya"}else w=!1
if(w){w=d.a.c
p.push(B.d(new D.e(w.b.b).l5(r,w.cX(r.a[3])),l,l,l,l,l,l,l,l,l,s.f.u(t.ax),l,l,l,l,l))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.f.u(t.gyX()),l,l,l,l,l))}return new G.cp(E.bfM(new G.a5(new A.lJp(x,d,q,u,new A.lJq(x,d,q,u),E.Jr(B.h(B.a([o,k,B.h(p,C.k,l,C.b,C.j,2,C.c)],n),C.k,l,C.cU,C.j,8,C.c),AP.lc,AD.So,x)),l),Z.aX),L.iN)},
oCI(d){var x,w,v,u=d.c
u.toString
u=E.bz(u)
if(u==null)u=$.by()
x=d.c
x.toString
x=E.bz(x)
if(x==null)x=$.by()
w=$.dn()
v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0)
return E.bfM(new G.a5(new A.lEV(d,d.a.c.jc(v),d.a.c.hq(v),new A.lEW(x.c,u.a,d)),null),Z.aX)},
oCV(d,e){var x,w,v,u,t=null,s=d.c
s.toString
s=E.bz(s)
if(s==null)s=$.by()
x=d.a.c
w=x.z.a[4]
w=w==null?t:w.b
v=e.a
u=w===v
x=B.a([D.aW(e.b,x.b.b),x.c4(e.d)],y.s)
if(u)x.push(new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"))
return M.bB(t,!1,new A.lFd(e,s.a,d,u),e.y,t,!0,t,!0,t,t,!1,new G.ax("plan-"+v,y.O),!0,C.r,!1,t,t,t,new A.lFe(d,e),t,N.em,!1,t,C.d.aC(x,", "),t,t,t,t)},
nR2(d,e,f,g,h,i,j){var x,w,v,u,t,s=null,r=d.c
r.toString
r=E.bz(r)
x=(r==null?$.by():r).a
r=d.c
r.toString
r=E.bz(r)
w=(r==null?$.by():r).c
r=e?20:0
v=f?s:0
if(f)u=e?0:20
else u=s
t=y.p
return B.J(s,s,s,new B.ac(C.N,s,C.a0,C.m,B.a([new B.dm(23,r,s,v,2,u,new B.aA(x.ay,!0,s,s),s),new B.n(Aq.ni,F.C(B.a([new B.u(24,20,B.Q(new E.u3(!1,s,9,new G.ax(g,y.O)),s,s),s),F.R(B.h(B.a([B.d(i,s,s,s,s,s,s,s,s,s,w.x.d5(As.a5),s,s,s,s,s),B.d(j,s,s,s,s,s,s,s,s,s,w.e.u(x.at),s,s,s,s,s),B.d(h,s,s,s,s,s,s,s,s,s,w.f,s,s,s,s,s)],t),C.k,s,C.b,C.j,2,C.c),1)],t),C.v,s,C.b,C.j,12,s,s),s)],t),s),!0,s,s,s,s,s,!0,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,i+", "+j+", "+h,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)},
mZe(d){var x=0,w=B.ar(y.l),v
var $async$mZe=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae($.obd(),$async$mZe)
case 3:v=new A.bRI(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mZe,w)},
nks(d){return AF.zH(new A.mcv(d),C.ac,null,C.ac,y.H)},
cjj:function cjj(d,e,f){this.c=d
this.d=e
this.a=f},
cjo:function cjo(){var _=this
_.e=_.d=$
_.c=_.a=null},
l3F:function l3F(d){this.a=d},
l3G:function l3G(d){this.a=d},
l3L:function l3L(d){this.a=d},
l3M:function l3M(d){this.a=d},
l4v:function l4v(d,e){this.a=d
this.b=e},
l4s:function l4s(d,e,f){this.a=d
this.b=e
this.c=f},
l3U:function l3U(d){this.a=d},
l3R:function l3R(d){this.a=d},
l3S:function l3S(d,e){this.a=d
this.b=e},
l3T:function l3T(d,e){this.a=d
this.b=e},
l43:function l43(d,e){this.a=d
this.b=e},
l4e:function l4e(d,e){this.a=d
this.b=e},
l4m:function l4m(d,e){this.a=d
this.b=e},
l4n:function l4n(d,e){this.a=d
this.b=e},
l4o:function l4o(d,e){this.a=d
this.b=e},
l4p:function l4p(d,e){this.a=d
this.b=e},
l4q:function l4q(d,e){this.a=d
this.b=e},
l4r:function l4r(d){this.a=d},
bYl:function bYl(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
iiG:function iiG(d,e){this.a=d
this.b=e},
iiF:function iiF(d,e){this.a=d
this.b=e},
iiE:function iiE(d,e,f){this.a=d
this.b=e
this.c=f},
iiB:function iiB(d,e){this.a=d
this.b=e},
iiA:function iiA(d,e){this.a=d
this.b=e},
iiC:function iiC(d){this.a=d},
iiD:function iiD(d,e){this.a=d
this.b=e},
dSg:function dSg(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
kfH:function kfH(d){this.a=d},
cjf:function cjf(d,e){this.a=d
this.b=e},
l3A:function l3A(d){this.a=d},
l3z:function l3z(d){this.a=d},
l3w:function l3w(d){this.a=d},
l3t:function l3t(d){this.a=d},
l3q:function l3q(d){this.a=d},
l3j:function l3j(d){this.a=d},
l3i:function l3i(d,e){this.a=d
this.b=e},
l3c:function l3c(){},
l3b:function l3b(d,e){this.a=d
this.b=e},
l38:function l38(d,e){this.a=d
this.b=e},
l3d:function l3d(d){this.a=d},
l2C:function l2C(d){this.a=d},
l2F:function l2F(){},
l31:function l31(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
l2T:function l2T(d){this.a=d},
l2P:function l2P(d){this.a=d},
l2U:function l2U(d){this.a=d},
l2V:function l2V(d,e){this.a=d
this.b=e},
l2O:function l2O(d,e){this.a=d
this.b=e},
l1J:function l1J(d,e,f){this.a=d
this.b=e
this.c=f},
l1I:function l1I(d,e){this.a=d
this.b=e},
l1L:function l1L(d){this.a=d},
l1M:function l1M(){},
l1N:function l1N(d,e,f){this.a=d
this.b=e
this.c=f},
l1O:function l1O(d,e,f){this.a=d
this.b=e
this.c=f},
l1P:function l1P(d,e,f){this.a=d
this.b=e
this.c=f},
l2K:function l2K(d){this.a=d},
l2N:function l2N(d,e){this.a=d
this.b=e},
l2z:function l2z(d){this.a=d},
l2w:function l2w(d,e){this.a=d
this.b=e},
l2q:function l2q(d,e){this.a=d
this.b=e},
l2f:function l2f(d,e){this.a=d
this.b=e},
l27:function l27(d,e){this.a=d
this.b=e},
l2g:function l2g(d,e){this.a=d
this.b=e},
l23:function l23(d,e){this.a=d
this.b=e},
l2h:function l2h(d,e){this.a=d
this.b=e},
l22:function l22(d,e){this.a=d
this.b=e},
l2i:function l2i(d,e){this.a=d
this.b=e},
l21:function l21(d,e){this.a=d
this.b=e},
l2v:function l2v(d,e){this.a=d
this.b=e},
l2r:function l2r(d,e){this.a=d
this.b=e},
l2s:function l2s(d,e,f){this.a=d
this.b=e
this.c=f},
l2j:function l2j(d){this.a=d},
c50:function c50(d,e,f){this.c=d
this.d=e
this.a=f},
jhc:function jhc(d){this.a=d},
jhb:function jhb(d,e,f){this.a=d
this.b=e
this.c=f},
m3K:function m3K(d){this.a=d},
lyL:function lyL(d){this.a=d},
lyM:function lyM(d,e,f){this.a=d
this.b=e
this.c=f},
lyN:function lyN(d){this.a=d},
lyK:function lyK(d,e){this.a=d
this.b=e},
lyJ:function lyJ(d,e){this.a=d
this.b=e},
lyI:function lyI(d){this.a=d},
lyn:function lyn(d,e,f){this.a=d
this.b=e
this.c=f},
lym:function lym(d,e){this.a=d
this.b=e},
lyl:function lyl(d){this.a=d},
lys:function lys(d){this.a=d},
lyr:function lyr(d,e){this.a=d
this.b=e},
lyq:function lyq(d,e){this.a=d
this.b=e},
lyp:function lyp(d,e){this.a=d
this.b=e},
lyt:function lyt(d){this.a=d},
lyH:function lyH(d){this.a=d},
lyF:function lyF(d){this.a=d},
lyG:function lyG(d){this.a=d},
lyy:function lyy(d){this.a=d},
lyx:function lyx(d,e){this.a=d
this.b=e},
lyz:function lyz(d){this.a=d},
lyw:function lyw(d,e){this.a=d
this.b=e},
lyA:function lyA(d){this.a=d},
lyv:function lyv(d,e){this.a=d
this.b=e},
lyC:function lyC(d){this.a=d},
lyB:function lyB(d){this.a=d},
lyu:function lyu(d,e){this.a=d
this.b=e},
lyD:function lyD(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aWJ:function aWJ(d,e){this.c=d
this.a=e},
ck9:function ck9(){this.d=$
this.c=this.a=null},
lzl:function lzl(d){this.a=d},
lza:function lza(d){this.a=d},
lz3:function lz3(d,e){this.a=d
this.b=e},
lzb:function lzb(d){this.a=d},
lz2:function lz2(d,e){this.a=d
this.b=e},
lzc:function lzc(d){this.a=d},
lz1:function lz1(d,e){this.a=d
this.b=e},
dqR:function dqR(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
ivz:function ivz(){},
ivA:function ivA(){},
ivy:function ivy(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
ivv:function ivv(d,e){this.a=d
this.b=e},
ivw:function ivw(d,e){this.a=d
this.b=e},
ivx:function ivx(d,e){this.a=d
this.b=e},
lNB:function lNB(d){this.a=d},
lMO:function lMO(d){this.a=d},
lLd:function lLd(){},
lLe:function lLe(d){this.a=d},
lLf:function lLf(d){this.a=d},
lLq:function lLq(d,e){this.a=d
this.b=e},
lLB:function lLB(d,e){this.a=d
this.b=e},
lNe:function lNe(){},
lEX:function lEX(d){this.a=d},
lEY:function lEY(){},
lFS:function lFS(d,e){this.a=d
this.b=e},
lJm:function lJm(d){this.a=d},
lJq:function lJq(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lJx:function lJx(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJr:function lJr(d){this.a=d},
lJw:function lJw(d){this.a=d},
lJt:function lJt(d){this.a=d},
lJs:function lJs(d){this.a=d},
lJu:function lJu(d){this.a=d},
lJv:function lJv(){},
lJl:function lJl(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJn:function lJn(d){this.a=d},
lJo:function lJo(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lJp:function lJp(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lEW:function lEW(d,e,f){this.a=d
this.b=e
this.c=f},
lEV:function lEV(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lFe:function lFe(d,e){this.a=d
this.b=e},
lFd:function lFd(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
ep0:function ep0(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lV4:function lV4(){},
brp:function brp(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m_J:function m_J(){},
lZv:function lZv(d,e,f){this.a=d
this.b=e
this.c=f},
lZu:function lZu(d,e){this.a=d
this.b=e},
lZw:function lZw(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lZs:function lZs(d,e){this.a=d
this.b=e},
lZt:function lZt(d){this.a=d},
m_o:function m_o(d){this.a=d},
lZx:function lZx(d){this.a=d},
lZy:function lZy(d){this.a=d},
lZz:function lZz(d){this.a=d},
m0l:function m0l(d){this.a=d},
m00:function m00(d,e){this.a=d
this.b=e},
m01:function m01(d){this.a=d},
lZ_:function lZ_(d){this.a=d},
lXQ:function lXQ(d){this.a=d},
lY2:function lY2(d){this.a=d},
lXR:function lXR(d){this.a=d},
lXS:function lXS(d){this.a=d},
lYd:function lYd(d){this.a=d},
a0y:function a0y(d,e){this.c=d
this.a=e},
ipG:function ipG(d){this.a=d},
JI:function JI(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
bRI:function bRI(d,e){this.c=d
this.a=e},
eeb:function eeb(d){var _=this
_.d=$
_.e=!1
_.f=d
_.c=_.a=null},
kPi:function kPi(d){this.a=d},
kPj:function kPj(d,e){this.a=d
this.b=e},
kPh:function kPh(d,e){this.a=d
this.b=e},
kPg:function kPg(d,e,f){this.a=d
this.b=e
this.c=f},
kPk:function kPk(d,e){this.a=d
this.b=e},
kPe:function kPe(d){this.a=d},
kPf:function kPf(d){this.a=d},
kPd:function kPd(d,e){this.a=d
this.b=e},
kPc:function kPc(d){this.a=d},
kPb:function kPb(d){this.a=d},
mcv:function mcv(d){this.a=d},
cmn:function cmn(d,e,f){this.c=d
this.d=e
this.a=f},
ef3:function ef3(){},
kS3:function kS3(d){this.a=d},
eec:function eec(d){this.a=d},
d2w(d,e,f,g,h){return new E.Uf(d,h,e,g,f,null)},
d1Y:function d1Y(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h},
nJz(d,e,f,g){return new A.d2O(d,g,e,f,null)},
d2O:function d2O(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.f=f
_.x=g
_.a=h},
hwj:function hwj(d,e,f){this.a=d
this.b=e
this.c=f},
ng1(d,e,f,g,h,i){return new E.a02(g,h,i,d,e,null,f,null)}},I,E,K,AH,AI,L,AJ,AK,AL,Aa,AM,Ab,H,Z,AN,Ac,Q,Ad,AO,U,AP,AQ,AR,Ae,Af,M,AS,R,P,A_,AT,Ag,AU,Ah,AV,Ai,AW,AX,N,F,AY,V,AZ,B_,B0,B1,W,B2,B3,Aj,B4,Ak,Al,Am,B5,B6,B7,A0,B8,B9,A1,Ba,Bb,Bc,X,An,Ao
J=c[1]
B=c[0]
C=c[2]
Ap=c[1050]
Aq=c[789]
A2=c[1053]
Ar=c[136]
As=c[371]
G=c[361]
At=c[974]
Au=c[614]
S=c[821]
A3=c[946]
Av=c[1069]
Aw=c[1060]
A4=c[1075]
Ax=c[1076]
Ay=c[408]
A5=c[792]
Y=c[1066]
Az=c[181]
T=c[360]
AA=c[1083]
AB=c[1085]
A6=c[456]
AC=c[1025]
A7=c[419]
AD=c[1105]
A8=c[1095]
A9=c[1113]
AE=c[1097]
AF=c[354]
AG=c[1153]
D=c[245]
O=c[240]
A=a.updateHolder(c[55],A)
I=c[1154]
E=c[86]
K=c[973]
AH=c[434]
AI=c[185]
L=c[989]
AJ=c[306]
AK=c[279]
AL=c[257]
Aa=c[390]
AM=c[221]
Ab=c[330]
H=c[986]
Z=c[517]
AN=c[314]
Ac=c[352]
Q=c[220]
Ad=c[992]
AO=c[355]
U=c[210]
AP=c[1021]
AQ=c[1018]
AR=c[1019]
Ae=c[1020]
Af=c[1003]
M=c[347]
AS=c[749]
R=c[329]
P=c[372]
A_=c[384]
AT=c[995]
Ag=c[1048]
AU=c[1042]
Ah=c[254]
AV=c[441]
Ai=c[563]
AW=c[308]
AX=c[1002]
N=c[364]
F=c[359]
AY=c[209]
V=c[381]
AZ=c[275]
B_=c[236]
B0=c[228]
B1=c[1016]
W=c[201]
B2=c[335]
B3=c[1004]
Aj=c[1030]
B4=c[1022]
Ak=c[1023]
Al=c[499]
Am=c[626]
B5=c[339]
B6=c[471]
B7=c[1028]
A0=c[1034]
B8=c[115]
B9=c[637]
A1=c[1039]
Ba=c[1040]
Bb=c[1057]
Bc=c[173]
X=c[1000]
An=c[311]
Ao=c[383]
A.cjj.prototype={
p(){return new A.cjo()}}
A.cjo.prototype={
ged(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cD(new B.dE(w,C.cK,C.bF),$.a4())}return v},
giQ(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cD(new B.dE(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.ged(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giQ()
x.k1$=w
x.id$=0
this.R()},
cj2(){var x=this,w=null,v=x.a
if(v.c.a.c.jG(v.d).length===0)return E.bT4(w,Aw.xd,w,w,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.qK(v.c.a.c,v.d,new A.l3F(x),new A.l3G(x),L.lu,w)},
b6c(){return new AY.t8(new A.l3L(this),new A.l3M(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cG(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bw(new A.l4v(this,d),null,this.a.c.a.c,null)}}
A.bYl.prototype={
h(d){var x=this,w=null,v=x.d,u=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),t=x.c,s=x.e,r=B.d(t.fO(s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return E.DL(!1,w,A2.rc,new A.iiG(x,d),v+", "+t.fO(s),w,w,r,u,w)}}
A.dSg.prototype={
h(d){var x,w,v,u=null,t=this.c,s=t.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),r=B.a([],y._)
for(x=y.cy,w=0;w<3;++w){v=L.j5[w]
r.push(new E.Ug(v,new B.N([t.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),t.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),t.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][v.a],u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x))}return E.nJl(!0,this.e,r,s,this.d,y.W)}}
A.cjf.prototype={
aa(){return"_TaskAction."+this.b}}
A.c50.prototype={
h(d){return new G.a5(new A.jhc(this),null)}}
A.aWJ.prototype={
p(){return new A.ck9()}}
A.ck9.prototype={
gc0(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dn()
v=O.uj(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc0()
x.k1$=$.a4()
x.id$=0
this.R()},
h(d){return new B.bw(new A.lzl(this),null,this.gc0(),null)}}
A.dqR.prototype={
h(d){var x,w=E.bz(d)
if(w==null)w=$.by()
x=w.a
x=x.ch.cN()>0.4?x.ja(K.ez):x.j9(K.ev)
return AN.i8(E.Jr(new G.a5(new A.ivy(this,w.c.x.u(x),C.q.cs(C.d.aM(this.e,480,new A.ivz())+479,480)*480,new A.ivA()),null),null,Am.z2,!0),1.3,0)}}
A.ep0.prototype={
h(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=E.bz(a5)
if(a4==null)a4=$.by()
x=$.dn()
w=B.U(B.an(x),B.aw(x),B.aG(x)+(1-B.b5(x)),0,0,0,0)
x=this.d
v=C.q.cs(C.d.aM(x,480,new A.lV4())+479,480)*480
u=this.c
t=u.aX(v)
s=a4.c.x
r=a4.a
q=r.ch
p=y.p
t=F.C(B.a([B.d(t,a3,a3,a3,a3,a3,a3,a3,a3,a3,s.u(q.cN()>0.4?r.ja(K.ez):r.j9(K.ev)),a3,a3,a3,a3,a3),F.R(new B.aA(r.gyX().C(0.3),!0,Ai.m4,a3),1)],p),C.cl,a3,C.b,C.j,6,a3,a3)
o=B.a([],p)
for(x=G.a_(x,0,y.q),n=J.P(x.a),x=x.b,m=new G.a0(n,x),l=y.O,k=this.e,j=r.p4,i=u.a===H.ao,h=j==null;m.B();){g=m.c
g=g>=0?new B.v(x+g,n.gF()):B.M(B.Z())
f=g.a
e=g.b
g=B.U(B.an(w),B.aw(w),B.aG(w)+f,0,0,0,0)
g=u.gcr()[B.b5(g)-1]
d=u.aX(e)
a0=""+f
a1="today-day-slot-"+a0
if(e===0){if(h)a2=q.cN()>0.4?r.ja(K.oq):r.j9(At.nH)
else a2=j
a1=new B.u(16,2,new B.aA(a2.C(0.7),!0,a3,a3),new G.ax(a1,l))}else a1=new E.bST(e/v,12,1,C.x,16,a3,new G.ax(a1,l))
if(k){a2=B.U(B.an(w),B.aw(w),B.aG(w)+f,0,0,0,0)
a2=(i?H.cd[B.b5(a2)-1]:u.gcr()[B.b5(a2)-1])[0]}else{a2=B.U(B.an(w),B.aw(w),B.aG(w)+f,0,0,0,0)
a2=i?H.cd[B.b5(a2)-1]:u.gcr()[B.b5(a2)-1]}a0=B.h(B.a([new F.bn(1,C.a8,new B.a7(Ay.be,a3,a3,a1,a3),a3),new B.N(a2,a3,s.u(q.cN()>0.4?r.ja(K.ez):r.j9(K.ev)),a3,a3,a3,a3,a3,a3,a3,1,a3,a3,a3,a3,a3,new G.ax("today-day-label-"+a0,l))],p),C.h,a3,C.b,C.j,4,C.c)
o.push(new F.bn(1,C.a8,new B.di(new B.fZ(a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,g+", "+d,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.o,a3,a3,a3,a3),!1,!1,a3,!0,!1,a0,a3),a3))}return E.Jr(B.h(B.a([t,F.R(F.C(o,C.k,a3,C.b,C.j,0,a3,a3),1)],p),C.k,a3,C.b,C.j,0,C.c),L.iO,AG.axy,!0)}}
A.brp.prototype={
gfi(){var x=this.d
return x===$?this.d=AI.zK(new A.m_J()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.R()},
bfY(d,e,f,g){var x,w=this.c
w.toString
w=B.a2(w,C.aa,y.w).w
x=this.c
if(w.a.a<600){x.toString
w=E.nnN(new A.lZv(e,d,g),x,f,g)}else{x.toString
w=E.csn(new A.lZw(this,d,f,e,g),x,!1,g)}return w},
OS(d){var x=B.aZ()===C.bW||B.aZ()===C.b2,w=this.c
w.toString
return AK.ie(w,new B.cH(d,!x,!1,!1,x,C.aO),!1)},
cG(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cG=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghU())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.csn(new A.m_o(r),p,!0,y.y),$async$cG)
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
return B.aq($async$cG,w)},
bv(d){return this.bmn(d)},
bmn(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bv=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cG(),$async$bv)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fh(null)
x=6
return B.ae($.aE.gpl(),$async$bv)
case 6:case 5:if(u.c!=null)u.a.c.fe(d)
case 1:return B.ap(v,w)}})
return B.aq($async$bv,w)},
dt(d){return this.cH_(d)},
cH_(d){var x=0,w=B.ar(y.H),v=this,u,t
var $async$dt=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cG(),$async$dt)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fh(d)
return B.ap(null,w)}})
return B.aq($async$dt,w)},
hl(){var x,w=this,v=w.a.c
if(v.f){v=v.as
v=(v==null?null:v.ghU())===!0&&w.a.c.jz()}else v=!1
if(v){AM.wr()
v=w.gfi()
x=w.c
x.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=x
E.n4c(v,new D.e(w.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
ec(){var x=0,w=B.ar(y.H),v=this,u
var $async$ec=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(H.bj),$async$ec)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fe(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ec,w)},
i6(){var x=0,w=B.ar(y.H),v,u=this,t,s
var $async$i6=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:s=u.a.c
if(!s.f||u.r||s.CW!=null){x=1
break}s=u.c
s.toString
x=3
return B.ae(E.csn(new A.m0l(u),s,!1,y.ch),$async$i6)
case 3:t=e
if(u.c!=null)if(t!=null)t.b.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$i6,w)},
giC(){var x=this.a.c.b.b,w=new D.e(x).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
x=x===H.ao?"\u060c ":" \xb7 "
return E.xb(Al.k4,null,this.gkT(),null,null,w+x+this.OS(C.f9))},
lw(d){var x,w,v=null,u=this.a.c
switch(u.y.a){case 1:u=d.$0()
break
case 2:u=u.b.b
x=B.d(new D.e(u).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=B.d(new D.e(u).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=this.c
w.toString
w=B.d(M.T(w).ghR(),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=new A.d1Y(x,u,this.a.c.gdU(),w,v)
u=w
break
case 0:u=B.J(v,v,v,I.f0v,!0,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,new D.e(u.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen"),v,v,!0,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)
break
default:u=v}return u},
h(d){return new B.bw(new A.lZ_(this),null,this.a.c,null)},
aIs(d,e,f){var x,w=null,v=B.d(d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
v=E.d1H(f==null?B.a([this.giC()],y.p):f,!1,w,v)
x=this.c
x.toString
x=B.a2(x,C.aa,y.w).w.a.a
if(x>=1024)x=32
else x=x>=600?24:12
return A.d2w(new B.a7(C.N,w,1,new B.t(new B.D(0,1200,0,1/0),new B.n(new B.K(x,24,x,24),e,w),w),w),w,!0,!0,v)},
aIr(d,e){return this.aIs(d,e,null)}}
A.a0y.prototype={
h(d){return new G.a5(new A.ipG(this),null)}}
A.JI.prototype={
h(d){return B.h(B.a([new A.a0y(this.c,null),E.nJe(this.d,this.e,null)],y.p),C.k,null,C.b,C.j,0,C.c)}}
A.bRI.prototype={
p(){return new A.eeb(new B.al(null,y.t))}}
A.eeb.prototype={
gfz(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oG()
w=O.uz(x,v.a.c,$.oaq())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfz().m()
this.R()},
h(d){return new B.bw(new A.kPi(this),null,this.gfz().b,null)}}
A.cmn.prototype={
p(){var x=null,w=y.z
return new A.brp(new F.cD(V.bw,$.a4()),new B.al(x,y.bs),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.ef3.prototype={
n5(d){return C.d.cg(L.ia,new A.kS3(d))},
is(d){return this.cEt(d)},
cEt(d){var x=0,w=B.ar(y.cr),v
var $async$is=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.gft()==="en"?K.ajN:new A.eec(new D.e(B8.hpp(d.gft())))
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$is,w)},
mQ(d){return!1}}
A.eec.prototype={
a30(d){return this.a.oj(d)}}
A.d1Y.prototype={
h(d){var x,w=this,v=null,u=E.bz(d)
if(u==null)u=$.by()
x=B.a([E.nJn(w.r,w.e,w.f,w.d)],y.p)
return E.n7(d,B.Q(new B.t(AH.jm,new B.n(Aa.d3,B.h(x,C.k,v,C.b,C.f,0,C.c),v),v),v,v),u.at.bP,v)}}
A.d2O.prototype={
h(d){var x=E.bz(d)
if(x==null)x=$.by()
return E.n7(d,this.bDP(d),x.at.U,null)},
bDP(d){var x=null,w=E.bz(d)
if(w==null)w=$.by()
return M.bB(x,!1,new A.hwj(this,w.a,w),x,x,!0,x,!1,x,x,!1,x,!0,C.r,!1,x,x,x,this.f,x,N.ad,!1,x,this.e,x,x,x,x)}}
var z=a.updateTypes(["A(ha)","Ua(c)","~(k0)","bX<~>()","hv(c)","fg(c)","bfH(c,~(),A)","a5()","bfJ(c,W<x>)","kb<l>(c,D)","a00<~>(b(c))","Uf(c)","b8(c,cD,~()?)","ka<a8?>(c,b?)","~(en)","aMN(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","~(el)","~(ek)","hv(c,D)","Ua(c,~(~()))","aWJ(c)","~(Ul)","~(eS)","~(ef)","JI(c,iF<aX>)","b(JI)","Cp(c,jS)","bC(c,Y<V>,b?)","PH(c,e0)","DM(c,bV,Y<V>)","M2(c,Y<V>,b?)","~()","a7Q(b)","a5(c,b?)","~(Hk)","E6(c,dU,hL)","bfL(c,hH)","aMK(c,b?)","~(ra)","wh(dC)","ho(c,b?)","~(bV)"])
A.l3F.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c.c
v.toString
v=E.bz(v)
if(v==null)v=$.by()
w=w.a.c.c
w.toString
w=E.bz(w)
if(w==null)w=$.by()
return B.d(e,x,x,x,x,x,x,x,x,x,v.c.x.u(w.a.x),C.a1,x,x,x,x)},
$S:59}
A.l3G.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
v=v.cX(x)
w=t[0]
return E.d2i(null,x==="maya",e.c,v,t[3],u,w)},
$S:z+15}
A.l3L.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.l3M.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.R(E.PI(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,S.pF,x),1),E.xb(AC.qc,x,f,x,x,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,10,x,x)},
$S:z+12}
A.l4v.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bw(new A.l4s(x,v,this.b),null,v,null)},
$S:12}
A.l4s.prototype={
$2(a9,b0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Estimate (minutes)",g="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",f="\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e="Sch\xe4tzung (Minuten)",d=this.a,a0=this.b,a1=d.a.c.a.c.jG(a0.b.a),a2=d.a.c.a.c.x===H.h8,a3=B.a2(this.c,C.aa,y.w).w.a.a>=600,a4=a0.b,a5=a0.c?a0.jl(new D.e(d.a.c.a.c.b.b)):C.dE,a6=d.a.c,a7=a6.a.c.b.b,a8=B.d(new D.e(a7).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
a8=E.d1H(C.aC,!1,E.xb(A4.G2,i,d.giw(),i,i,new D.e(a7).j("Back","\u0631\u062c\u0648\u0639","\u623b\u308b","Zur\xfcck")),a8)
if(a2)a6=a3?i:d.b6c()
else{a6=a6.OS(C.cT)
a7=B.d(new D.e(d.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
a6=E.nJx(E.U9(a7,!1,Y.pk,i,a0.ghU()?d.a.c.gia():i),a6)}a7=d.a.c.a.c
x=a7.x
a7=a7.b.b
w=y.p
a7=B.a([E.ng3(new A.l3R(d),x.a,B.a([B.d(new D.e(a7).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),B.d(new D.e(a7).pJ(a1.length),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)],w))],w)
if(a2){a0=B.a([d.cj2()],w)
if(a3)a0.push(d.b6c())
C.d.D(a7,a0)}else{x=E.hvc(a4.a,0)
v=new D.e(d.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
v=E.PI(i,!1,d.ged(),!0,i,a5.v(0,"title"),i,i,i,i,i,i,i,v,1,i,!1,new A.l3S(d,a0),i,i,i,i,i,i,S.pF,i)
u=new D.e(d.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
u=E.PI(i,!1,d.giQ(),!0,i,i,i,i,i,i,i,i,i,u,5,3,!1,new A.l3T(d,a0),i,i,i,i,i,i,S.pF,i)
t=new D.e(d.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
s=y.s
r=B.a([],s)
for(q=0;q<3;++q)r.push(H.bh[q].a)
p=d.a.c.a.c
o=y.N
r=E.nfX(i,a5.v(0,"project"),i,p.gkX(),t,new A.l43(a0,a4),r,!0,a4.d,o)
t=d.a.c.a.c.b.b
p=new D.e(t).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=new D.e(t).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=new D.e(t).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder")
s=B.a([],s)
for(q=0;q<5;++q)s.push(H.bS[q].a)
m=d.a.c.a.c
o=E.nfX(t,a5.v(0,"assignee"),n,m.gkU(),p,new A.l4e(a0,a4),s,!0,a4.e,o)
s=new D.e(d.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.U(2020,1,1,0,0,0,0)
m=B.U(2040,12,31,0,0,0,0)
m=E.nJ7($.dn(),a5.v(0,"due"),p,s,m,a0.gqG(),a4.f)
s=new D.e(d.a.c.a.c.b.b).j(h,g,f,e)
p=a5.v(0,"estimate")
n=C.q.G(a4.r,5,480)
t=d.a.c.a.c.b.b
l=new D.e(t).j(h,g,f,e)
t=new D.e(t).Ic(new D.e(t).j(h,g,f,e),!1)
k=d.a.c.a.c.b.b
s=E.bSI(new B.a7(C.F,i,i,E.nJo(t,new D.e(k).Ic(new D.e(k).j(h,g,f,e),!0),480,5,new A.l4m(a0,a4),l,5,n),i),!0,p,i,!1,s,!1)
p=d.a.c.a.c.b.b
n=E.bSI(new A.dSg(new D.e(p),a4.w,new A.l4n(a0,a4),i),!0,i,i,!1,new D.e(p).j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),!1)
p=new D.e(p).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
l=B.a([],w)
for(t=a4.x.a,q=0;q<3;++q){j=H.hR[q]
k=new D.e(d.a.c.a.c.b.b)
l.push(new E.bSx(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][j.a],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),t.k(0,j),new A.l4o(a0,j),i))}t=E.bSI(AW.i3(l,V.av,8,8),!0,i,i,!1,p,!1)
p=d.a.c.a.c.b.b
l=a4.z
p=B.a([E.nJ2(!1,B.d(new D.e(p).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),!1,new A.l4p(a0,a4),a4.y),K.Ax,new E.M2(B.d(new D.e(p).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,i,i,i,!1,!1,i,i,l,new A.l4q(a0,a4),K.b6o,i)],w)
if(l){l=d.a.c.a.c.b.b
p.push(new A.bYl(new D.e(l),new D.e(l).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a4.Q,new A.l4r(a0),i))}C.d.D(a7,B.a([new B.a7(C.F,i,i,x,i),v,u,r,o,m,s,n,t,E.Jr(B.h(p,C.k,i,C.b,C.j,5,C.c),i,Am.z2,!1)],w))}return F.pL(!1,A.d2w(B.h(a7,C.k,i,C.b,C.j,14,C.c),a6,!1,!0,a8),new A.l3U(d),y.cM)},
$S:z+13}
A.l3U.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.l3R.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B7.lo[d]
x.W()
return null},
$S:2}
A.l3S.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.l3T.prototype={
$1(d){return this.b.oP(d,this.a.a.c.a.c.b.b)},
$S:1}
A.l43.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:1}
A.l4e.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:1}
A.l4m.prototype={
$1(d){var x=this.a
x.b=this.b.oz(d)
x.W()
return null},
$S:2}
A.l4n.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:z+14}
A.l4o.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.l4p.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d)
x.W()
return null},
$S:3}
A.l4q.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.l4r.prototype={
$1(d){var x=this.a
x.b=x.b.oE(d)
x.W()
return null},
$S:2}
A.iiG.prototype={
$0(){return this.blz()},
blz(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.e
t.a=new E.Ul(C.q.cs(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.ae(E.csn(new A.iiF(t,s),r,!1,y.q),$async$$0)
case 2:u=e
if(r.e!=null&&u!=null)s.f.$1(u)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.iiF.prototype={
$1(d){return new Ah.fg(new A.iiE(this.a,this.b,d),null)},
$S:z+5}
A.iiE.prototype={
$2(d,e){var x,w=null,v=this.b,u=v.d,t=B.d(u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),s=this.a
u=B.Q(E.nJv(1,new A.iiB(s,e),u,s.a),w,w)
v=v.c
x=this.c
return E.bfF(B.a([E.bfz(B.d(v.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,new A.iiC(x)),E.U9(B.d(v.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),!1,w,w,new A.iiD(s,x))],y.p),u,t)},
$S:z+19}
A.iiB.prototype={
$1(d){return this.b.$1(new A.iiA(this.a,d))},
$S:z+21}
A.iiA.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.iiC.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.iiD.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x.a*60+x.b)
return null},
$S:0}
A.kfH.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d))},
$S:4}
A.l3A.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iT()},
$S:96}
A.l3z.prototype={
$1(d){return A.nks(new A.l3w(this.a))},
$S:106}
A.l3w.prototype={
$1(d){var x=this.a
return new B.bw(new A.l3t(x),null,x.a.c,null)},
$S:137}
A.l3t.prototype={
$2(d,e){return new G.a5(new A.l3q(this.a),null)},
$S:z+33}
A.l3q.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vY(new A.l3b(w,x),new A.l3c(),new A.l3d(w),new A.l3i(w,x),454,new A.l3j(w),v,null,y.N)},
$S:z+9}
A.l3j.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:61}
A.l3i.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.oyi(x),this.b)},
$S:7}
A.l3c.prototype={
$1(d){return E.ng_(d,null,y.H)},
$S:z+10}
A.l3b.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new G.a5(new A.l38(e,x),null),this.b)},
$S:89}
A.l38.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.cjj(this.b,x,new G.ax(x,y.O))}return x},
$S:10}
A.l3d.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.d1H(C.aC,!1,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.eq&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.d2w(A.oGf(AZ.oY(E.bT4(w,Ap.Lf,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,x),!1,!1,!1,u)),w,!1,!1,t)},
$S:z+11}
A.l2C.prototype={
$0(){return A.nPk(this.a)},
$S:0}
A.l2F.prototype={
$1(d){return d.lm()},
$S:z+2}
A.l31.prototype={
$0(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=o.a.c.b.b,m=new D.e(n).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
n=E.nJk(new D.e(n).j("Clear","\u0645\u0633\u062d","\u30af\u30ea\u30a2","Leeren"),o.e,m,new A.l2T(o),new D.e(n).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"))
m=B.a([],y.r)
x=o.a.c
if(!x.e){w=x.b.b
v=new D.e(w).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
x=new D.e(w).dI(x.c.gj_())
m.push(new B.a1a(A.oy9(o),v+" ("+x+")"))}x=o.a.c
w=x.e
x=x.b.b
x=w?new D.e(x).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(x).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen")
m.push(new B.a1a(new A.l2U(o),x))
x=o.a.c
if(x.e)m.push(new B.a1a(x.gom(),new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen")))
x=o.a.c
w=x.e
x=x.b.b
x=w?new D.e(x).on(q.b.a.a):new D.e(x).oj(q.c.length)
v=o.c
v.toString
v=E.bz(v)
if(v==null)v=$.by()
u=o.c
u.toString
u=E.bz(u)
if(u==null)u=$.by()
t=y.p
w=B.a([n,new A.c50(m,!1,p),B.J(p,p,p,B.d(x,p,p,p,p,p,p,p,p,p,v.c.e.u(u.a.w),p,p,p,p,p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,w,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)],t)
if(o.a.c.e)w.push(new B.a7(C.F,p,1,A.oy3(o),p))
n=q.c
if(n.length===0){n=q.d
m=o.a
if(n){x=m.c
v=new D.e(x.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
s=v
v=x
x=s}else{x=m.c
v=new D.e(x.b.b).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
s=v
v=x
x=s}x=B.d(x,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
v=v.b
if(n){m.toString
u=new D.e(v.b).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck.")}else{m.toString
u=new D.e(v.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an.")}u=B.d(u,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
if(n){m.toString
m=new D.e(v.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen")}else m=p
m=m==null?p:B.d(m,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w.push(E.bT4(m,p,u,n?A.oyc(o):p,x))}else{m=B.a([],t)
for(x=n.length,r=0;r<n.length;n.length===x||(0,B.H)(n),++r)C.d.D(m,B.a([K.Ax,new B.aI(new A.l2V(o,n[r]),p)],t))
w.push(E.Jr(B.h(m,C.k,p,C.b,C.j,0,C.c),p,C.H,!1))}return B.h(w,C.k,p,C.b,C.j,10,C.c)},
$S:319}
A.l2T.prototype={
$1(d){var x=this.a.a.c
new A.l2P(d).$1(x.c)
x.W()
return null},
$S:1}
A.l2P.prototype={
$1(d){return d.c=this.a},
$S:z+2}
A.l2U.prototype={
$0(){return this.a.a.c.oW()},
$S:0}
A.l2V.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=y.N,m=this.b,l=m.a
if(!T.fI(o.a.c.d,n).a.k(0,l)){x=o.a.c.as
w=(x==null?p:x.b.a)===l}else w=!0
x=o.c
x.toString
x=E.bz(x)
v=(x==null?$.by():x).a
x=w?B.dH(v.fy.C(0.12),v.Q):p
u=w?v.id:C.E
t=o.a.c
s=B.d(D.aW(m.b,t.b.b),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
t=t.c4(m.d)
r=o.a.c.b.b
q=r===H.ao?"\u060c ":" \xb7 "
r=new D.e(r).hI(m.f)
t=B.d(t+q+B.jF(r," ","\xa0"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
r=o.a.c
if(r.e){q=B.b6(T.fI(r.d,n).a.k(0,l)?Av.ty:Af.pj,p,p,p,p,p,p,p,p,p,p,18,p,p)
r=q}else r=new E.u3(!m.y,p,8,p)
s=F.R(E.DL(!1,p,r,new A.l2O(o,m),p,!1,p,t,s,p),1)
n=B.cu([l],n)
t=o.a.c.b.b
m=new D.e(t).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return B.J(p,p,p,new B.ad(new B.ai(x,p,new B.iS(C.p,new B.at(u,3,C.O,-1),C.p,C.p),p,p,p,p,C.V),C.S,new B.n(I.cmY,F.C(B.a([s,A.oyf(o,n,m+(t===H.ao?"\u060c ":" \xb7 ")+l)],y.p),C.h,p,C.b,C.j,0,p,p),p),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,w,p,p,p,p,p,p,p,p,C.o,p)},
$S:341}
A.l2O.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l1J.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.A)
for(x=J.P(e),w=this.b;x.B();)t.push(w[x.gF()])
return E.nfZ(!0,new A.l1I(v,this.c),t,u)},
$S:z+8}
A.l1I.prototype={
$3(d,e,f){var x=new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr")
return E.xb(A5.nT,null,this.b?null:e,f,null,x)},
$S:z+6}
A.l1L.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+0}
A.l1M.prototype={
$1(d){return d.y},
$S:z+0}
A.l1N.prototype={
$0(){return A.bpR(this.a,this.b,I.fsQ,this.c)},
$S:0}
A.l1O.prototype={
$0(){return A.bpR(this.a,this.b,I.fsT,this.c)},
$S:0}
A.l1P.prototype={
$0(){return A.bpR(this.a,this.b,I.fsW,this.c)},
$S:0}
A.l2K.prototype={
$3(d,e,f){return E.xb(A5.nT,null,e,f,null,this.a)},
$S:z+6}
A.l2N.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oR(this.b)
x.z=w.giV()
x.W()
return null},
$S:0}
A.l2z.prototype={
$0(){return A.l1R(this.a)},
$S:9}
A.l2w.prototype={
$1(d){return new Ah.fg(new A.l2q(this.a,this.b),null)},
$S:z+5}
A.l2q.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.b,p=new D.e(q.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status"),o=this.a,n=o.a,m=B.a([],y.P)
for(x=y.aj,w=0;w<3;++w){v=L.iX[w]
u=new D.e(q.a.c.b.b)
m.push(new E.pS(v,[u.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),u.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),u.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][v.a],x))}p=E.aMP(m,p,new A.l2f(o,e),n,y.b3)
n=new D.e(q.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
m=o.b
x=B.a([],y.o)
for(u=y.g,w=0;w<3;++w){v=L.j0[w]
t=new D.e(q.a.c.b.b)
x.push(new E.pS(v,[t.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),t.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),t.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][v.a],u))}u=y.p
m=B.a([p,E.aMP(x,n,new A.l2g(o,e),m,y.B)],u)
n=new D.e(q.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
x=y.s
p=B.a([],x)
for(w=0;w<3;++w)p.push(H.bh[w].a)
t=q.a.c
s=y.N
p=E.nfW(r,r,t.gkX(),n,new A.l2h(o,e),p,r,o.c,s)
t=new D.e(t.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
x=B.a([],x)
for(w=0;w<5;++w)x.push(H.bS[w].a)
return B.h(B.a([new U.hI(m,180,12,r),new U.hI(B.a([p,E.nfW(r,r,q.a.c.gkU(),t,new A.l2i(o,e),x,r,o.d,s)],u),180,12,r)],u),C.k,r,C.b,C.f,12,C.c)},
$S:126}
A.l2f.prototype={
$1(d){return this.b.$1(new A.l27(this.a,d))},
$S:z+16}
A.l27.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.l2g.prototype={
$1(d){return this.b.$1(new A.l23(this.a,d))},
$S:z+17}
A.l23.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.l2h.prototype={
$1(d){return this.b.$1(new A.l22(this.a,d))},
$S:17}
A.l22.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.l2i.prototype={
$1(d){return this.b.$1(new A.l21(this.a,d))},
$S:17}
A.l21.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.l2v.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.a1a(new A.l2r(x,d),new D.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen")),new B.a1a(new A.l2s(this.a,x,d),new D.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"))],y.r)},
$S:1558}
A.l2r.prototype={
$0(){A.nPk(this.a)
this.b.$0()},
$S:0}
A.l2s.prototype={
$0(){var x=this.b.a.c
new A.l2j(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.l2j.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+2}
A.jhc.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=E.bz(d)
if(j==null)j=$.by()
x=this.a
w=x.c
v=J.cw(w)
u=v.cg(w,new A.jhb(j,d,(e.b-6*(v.gaf(w)-1))/v.gaf(w)))
t=B.a([],y.j)
for(s=G.a_(w,0,y.F),r=J.P(s.a),s=s.b,q=new G.a0(r,s),x=x.d;q.B();){p=q.c
p=p>=0?new B.v(s+p,r.gF()):B.M(B.Z())
o=p.b
p=x&&p.a===v.gaf(w)-1
n=o.b
m=o.a
if(p)t.push(new E.B5(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,!1,!1,K.a1v,k))
else t.push(new E.B5(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,!1,!1,K.Ob,k))}if(u)x=B.h(t,C.k,k,C.b,C.j,6,C.c)
else{x=B.a([],y.p)
for(w=t.length,l=0;l<t.length;t.length===w||(0,B.H)(t),++l)x.push(new F.bn(1,C.a8,t[l],k))
x=F.C(x,C.h,k,C.b,C.j,6,k,k)}return x},
$S:47}
A.jhb.prototype={
$1(d){var x=null,w=B.bd(x,x,x,x,x,x,x,x,x,this.a.c.e,d.b),v=this.b,u=v.q(y.I).w
v=B.S(v,C.z)
v=v==null?x:v.gS()
return W.ks(x,w,u,v==null?C.w:v)+48>this.c},
$S:1559}
A.m3K.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+18}
A.lyL.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lyM.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.c
s.toString
s=E.bz(s)
if(s==null)s=$.by()
t=t.c
t.toString
t=E.bz(t)
if(t==null)t=$.by()
x=s.c.c.u(t.a.at)
t=this.b
s=B.bd(u,u,u,u,u,u,u,u,u,x,t)
w=d.q(y.I).w
v=B.S(d,C.z)
v=v==null?u:v.gS()
return B.d(W.ks(u,s,w,v==null?C.w:v)<=e.b?t:C.A.k9(this.c," \u2013 "," \u2013\n"),u,u,u,u,u,u,u,u,u,x,C.a1,u,u,u,u)},
$S:98}
A.lyN.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lyK.prototype={
$0(){return new G.a5(new A.lyJ(this.a,this.b),null)},
$S:z+7}
A.lyJ.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=e.b,p=q>=740,o=this.a.a,n=this.b,m=y.p,l=B.a([],m)
for(x=0;x<2;++x){w=Ad.eM[x]
v=new D.e(n.a.c.b.b)
l.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}u=E.ng3(new A.lyI(n),o,l)
t=E.Jr(A.oBP(n),r,r,!1)
l=B.a([],m)
if(p)l.push(F.C(B.a([F.R(u,1),new B.u(360,r,t,r)],m),C.h,r,C.b,C.j,24,r,r))
else C.d.D(l,B.a([u,t],m))
switch(o){case 0:q=A.oBL(n)
n=A.oBK(n,p)
q=p?F.C(B.a([F.R(q,5),F.R(n,6)],m),C.v,r,C.b,C.j,24,r,r):B.h(B.a([q,n],m),C.k,r,C.b,C.j,18,C.c)
break
case 1:q=p?(q-24)/2:r
s=A.owX(n)
if(q==null){q=B.a([new U.hI(A.nOr(n),150,12,r),A.nO8(n)],m)
if(s!=null)q.push(s)
q.push(A.nNN(n,220))}else{o=B.aL(A.nOr(n),y.l)
if(s!=null)o.push(s)
q=B.a([new U.hI(o,150,12,r),new U.hI(B.a([A.nO8(n),A.nNN(n,Math.max(220,q*7/12-48))],m),300,24,r)],m)}q=B.h(q,C.k,r,C.b,C.j,16,C.c)
break
default:q=r}l.push(q)
return B.h(l,C.k,r,C.b,C.j,16,C.c)},
$S:16}
A.lyI.prototype={
$1(d){var x=this.a.a.c
x.w=Ad.eM[d]
x.W()
return null},
$S:2}
A.lyn.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gS()
o=(o==null?C.w:o).Z(1)
x=this.a
w=B.a([new D.e(x.a.c.b.b).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")],y.s)
for(v=this.b,u=this.c,t=0;t<7;++t){s=x.a.c.b.b
r=v[t]
w.push(new D.e(s).gcr()[B.b5(r)-1]+" "+new D.e(s).aX(u[t]))}q=C.d.aC(w,", ")
return B.J(p,p,p,new B.a6(!0,new A.dqR(new D.e(x.a.c.b.b),v,u,e.b/o<290,p),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,q,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)},
$S:116}
A.lym.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:113}
A.lyl.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:90}
A.lys.prototype={
$0(){return A.lyo(this.a)},
$S:9}
A.lyr.prototype={
$1(d){return new A.aWJ(this.a.a.c,this.b)},
$S:z+20}
A.lyq.prototype={
$1(d){return B.a([new B.a1a(new A.lyp(this.b,d),new D.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"))],y.r)},
$S:1560}
A.lyp.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ou(x.gc0())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lyt.prototype={
$0(){return A.lyE(this.a)},
$S:9}
A.lyH.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bfF(B.a([E.bfz(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lyF(d)),E.kE(B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lyG(d))],y.p),x,v)},
$S:z+1}
A.lyF.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lyG.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lyy.prototype={
$1(d){var x=this.a
new A.lyx(x,d).$0()
x.W()
return null},
$S:z+22}
A.lyx.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lyz.prototype={
$1(d){var x=this.a
new A.lyw(x,d).$0()
x.W()
return null},
$S:8}
A.lyw.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lyA.prototype={
$1(d){var x=this.a
new A.lyv(x,d).$0()
x.W()
return null},
$S:z+23}
A.lyv.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lyC.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a1(5+d*55)*60)},
$S:4}
A.lyB.prototype={
$1(d){var x=this.a
new A.lyu(x,d).$0()
x.W()
return null},
$S:8}
A.lyu.prototype={
$0(){return this.a.e=C.i.a1(5+this.b*55)*60},
$S:0}
A.lyD.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=x.d,r=y.p
return e.b>=720?F.C(B.a([F.R(v,6),F.R(B.h(B.a([u,t,s],r),C.k,w,C.b,C.j,20,C.c),5)],r),C.v,w,C.b,C.j,24,w,w):B.h(B.a([u,v,t,s],r),C.k,w,C.b,C.j,16,C.c)},
$S:47}
A.lzl.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc0(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qM(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.nJ8($.dn(),p.v(0,"start"),m,o,l,q.gpC(),n)
l=p.v(0,"end")
l=E.Jr(E.bSI(new A.bYl(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.lza(t),u),!0,l,u,!1,u,!1),u,C.H,!1)
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.G)
for(x=y.c9,w=0;w<3;++w){v=H.bh[w]
m.push(new E.pS(v.a,D.aW(v.b,s),x))}s=E.aMP(m,o,new A.lzb(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
o=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,l,s,E.PI(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,o,u,u,q,4,2,!1,new A.lzc(t),u,u,u,u,u,u,S.pF,u)],y.p),C.k,u,C.b,C.f,10,C.c)},
$S:85}
A.lza.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.lz3(x,d).$0()
w.W()
return null},
$S:2}
A.lz3.prototype={
$0(){return this.a.gc0().c=this.b},
$S:0}
A.lzb.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.lz2(x,d).$0()
w.W()
return null},
$S:1}
A.lz2.prototype={
$0(){return this.a.gc0().d=this.b},
$S:0}
A.lzc.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.lz1(x,d).$0()
w.W()
return null},
$S:1}
A.lz1.prototype={
$0(){return this.a.gc0().e=this.b},
$S:0}
A.ivz.prototype={
$2(d,e){return e>d?e:d},
$S:40}
A.ivA.prototype={
$2$align(d,e){var x,w=null,v=e==null?C.h:e,u=B.a([],y.p)
for(x=0;x<7;++x)u.push(new F.bn(1,C.a8,d.$1(x),w))
return F.C(u,v,w,C.b,C.j,0,w,w)},
$1(d){return this.$2$align(d,null)},
$S:1561}
A.ivy.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=v.c,t=x.b,s=Ar.a8l(d,v.e,e.b/7-2,t,u),r=u.j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden"),q=u.a===H.ao?"\u060c ":" \xb7 ",p=x.c,o=x.d
return B.h(B.a([B.d(r+q+u.aX(0)+"\u2013"+u.aX(p),w,w,w,w,w,w,w,w,w,t,w,w,w,w,w),o.$2$align(new A.ivv(s,t),C.cl),o.$1(new A.ivw(v,p)),o.$2$align(new A.ivx(v,t),C.v)],y.p),C.k,w,C.b,C.j,6,C.c)},
$S:16}
A.ivv.prototype={
$1(d){var x=null
return B.d(this.a.a[d],x,x,1,x,x,x,x,!1,x,this.b,C.a1,x,x,x,x)},
$S:363}
A.ivw.prototype={
$1(d){var x=null
return B.Q(new B.u(x,102,E.nJg(C.x,1,x,this.a.e[d]/this.b,20,x,20),x),x,x)},
$S:673}
A.ivx.prototype={
$1(d){var x=null,w=this.a,v=w.c,u=w.d
w=w.f?C.A.cU(v.K0(u[d]),0,1):v.K0(u[d])
return B.d(w,x,x,x,x,x,x,x,x,x,this.b,C.a1,x,x,x,x)},
$S:363}
A.lNB.prototype={
$0(){return new G.a5(new A.lMO(this.a),null)},
$S:z+7}
A.lMO.prototype={
$2(b1,b2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=null,b0=B.S(b1,C.z)
b0=b0==null?a9:b0.gS()
b0=(b0==null?C.w:b0).Z(1)
x=B.S(b1,C.z)
x=x==null?a9:x.gS()
w=32*C.i.G((x==null?C.w:x).Z(1),1,1.25)
x=this.a
v=x.a.c.gnN()
u=new D.e(x.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
t=y.p
s=B.a([],t)
if(v.length===0)s.push(E.DL(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=v.length,q=0;p=v.length,q<p;v.length===r||(0,B.H)(v),++q)s.push(A.oCV(x,v[q]))
r=x.a.c.b.b
o=B.d(new D.e(r).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
r=p===0?a9:new D.e(r).nY(new B.aV(v,new A.lLd(),B.aN(v).l("aV<1>")).gaf(0),v.length)
r=r==null?a9:B.d(r,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
s.push(E.DL(!1,AA.ahm,I.dCK,new A.lLe(x),a9,a9,a9,r,o,a9))
n=new A.JI(u,s,48,AT.il)
m=x.a.c.gnZ()
s=new D.e(x.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
u=B.a([],t)
if(m.length===0)u.push(E.DL(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=G.a_(m,0,y.a5),p=J.P(r.a),r=r.b,o=new G.a0(p,r);o.B();){l=o.c
l=l>=0?new B.v(r+l,p.gF()):B.M(B.Z())
k=l.a
j=l.b
l=m.length
i=new D.e(x.a.c.b.b).nM(j)
h=x.a.c
g=h.b.b
f=j.a
g=D.aW(f[3],g)
u.push(A.nR2(x,k===0,k===l-1,"today-blocks-lead-"+k,h.c4(f[4]),i,g))}u.push(E.DL(!1,a9,I.dE_,new A.lLf(x),a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
e=new A.JI(s,u,48,A1.ny)
d=x.a.c.gmJ()
u=new D.e(x.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
s=B.a([],t)
if(d.length===0)s.push(E.DL(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=d.length,p=y.w,o=y.O,q=0;q<d.length;d.length===r||(0,B.H)(d),++q){a0=d[q]
l=x.a.c.b.b
i=D.aW(a0.b,l)
l=new D.e(l).gcr()[B.b5(a0.f)-1]
h=x.c
h.toString
h=B.a2(h,C.z,p)
h=h==null?a9:h.w
h=h==null?a9:h.gS()
if((h==null?C.w:h).Z(1)>=1.5)h="\n"
else h=x.a.c.b.b===H.ao?"\u060c ":" \xb7 "
s.push(new E.M2(new B.N(i,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.N(l+h+x.a.c.c4(a0.d),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.c4(I.dk4,24,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,new G.ax("today-later-lead-"+a0.a,o)),a9,new A.lLq(x,a0),a9,!1,a9,a9,!1,a9,K.a1P,a9))}a1=new A.JI(u,s,48,A1.nA)
u=new D.e(x.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
s=B.a([],t)
for(q=0;q<5;++q){a2=H.bS[q]
r=a2.a
p=x.a.c
l=p.b.b
i=a2.b
h=D.aW(i,l)
l=D.aW(i,l)
a3=p.jk(r)
A:{if(a3!=null){p=x.a.c.b.b
p=D.aW(a3.b,p)
break A}p=new D.e(x.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}s.push(new E.M2(new B.N(l,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.N(p,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.a6(!0,new B.u(24,24,new B5.GR(C.K,w,w,w,w,B6.eF,new E.bfy(h,w,new G.ax("today-team-lead-"+r,o)),a9),a9),a9),a9,a9,a9,!1,a9,a9,!1,a9,K.a1P,a9))}a4=new A.JI(u,s,48,A1.m9)
u=x.a.c
a5=u.z.a[0]
u=u.jw(H.iS)
a6=O.lm(new A.lLB(x,a5),x.a.c.a.e.$0(),u,y.k)
u=new A.lNe()
a7=new G.cp(A.oDI(x),x.w)
a8=new G.cp(A.oCI(x),x.y)
s=x.a.c.b.b
r=$.dn()
p=new D.e(s).gcr()[B.b5(r)-1]
o=s===H.ao?"\u060c ":" \xb7 "
r=B.d(p+o+new D.e(s).hI(r),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
s=x.c
s.toString
s=E.bz(s)
if(s==null)s=$.by()
p=new D.e(x.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
o=x.c
o.toString
o=E.bz(o)
if(o==null)o=$.by()
l=x.c
l.toString
l=E.bz(l)
if(l==null)l=$.by()
l=B.a([B.h(B.a([new E.Js(r,s.a.x,1,a9),B.J(a9,a9,a9,B.d(p,a9,a9,a9,a9,a9,a9,a9,a9,a9,o.c.b.u(l.a.w),a9,a9,a9,a9,a9),!1,a9,a9,a9,a9,a9,!1,a9,!1,a9,a9,!0,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,C.o,a9)],t),C.v,a9,C.b,C.j,4,C.c)],t)
if(b2.b>=580*b0)C.d.D(l,B.a([R.lT(a9,B.a([new R.fu(a9,a9,B.a([a7,C.an,a8],t))],y.S),A8.YT,P.dC,P.fE),A.oCQ(x,n,a4,v.length!==0),F.C(B.a([F.R(u.$1(B.a([e,a1],t)),1),F.R(a6,1)],t),C.v,a9,C.b,C.j,20,a9,a9)],t))
else C.d.D(l,B.a([a7,a8,B.iy(new G.cp(n,x.x),a9,a9,a9),e,a4,a6,a1],t))
return u.$1(l)},
$S:10}
A.lLd.prototype={
$1(d){return d.y},
$S:z+0}
A.lLe.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lLf.prototype={
$0(){return this.a.bv(H.fa)},
$S:0}
A.lLq.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lLB.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=this.a,k=new D.e(l.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),j=B.a([],y.p),i=this.b,h=J.cw(i)
if(h.gaR(i))j.push(E.DL(!1,m,m,m,m,m,m,m,B.d(new D.e(l.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),m))
for(x=G.a_(i,0,y.n),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=e.b;v.B();){t=v.c
t=t>=0?new B.v(x+t,w.gF()):B.M(B.Z())
s=t.a
r=t.b
t=h.gaf(i)
q=l.a.c.b.b
p=r.a
o=p[0]
u.toString
o=new D.e(q).oS(o,u)
q=l.a.c
q=new D.e(q.b.b).l5(r,q.cX(p[3]))
n=l.a.c.b.b
j.push(A.nR2(l,s===0,s===t-1,"today-feed-lead-"+s,D.aW(p[4],n),o,q))}return new A.JI(k,j,48,Ba.pL)},
$S:z+24}
A.lNe.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,16,C.c)},
$S:60}
A.lEX.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=null,n=y.p,m=B.a([],n)
for(x=G.a_(d.d,0,y.l),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=d.e,t=this.a,s=y.v;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.Z())
q=B.a([],n)
if(r.a>0){p=t.c.q(s)
p=p==null?o:p.w.c
if(p==null)p=$.by()
q.push(new B.n(new B.af(u,0,8,0),new B.aA(p.a.ay,!0,Ai.m4,o),o))}q.push(r.b)
C.d.D(m,q)}return E.Jr(B.h(m,C.k,o,C.cU,C.f,0,C.c),d.a,A_.b1,!1)},
$S:z+25}
A.lEY.prototype={
$3$level(d,e,f){var x=f?P.fE:P.m6
return R.lT(null,B.a([new R.fu(null,null,B.a([d,C.an,e],y.p))],y.S),A8.YT,P.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:170}
A.lFS.prototype={
$2(d,e){var x=null,w=y.be
return new E.Cp(this.a,new B.n(new B.K(0,0,0,B.a2(d,C.hv,y.w).w.f.d),AL.EJ(G.eq(!0,B.Q(new B.n(Aa.d3,Az.F7(C.K,new B.aI(this.b,x),x,new B.bh(y.m.a(e.a),new B.bk(0.96,1,w),w.l("bh<bK.T>"))),x),x,x),!0,!1,C.H,!0,!0),d,!0,!1,!1,!1),x),x)},
$S:z+26}
A.lJm.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+0}
A.lJq.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=v.c
x=2
return B.ae(A.oDe(t,new A.lJx(r,t,44*C.i.G(s,1,1.6),s,v.d)),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giV()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lJx.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([E.kE(B.d(new D.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,!1,q,new A.lJr(d))],y.p),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.c)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new Ab.bV(D.aW(t.b,s.b.b),q,q,q,q,B.a([s.c4(t.d)],v),q,!0,t.a))}return E.bfF(m,Ab.qB(!0,j,q,new A.lJs(n),new A.lJt(n),q,q,new A.lJu(l),new A.lJv(),l*k,q,new A.lJw(d),q,p),o)},
$S:z+1}
A.lJr.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lJw.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+41}
A.lJt.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return E.PI(x,!1,e.a,!0,x,x,e.b,x,x,x,new D.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,1,x,!1,x,e.c,x,Al.k4,new D.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,S.pF,x)},
$S:z+28}
A.lJs.prototype={
$1(d){var x=null
return new B.n(Z.aX,B.d(new D.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:27}
A.lJu.prototype={
$3(d,e,f){var x=null,w=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.a0_(f.k(0,C.t),this.a,x,x,!1,w,!0,f,x)},
$S:z+29}
A.lJv.prototype={
$3(d,e,f){return B.h(B.a([e,new F.au(1,C.R,E.Jr(f,null,A_.b1,!1),null)],y.p),C.k,null,C.b,C.f,8,C.c)},
$S:123}
A.lJl.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).ob(s)
u=new D.e(u.a.c.b.b).oK(x)
t=w.e
t=w.d?t.gkh():t.ax
return new B.hf(B.J(v,v,v,Ac.cK(C.F,B.d(x,L.ji,v,v,v,v,v,v,v,v,w.c.w.lo(t,46,1.1),v,C.U,v,v,v),A6.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lJn.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:76}
A.lJo.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=D.aW(x.c.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,L.jh,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:332}
A.lJp.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=r.b,n=o.a
n=B.d(p?new D.e(n.c.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"):new D.e(n.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=p?Af.pj:AS.lH
w=r.c
x=B.b6(x,q,q,q,q,q,q,q,q,q,q,14*C.i.G(w,1,1.4),q,q)
if(p)v=o.a.c.goq()
else v=r.d.length===0?q:r.e
u=E.kE(n,x,!1,Ae.hI,v)
o=B.d(new D.e(o.a.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
t=E.kE(o,q,!1,Ae.i1,p&&r.d.length!==0?r.e:q)
p=y.p
s=e.b<242*w?B.h(B.a([u,t],p),C.k,q,C.b,C.j,6,C.c):F.C(B.a([F.R(u,1),F.R(t,1)],p),C.h,q,C.b,C.j,8,q,q)
o=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,o,r.f,q),s],p),C.k,q,C.b,C.f,10,C.c)},
$S:16}
A.lEW.prototype={
$4(d,e,f,g){var x=null,w=e.toUpperCase()!==e.toLowerCase()?e.toUpperCase():e,v=this.a,u=this.b,t=this.c.a.c.b.b===H.ao?0:0.9
return E.Jr(B.J(x,x,x,B.h(B.a([B.d(w,x,x,x,x,x,x,x,x,x,v.r.yz(u.ax,t),x,x,x,x,x),Ac.cK(C.F,B.d(f,x,x,x,x,x,x,x,x,x,v.w.u(u.at),x,x,x,x,x),A6.aB)],y.p),C.k,x,C.cU,C.j,3,C.c),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e+", "+g,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new G.ax("today-stat-"+d,y.O),Bb.q5,!1)},
$S:383}
A.lEV.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this,p=null,o=B.S(d,C.z)
o=o==null?p:o.gS()
x=(o==null?C.w:o).Z(1)
o=q.a
w=o.a.c
v=new D.e(w.b.b).dI(w.gj7().length)
u=new D.e(o.a.c.b.b).aX(q.b)
w=o.a.c.b.b
t=new A.ep0(new D.e(w),q.c,e.b/x<230,p)
s=q.d
r=y.p
r=B.a([R.lT(p,B.a([new R.fu(p,p,B.a([s.$4("tasks",new D.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,v),C.an,s.$4("hours",new D.e(o.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,u)],r))],y.S),AE.YU,P.dC,P.fE)],r)
if(e.d<1/0)r.push(F.R(t,1))
else r.push(new B.u(p,106*C.i.G(x,1,1.5),t,p))
return B.h(r,C.k,p,C.b,C.j,10,C.c)},
$S:16}
A.lFe.prototype={
$0(){var x=this.b
return this.a.a.c.iP(B.a([x.a],y.s),!x.y)},
$S:0}
A.lFd.prototype={
$3(d,e,f){var x,w,v,u,t=this,s=null,r=t.a,q=r.y,p=q||e.k(0,C.B),o=t.b,n=E.Co(o),m=t.c,l=m.c
l.toString
l=E.bz(l)
if(l==null)l=$.by()
x=p?1:0
w=E.a7F(n.cvx(l.as.a.c,x),o,q,!1)
v=e.k(0,C.t)
x=m.a.c
l=B.d(D.aW(r.b,x.b.b),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
n=t.d
u=r.d
m=B.d(n?x.c4(u)+A.nRe(m)+new D.e(m.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):x.c4(u),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
if(q)n=An.ep(s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,Ao.aS,s,new B.aJ(B.dl(s,s,o.ax,s,C.kj,s,s,s,s,s,s,s,s,s,s,s,s,!0,s,s,s,s,s,s,s,s),y.e))
else n=n?An.ep(s,s,s,s,s,s,s,s,new B.aJ(o.id,y.x),s,s,s,s,s,s,s,s,s,s,s,s,Ao.aS,s,A9.b4Q):s
if(v){x=o.ok
x=w.cv4(x.C(0),x)}else x=w
return E.DL(!1,s,B.b9(E.o3(q?B.b6(Au.cW,s,s,o.id,s,s,s,s,s,s,s,17,s,s):s,x,s,s,!1,C.n,s),24,new G.ax("today-plan-lead-"+r.a,y.O)),s,s,s,n,m,l,s)},
$S:z+30}
A.lV4.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.m_J.prototype={
$1(d){return new E.a7Q(d,null)},
$S:z+32}
A.lZv.prototype={
$1(d){var x=null,w=B.a([this.a.$1(d)],y.p),v=this.b.$1(new A.lZu(d,this.c))
w.push(new A.c50(v,!0,x))
return F.a3(B.h(w,C.k,x,C.b,C.f,12,C.c),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+4}
A.lZu.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lZw.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.b.$1(new A.lZs(d,q.e))
if(o==null)o=I.dWz
x=B.d(q.c,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=q.d.$1(d)
v=B.a([],y.p)
for(u=J.iI(o),t=u.gC5(o),t=B.fm(t,1,p,t.$ti.l("cs.E")),s=t.$ti,t=new B.dg(t,t.gaf(0),s.l("dg<cs.E>")),s=s.l("cs.E");t.B();){r=t.d
if(r==null)r=s.a(r)
v.push(new E.B5(new B.N(r.b,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),r.a,p,!1,!1,K.Ob,p))}v.push(E.kE(B.d(new D.e(q.a.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,new A.lZt(d)))
if(u.gf9(o))v.push(E.U9(B.d(u.gb5(o).b,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!1,p,p,u.gb5(o).a))
return F.a3(E.bfF(v,w,x),C.m,p,C.u,p,p,p,p,p,p,!1,C.x)},
$S:z+4}
A.lZs.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lZt.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.m_o.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bfF(B.a([E.bfz(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lZx(d)),E.kE(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lZy(d)),E.U9(B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,x,new A.lZz(d))],y.p),u,v)},
$S:z+1}
A.lZx.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZy.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZz.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m0l.prototype={
$1(d){var x,w,v,u,t,s=null,r=this.a,q=r.a.c.b.b,p=B.d(new D.e(q).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),o=new D.e(q).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
q=new D.e(q).j("No matching commands","\u0644\u0627 \u062a\u0648\u062c\u062f \u0623\u0648\u0627\u0645\u0631 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30b3\u30de\u30f3\u30c9\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Befehle")
x=B.a([],y.u)
for(w=0;w<4;++w){v=H.bJ[w]
u=new D.e(r.a.c.b.b)
t=v.a
x.push(new E.Hk([u.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),u.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),u.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),u.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],new A.m00(r,v),new B.c4(I.aaU[t],s,s,s,s,s,s,s,s,s,s,s,s,s),s))}x.push(new E.Hk(new D.e(r.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.nQJ(r),A7.el,s))
x.push(new E.Hk(new D.e(r.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),r.giq(),Ak.C9,s))
u=r.a.c
if(u.as!=null)x.push(new E.Hk(new D.e(u.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),r.gia(),Y.pk,r.OS(C.cT)))
return E.bfF(C.aC,E.nJ4(!0,x,q,o,new A.m01(d),s),p)},
$S:z+1}
A.m00.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.m01.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$S:z+34}
A.lZ_.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Aufgaben",j="Zeiterfassung",i="Settings",h="\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a",g="Einstellungen",f=this.a,e=f.a.c
if(!e.f){e=e.b.b
x=B.d(new D.e(e).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
return A.d2w(E.bT4(B.d(new D.e(e).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,l,new A.lXQ(f),x),l,!1,!0,l)}switch(e.r.a){case 0:e=A.oE4(f)
break
case 1:e=A.oyl(f)
break
case 2:e=A.oBO(f)
break
case 3:e=A.oBN(f)
break
default:e=l}if(B.a2(d,C.aa,y.w).w.a.a<600){x=B.S(d,C.z)
x=x==null?l:x.gS()
w=(x==null?C.w:x).Z(1)>1.5}else w=!1
if(w){x=f.a.c
v=x.r
x=x.as
u=B.a([],y.T)
for(t=0;t<4;++t){s=H.bJ[t]
r=new D.e(f.a.c.b.b)
q=s.a
u.push(new M.dU([r.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),r.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",k),r.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",j),r.j(i,h,"\u8a2d\u5b9a",g)][q],new B.c4(I.aaU[q],l,l,l,l,l,l,l,l,l,l,l,l,l),l,!0,l))}p=B2.us(e,new A.lXR(f),u,!1,N.bl,l,l,new A.lXS(f),l,new A.lY2(f),v.a,x==null)}else{x=B.d("Stint",l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
v=B.a([],y.f)
for(u=y.E,t=0;t<4;++t){s=H.bJ[t]
r=s.a
q=I.aaU[r]
o=new D.e(f.a.c.b.b)
v.push(new E.a_Y(new G.ax(s,u),new B.c4(q,l,l,l,l,l,l,l,l,l,l,l,l,l),new B.N([o.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),o.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",k),o.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",j),o.j(i,h,"\u8a2d\u5b9a",g)][r],l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)))}u=f.a.c
p=new E.bSv(v,u.r.a,new A.lYd(f),e,l,x,u.as==null,l)}e=B.a([],y.cD)
for(x=G.a_(B.a([new B.v(f.w,N.aG),new B.v(f.x,N.bp),new B.v(f.y,N.bp),new B.v(f.z,N.aG)],y.U),0,y.b),v=J.P(x.a),x=x.b,u=new G.a0(v,x);u.B();){r=u.c
r=r>=0?new B.v(x+r,v.gF()):B.M(B.Z())
n=r.a
m=r.b
r=f.a.c.b.b
e.push(new E.a7R(m.a,new D.e(r).gki()[n].a,new B.N(new D.e(r).gki()[n].b,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),m.b))}f=f.a.c
return E.nJy(p,f.gpF(),f.CW,e)},
$S:135}
A.lXQ.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fe(H.bj)
return null},
$S:0}
A.lY2.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.lXR.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.c
o.toString
o=E.bz(o)
x=(o==null?$.by():o).a
o=f.a
w=o.k(0,C.Y)
v=w?x.id:x.db
u=E.Co(x)
t=w||o.k(0,C.B)?1:0
s=E.a7F(u.IF(o.k(0,C.t)?x.ok:q,t),x,w,!1)
u=H.bJ[f.c]
t=y.p
r=F.C(B.a([B.mZ(e.b,new B.bb(17,q,q,q,q,v,q,q,q),q),new E.u3(w,q,5,q)],t),C.h,q,C.b,C.f,3,q,q)
p=p.c
p.toString
p=E.bz(p)
return E.o3(new B.n(I.coR,B.h(B.a([r,B.d(e.a,q,q,q,q,q,q,q,q,q,(p==null?$.by():p).c.x.u(v),C.a1,q,q,q,q)],t),C.h,q,C.b,C.f,0,C.c),q),s,new G.ax(u,y.E),q,!1,C.n,q)},
$S:z+35}
A.lXS.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=B.a([],y.p)
for(x=e.b,w=y.I,v=y.w,u=this.a,t=y.v,s=0;s<4;++s){r=H.bJ[s]
q=new D.e(u.a.c.b.b)
p=r.a
q=[q.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),q.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),q.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),q.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][p]
o=u.c.q(t)
o=o==null?l:o.w.c
if(o==null)o=$.by()
n=d.q(w).w
m=B.a2(d,C.z,v)
m=m==null?l:m.w
m=m==null?l:m.gS()
if(m==null)m=C.w
k.push(new F.bn(C.i.cc(W.ks(l,new B.bQ(q,l,l,C.a2,l,l,l,l,l,l,o.c.x),n,m)+12),C.a8,x[p],l))}return E.bfM(G.eq(!0,F.C(k,C.h,l,C.b,C.j,2,l,l),!0,!1,C.H,!0,!1),A_.b1)},
$S:z+36}
A.lYd.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.ipG.prototype={
$2(d,e){var x,w,v,u,t=null,s=E.bz(d),r=(s==null?$.by():s).c.r,q=this.a.c,p=q.toUpperCase()!==q.toLowerCase()
if(p)x=r
else{s=r.r
x=r.zG((s==null?12:s)+1,0)}w=p?q.toUpperCase():q
s=B.bd(t,t,t,t,t,t,t,t,t,x,w)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?t:u.gS()
if(W.ks(t,s,v,u==null?C.w:u)+12<=e.b)return E.ng0(B.d(q,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))
return B.J(t,t,t,new B.n(AV.ch,B.h(B.a([B.d(w,t,t,t,t,t,t,q,t,t,x,t,t,t,t,t),K.Ax],y.p),C.k,t,C.b,C.j,4,C.c),t),!1,t,t,t,t,t,!1,t,!1,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)},
$S:10}
A.kPi.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfz().b,u=new A.kPj(w,v),t=new A.kPk(w,v),s=t.$1(C.ae),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.I
break}return E.nJ0(q,new A.kPd(w,v),r,!1,x,new B.lN(v.b.b,x,x),I.dUM,x,new A.kPe(u),new A.kPf(u),L.ia,s,"Stint")},
$S:z+37}
A.kPj.prototype={
$1(d){var x=this.a
return new A.cmn(x.gfz(),new A.kPh(x,this.b),x.f)},
$S:7}
A.kPh.prototype={
$1(d){var x=this.b
new A.kPg(this.a,d,x).$0()
x.W()},
$S:z+38}
A.kPg.prototype={
$0(){var x=this.b
this.a.e=x.i(0,A0.o8)
this.c.c=x.i(0,X.i_)},
$S:0}
A.kPk.prototype={
$1(d){var x=this.b,w=E.o52(x.r,x.f,d)
if(x.c)return w.lD(X.i_)
if(this.a.e)return w.lD(A0.o8)
return w},
$S:z+39}
A.kPe.prototype={
$1(d){return B.a([A.nks(this.a)],y.R)},
$S:152}
A.kPf.prototype={
$1(d){return A.nks(this.a)},
$S:106}
A.kPd.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oF(!0,q)
r=this.a
x=B.az(y.C,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cH(C.cT,!u,!1,!1,u,C.aO),new A.kPb(r))}e.toString
return new O.ho(s,B.hy(Bc.Dr(new AO.hx(x,e,t),new A.kPc(r)),q),t)},
$S:z+40}
A.kPc.prototype={
$0(){var x=this.a.f.gbc()
return x==null?null:x.i6()},
$S:0}
A.kPb.prototype={
$0(){var x=this.a.f.gbc()
return x==null?null:x.hl()},
$S:0}
A.mcv.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127}
A.kS3.prototype={
$1(d){return d.gft()===this.a.gft()},
$S:486}
A.hwj.prototype={
$3(d,e,f){var x,w,v,u,t=null,s=e.k(0,C.G),r=e.k(0,C.B),q=this.b,p=E.Co(q),o=this.a,n=o.x,m=r?1:0,l=s?B.z(q.cx,q.e,0.5):t,k=s?0.4:1
if(s)x=q.dx
else x=q.db
w=p.Sk(l,E.q2(q,e),x,k,n/2,m)
m=this.c
v=new AJ.w(B.a([null,m.at.U],y.L),e)
k=E.K4(d,v.gdk())
x=E.xc(v,w)
q=w.d
l=m.a
u=q==null?l.db:q
u=m.z.OR(l,u)
m=u
m=B.a([B.bs(o.d,new B.bb(n*0.38,t,t,t,t,q,t,m,t))],y.p)
return new M.bC(k,N.a7,B.b9(E.o3(new B.ac(C.K,t,C.a0,C.m,m,t),x,t,t,!0,C.n,t),n,t),t)},
$S:z+27};(function installTearOffs(){var x=a._instance_0u
x(A.cjo.prototype,"giw","cd",3)
var w
x(w=A.brp.prototype,"gia","hl",31)
x(w,"giq","ec",3)
x(w,"gkT","i6",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.k,[A.cjj,A.aWJ,A.bRI,A.cmn])
x(B.m,[A.cjo,A.ck9,A.brp,A.eeb])
x(B.dV,[A.l3F,A.l3G,A.l4v,A.l4s,A.l3U,A.iiE,A.l3t,A.l3q,A.l3b,A.l38,A.l1J,A.l2q,A.jhc,A.m3K,A.lyM,A.lyJ,A.lyn,A.lyD,A.lzl,A.ivz,A.ivy,A.lMO,A.lLB,A.lFS,A.lJt,A.lJn,A.lJp,A.lEV,A.lV4,A.lZ_,A.lXS,A.ipG,A.kPi,A.kPd])
x(B.d7,[A.l3L,A.l3M,A.l3R,A.l3S,A.l3T,A.l43,A.l4e,A.l4m,A.l4n,A.l4o,A.l4p,A.l4q,A.l4r,A.iiF,A.iiB,A.kfH,A.l3A,A.l3z,A.l3w,A.l3j,A.l3i,A.l3c,A.l3d,A.l2F,A.l2T,A.l2P,A.l2V,A.l1I,A.l1L,A.l1M,A.l2K,A.l2w,A.l2f,A.l2g,A.l2h,A.l2i,A.l2v,A.l2j,A.jhb,A.lyI,A.lym,A.lyl,A.lyr,A.lyq,A.lyH,A.lyy,A.lyz,A.lyA,A.lyC,A.lyB,A.lza,A.lzb,A.lzc,A.ivA,A.ivv,A.ivw,A.ivx,A.lLd,A.lNe,A.lEX,A.lEY,A.lJm,A.lJx,A.lJw,A.lJs,A.lJu,A.lJv,A.lJl,A.lJo,A.lEW,A.lFd,A.m_J,A.lZv,A.lZu,A.lZw,A.lZs,A.m_o,A.m0l,A.m01,A.lY2,A.lXR,A.lYd,A.kPj,A.kPh,A.kPk,A.kPe,A.kPf,A.mcv,A.kS3,A.hwj])
x(B.i,[A.bYl,A.dSg,A.c50,A.dqR,A.ep0,A.a0y,A.JI,A.d1Y,A.d2O])
x(B.dR,[A.iiG,A.iiA,A.iiC,A.iiD,A.l2C,A.l31,A.l2U,A.l2O,A.l1N,A.l1O,A.l1P,A.l2N,A.l2z,A.l27,A.l23,A.l22,A.l21,A.l2r,A.l2s,A.lyL,A.lyN,A.lyK,A.lys,A.lyp,A.lyt,A.lyF,A.lyG,A.lyx,A.lyw,A.lyv,A.lyu,A.lz3,A.lz2,A.lz1,A.lNB,A.lLe,A.lLf,A.lLq,A.lJq,A.lJr,A.lFe,A.lZt,A.lZx,A.lZy,A.lZz,A.m00,A.lXQ,A.kPg,A.kPc,A.kPb])
w(A.cjf,B.fv)
w(A.ef3,B.eh)
w(A.eec,E.b0W)})()
B.cz(b.typeUniverse,JSON.parse('{"cjj":{"k":[],"b":[]},"aWJ":{"k":[],"b":[]},"ck9":{"m":["aWJ"]},"brp":{"m":["cmn"]},"JI":{"i":[],"b":[]},"bRI":{"k":[],"b":[]},"cmn":{"k":[],"b":[]},"cjo":{"m":["cjj"]},"bYl":{"i":[],"b":[]},"dSg":{"i":[],"b":[]},"c50":{"i":[],"b":[]},"dqR":{"i":[],"b":[]},"ep0":{"i":[],"b":[]},"a0y":{"i":[],"b":[]},"eeb":{"m":["bRI"]},"ef3":{"eh":["Fc"],"eh.T":"Fc"},"eec":{"Fc":[]},"d1Y":{"i":[],"b":[]},"d2O":{"i":[],"b":[]}}'))
var y=(function rtii(){var x=B.L
return{m:x("cA<r>"),h:x("eS"),k:x("aX"),I:x("e2"),c:x("o<bV>"),T:x("o<dU>"),U:x("o<+(dN<m<k>>,jv)>"),r:x("o<+act,label(~(),l)>"),R:x("o<d5<@>>"),s:x("o<l>"),j:x("o<B5>"),u:x("o<Hk>"),f:x("o<a_Y>"),A:x("o<Jt>"),_:x("o<Ug<en>>"),J:x("o<pS<eS>>"),Q:x("o<pS<ra>>"),V:x("o<pS<ef>>"),G:x("o<pS<l>>"),o:x("o<pS<ek>>"),P:x("o<pS<el>>"),Y:x("o<pS<r>>"),a:x("o<Uh<l>>"),d:x("o<a02>"),cD:x("o<a7R>"),S:x("o<fu>"),p:x("o<b>"),L:x("o<bf?>"),bs:x("al<fk>"),z:x("al<m<k>>"),cd:x("al<ck9>"),t:x("al<brp>"),w:x("eT"),W:x("en"),by:x("ra"),b:x("+(dN<m<k>>,jv)"),F:x("+act,label(~(),l)"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),a5:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),C:x("h_"),X:x("ef"),N:x("l"),ch:x("Hk"),cr:x("Fc"),cy:x("Ug<en>"),D:x("pS<eS>"),Z:x("pS<ra>"),K:x("pS<ef>"),c9:x("pS<l>"),g:x("pS<ek>"),aj:x("pS<el>"),db:x("pS<r>"),a2:x("Uh<l>"),B:x("ek"),b3:x("el"),be:x("bk<r>"),E:x("ax<vL>"),O:x("ax<l>"),cb:x("ax<l?>"),l:x("b"),x:x("aJ<f?>"),e:x("aJ<aD?>"),v:x("bk5"),y:x("A"),i:x("r"),q:x("x"),d1:x("f?"),cM:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
I.cmY=new B.af(3,0,15,0)
I.coR=new B.K(1,7,1,7)
I.dk4=new B.j(58116,"Lucide","lucide_icons_flutter",!1)
I.dCK=new B.c4(Ag.lG,24,null,null,null,null,null,null,null,null,null,null,null,AU.oS)
I.dE_=new B.c4(Aj.kD,24,null,null,null,null,null,null,null,null,null,null,null,A9.b4y)
I.aaU=x([B3.aa0,Ag.lG,Aj.kD,AX.FW],B.L("o<j>"))
I.bjy=new A.ef3()
I.dUM=x([I.bjy],B.L("o<eh<@>>"))
I.dWz=x([],y.r)
I.agF=new E.aMR(null,16,null)
I.e_J=x([I.agF,I.agF,I.agF],y.p)
I.cdh=new B.cx(C.x,C.b,C.j,C.k,null,C.c,null,12,I.e_J,null)
I.f0v=new E.bSD(I.cdh,null,!1,null)
I.fsQ=new A.cjf(0,"done")
I.fsT=new A.cjf(1,"move")
I.fsW=new A.cjf(2,"delete")})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pfY","obd",()=>{var w=E.o5L(),v=M.naS("packages/lucide_icons_flutter/Lucide")
v.RE($.a20().is("packages/lucide_icons_flutter/assets/lucide.ttf"))
return B.zu(B.a([w,v.rC()],B.L("o<bX<~>>")),y.H)})
x($,"pf7","oaq",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.nqn(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["+alulN6HPbrRG5U6+ivefSsQuYY="]=a.current})($__dart_deferred_initializers__);