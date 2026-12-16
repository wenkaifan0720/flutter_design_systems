((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ap,Aq,A2,Ar,As,G,At,Au,S,A3,Av,Aw,A4,Ax,Ay,A5,Y,Az,T,AA,AB,AC,A6,AD,A7,A8,AE,AF,AG,D,O,A={
nN1(d){var x,w,v,u,t=Q.we(d.a.c).a,s=t[3],r=t[1],q=t[0],p=t[2]
t=d.a.c.b.b
x=new D.e(t).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
t=new D.e(t).aW(s)
w=new D.e(d.a.c.b.b).mF(s)
v=r===0
u=v?null:new D.e(d.a.c.b.b).aW(Math.abs(r))
v=v?null:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche")
w=A.neK(u,r>0,v,x,t,w)
t=d.a.c.b.b
x=new D.e(t).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
t=new D.e(t).aW(q)
v=new D.e(d.a.c.b.b).mF(q)
return B.a([w,A.neK(null,!0,new D.e(d.a.c.b.b).pX(p),x,t,v)],y.d)},
ovo(d){var x,w,v,u=d.a.c.glk().length
A:{if(0===u){x=null
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpy(),u)
x=A.neK(null,!0,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,x,null)
break A}return x},
nMl(d,e,f){var x=null
return E.bfo(B.h(B.a([B.J(x,x,x,new E.Jl(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,x),!1,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),f],y.p),C.k,x,C.b,C.j,12,C.c),V.b3)},
nMJ(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wc(d.a.c),t=d.a.c,s=t.b.b,r=new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),q=new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v)
s=new D.e(s).gl9()
return A.nMl(d,r,E.nHN(u.b,60,0,u.a,q,Q.wd(t),s,u.c))},
nMn(d,e){var x,w,v,u,t=null,s="Estimate and actual time",r="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",q="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",p="Gesch\xe4tzte und tats\xe4chliche Zeit",o=d.a.c.b.b,n=new D.e(o).j(s,r,q,p)
o=new D.e(o).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.bz(x)
if(x==null)x=$.bx()
w=d.c
w.toString
w=E.bz(w)
if(w==null)w=$.bx()
w=B.d(o,t,t,t,t,t,t,t,t,t,x.c.d.u(w.a.x),t,t,t,t,t)
x=d.a.c
o=new D.e(x.b.b).j(s,r,q,p)
x=Q.wa(x)
v=d.a.c
u=new D.e(v.b.b).gl9()
v=Q.wb(v)
return A.nMl(d,n,B.h(B.a([w,E.nHU(new D.e(d.a.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.keI(d),e,o,v,x,u)],y.p),C.k,t,C.b,C.j,12,C.c))},
owN(d){var x=null
return B_.vG(B.J(x,x,x,B.tS(C.m,x,d.f,C.dZ,B.uK(),new A.l2w(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.l2x(d),y.H)},
owE(d){return new A.l1z(d)},
nNW(d){var x
d.e.fJ(V.ds)
x=d.a.c
new A.l1C().$1(x.c)
x.W()},
owK(d){var x=null,w=d.a.c.gjo(),v=T.fI(d.a.c.d,y.N),u=d.a.c.c.gne()&&J.hg(d.a.c.z.a[3]),t=d.a.c,s=t.b.b,r=B.d(new D.e(s).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
r=E.d17(B.a([E.x9(B4.v7,x,t.gdU(),x,x,new D.e(s).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.giB()],y.p),!1,x,r)
return A.d1X(d.lw(new A.l1Z(d,v,w,u)),x,!1,!0,r)},
owv(d){var x,w,v,u,t=y.N,s=A.nNV(d,T.fI(d.a.c.d,t)),r=T.fI(d.a.c.d,t).gaf(0)===0
t=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
x=B.a([],y.p)
for(w=0;w<3;++w){v=s[w]
u=r?null:v.b
x.push(new E.B0(v.a,u,v.c,v.e,!1,K.O7,null))}return E.nI6(x,new A.l0G(d,s,r),t)},
nNV(d,e){var x,w,v,u=null,t=B.aR(e,y.N),s=t.a!==0&&J.n8(d.a.c.z.a[3],new A.l0I(t)).cJ(0,new A.l0J()),r=d.a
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
return B.a([new E.Jm(x,new A.l0K(d,t,s),Y.pk,!1),new E.Jm(B.d(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.l0L(d,t,s),A3.C7,!1),new E.Jm(B.d(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.l0M(d,t,s),AB.TF,!0)],y.A)},
owH(d,e,f){return E.neH(!0,new A.l1H(f),A.nNV(d,e),f)},
bpt(d,e,f,g){var x=0,w=B.ar(y.H),v,u,t,s,r,q,p,o,n,m,l
var $async$bpt=B.as(function(h,i){if(h===1)return B.ao(i,w)
for(;;)switch(x){case 0:m=d.a.c.as
l=e.k(0,m==null?null:m.b.a)
if(l){x=3
break}else i=l
x=4
break
case 3:x=5
return B.ae(d.cH(),$async$bpt)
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
case 8:d.a.c.iO(e,!g)
x=7
break
case 9:u=d.a.c.oG(e)
m=d.gfi()
t=d.c
t.toString
m=$.aE.CW$.x.v(0,m.b)
if(m==null)m=t
t=d.a.c.b.b
E.n2Z(m,new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.l1K(d,u))
x=7
break
case 10:t=d.a.c.b.b
s=new D.e(t).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
t=new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen")
r=B.a([],y.a)
for(q=y.a2,p=0;p<3;++p){o=H.bh[p]
r.push(new E.Uc(new B.N(D.aW(o.b,d.a.c.b.b),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),o.a,A3.C7,q))}x=11
return B.ae(E.o3z(r,t,m,s,y.N),$async$bpt)
case 11:n=i
if(d.c!=null&&n!=null)d.a.c.ov(e,n)
x=7
break
case 7:case 1:return B.ap(v,w)}})
return B.aq($async$bpt,w)},
l0O(d){return A.owy(d)},
owy(d){var x=0,w=B.ar(y.H),v,u,t
var $async$l0O=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v={}
u=d.a.c
t=u.c
v.a=t.a
v.b=t.b
v.c=t.d
v.d=t.e
x=2
return B.ae(d.bfE(new A.l1s(v,d),new A.l1t(v,d),new D.e(u.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$l0O)
case 2:return B.ap(null,w)}})
return B.aq($async$l0O,w)},
owB(d){return new A.l1w(d)},
oEG(d){return new G.a5(new A.m2H(d),null)},
oAg(d){var x,w=null,v=d.a.c,u=new D.e(v.b.b).qf(v.Q)
v=d.a.c
x=new D.e(v.b.b).oY(v.Q,!0)
v=d.a.c.b.b
return F.C(B.a([A.nI9(A4.FZ,new A.lxI(d),48,new D.e(v).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),F.R(B.J(w,w,w,new B.a6(!0,new G.a5(new A.lxJ(d,u,x),w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),1),A.nI9(Ax.TE,new A.lxK(d),48,new D.e(v).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,w,C.b,C.j,6,w,w)},
oAf(d){var x=d.a.c,w=x.w
return d.aIe(new D.e(x.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),d.lw(new A.lxH(w,d)))},
oAc(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.Q,j=l.hq(k),i=J.kz(7,y.k)
for(x=0;x<7;++x)i[x]=B.U(B.an(k),B.av(k),B.aF(k)+x,0,0,0,0)
w=d.a.c.jb(k)
l=d.a.c
v=l.b.e
u=B0.vc(l)
l=d.c
l.toString
l=B.S(l,C.z)
l=l==null?m:l.gR()
t=(l==null?C.w:l).Z(1)
l=d.c
l.toString
l=E.bz(l)
s=(l==null?$.bx():l).a
l=d.c
l.toString
l=E.bz(l)
r=(l==null?$.bx():l).c
l=d.a.c.b.b
q=new D.e(l).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
p=new D.e(l).gn4()
o=E.nHM(m,q,m,u.b,m,new D.e(l).ps(w,v),160*C.i.G(t,1,1.6),u.a,p)
p=r.x
l=s.x
q=y.p
n=B.h(B.a([B.d(new D.e(d.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),m,m,m,m,m,m,m,m,m,p.u(l),m,m,m,m,m),B.d(new D.e(d.a.c.b.b).aW(v),m,m,m,m,m,m,m,m,m,r.c.u(s.w),m,m,m,m,m),B.d(new D.e(d.a.c.b.b).oU(w,v),m,m,m,m,m,m,m,m,m,p.u(l),m,m,m,m,m)],q),C.v,m,C.b,C.j,4,C.c)
l=B.a([],q)
if(t>1.4)C.d.D(l,B.a([B.Q(o,m,m),n],q))
else l.push(F.C(B.a([o,F.R(n,1)],q),C.h,m,C.b,C.j,18,m,m))
l.push(new G.a5(new A.lxk(d,i,j),m))
l.push(E.U4(B.d(new D.e(d.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),!1,A6.ek,m,A.nPk(d)))
return B.h(l,C.k,m,C.b,C.j,10,C.c)},
oAb(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1=a4.a.c,a2=a1.Q,a3=a1.ml(a2)
a1=a4.c
a1.toString
a1=B.S(a1,C.z)
a1=a1==null?a0:a1.gR()
x=(a1==null?C.w:a1).Z(1)>=1.6
if(a3.length===0)return E.bRZ(a0,A2.rb,a0,a0,B.d(new D.e(a4.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0))
a1=a4.a.c.pt(a2,a5)
w=y.p
v=B.a([],w)
for(u=a4.a.c.nj(a2),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a4.a.c.b.b).ni(r)
p=a4.a.c
o=p.b.b
n=o===H.ao?"\u060c ":" \xb7 "
p=new D.e(o).aW(p.hq(a2)[B.b5(r)-1])
o=B.a([],w)
for(m=C.d.gaO(a3),l=new B.mb(m,new A.lxi(r));l.B();){k=m.gF()
j=a4.a.c.b.b
i=k.a
h=D.aW(i[3],j)
j=new D.e(j).fN(i[5])
g=new D.e(a4.a.c.b.b).fN(i[1])
f=a4.a.c
e=f.b.b===H.ao?"\u060c ":" \xb7 "
f=f.c4(i[4])
d=x?"\n"+new D.e(a4.a.c.b.b).aW(i[1]-i[5]):""
i=x?a0:new B.N(new D.e(a4.a.c.b.b).aW(i[1]-i[5]),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
o.push(new E.LZ(new B.N(h,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),new B.N(j+"\u2013"+g+e+f+d,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),a0,i,a0,!1,!1,a0,a0,!1,a0,K.a1x,a0))}v.push(new E.a7x(r,new B.N(q+n+p,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),B.h(o,C.k,a0,C.b,C.j,0,C.c),!1,a0,a0))}return E.nHA(v,a1,B9.dF,!0,new A.lxj(a4,a2),y.k)},
lxl(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lxl=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=new B.al(null,y.cd)
x=2
return B.ae(d.bfE(new A.lxn(d,v),new A.lxo(d,v),new D.e(d.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lxl)
case 2:u=f
t=d.c
if(t!=null&&u===!0)E.n2Z(t,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)
return B.ap(null,w)}})
return B.aq($async$lxl,w)},
nPk(d){return new A.lxp(d)},
oAd(d){return new A.lxq(d)},
lxB(d){var x=0,w=B.ar(y.H),v,u
var $async$lxB=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=d.c
u.toString
x=2
return B.ae(E.crb(new A.lxE(d),u,!0,y.y),$async$lxB)
case 2:v=f
if(d.c!=null&&v===!0){u=d.a.c
u.f=!1
u.fd(H.bj)}return B.ap(null,w)}})
return B.aq($async$lxB,w)},
oAe(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="System",f="Standard",e="Fieldwork Studio",d="Weekly target",a0="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a1="Wochenziel",a2=a5.a.c.b,a3=a2.b,a4=new D.e(a3).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a3=new D.e(a3).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a2.a
w=B.a([],y.J)
for(v=y.D,u=0;u<3;++u){t=L.iw[u]
s=new D.e(a5.a.c.b.b)
w.push(new E.pS(t,[s.j(g,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",g),s.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),s.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][t.a],v))}a3=E.aMu(w,a3,new A.lxv(a2),x,y.h)
x=a5.a.c.b.b
w=new D.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
v=a2.d
if(v==null)v=0
s=y.db
x=B.a([new E.pS(0,new D.e(x).j(g,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",g),s)],y.Y)
for(r=[1,1.5,2],u=0;u<3;++u){q=r[u]
p=new D.e(a5.a.c.b.b)
o=p.dI(C.i.a2(q*100))
n=o+"%"
x.push(new E.pS(q,p.j(n,o+"\u066a",n,o+"\xa0%"),s))}x=E.aMu(x,w,new A.lxw(a2),v,y.i)
w=new D.e(a5.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
v=a2.b
s=B.a([],y.V)
for(r=y.K,u=0;u<4;++u){m=H.i7[u]
s.push(new E.pS(m,m.c,r))}w=E.aMu(s,w,new A.lxx(a2),v,y.X)
v=new D.e(a5.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte")
s=a5.c
s.toString
s=E.bz(s)
if(s==null)s=$.bx()
r=a5.a.c.b.b
p=y.Z
n=y.p
l=B.h(B.a([new A.a0o(a4,h),a3,x,w,E.aMu(B.a([new E.pS(X.xz,new D.e(r).j(f,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",f),p),new E.pS(A0.o7,new D.e(r).j("Comfortable","\u0645\u0631\u064a\u062d\u0629","\u3086\u3063\u305f\u308a","Komfortabel"),p),new E.pS(X.hY,new D.e(r).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),p)],y.Q),v,a5.a.d,s.e,y.by)],n),C.k,h,C.b,C.j,12,C.c)
s=a5.a.c
v=new D.e(s.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
s=B.d(s.cW("maya"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
p=a5.a.c
r=B.d(new D.e(p.b.b).j(e,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",e),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
s=E.DG(!1,h,E.nHC(h,p.cW("maya"),36),h,h,h,h,r,s,h)
r=B.d(new D.e(a5.a.c.b.b).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
r=B.a([s,E.DG(!0,h,B1.G2,A.oAd(a5),h,!1,h,h,r,h)],n)
s=a5.a.c.b.b
p=new D.e(s).j(d,a0,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a1)
w=new D.e(s).j(d,a0,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a1)
x=a2.e
w=E.nHO(55,new A.lxy(a2),new A.lxz(a5),w,(x/60-5)/55)
x=E.hug(new D.e(s).aW(x),0)
s=new D.e(a5.a.c.b.b).aW(300)
a3=new D.e(a5.a.c.b.b).aW(3600)
a4=a5.c
a4.toString
a4=E.bz(a4)
if(a4==null)a4=$.bx()
k=a5.c
k.toString
k=E.bz(k)
if(k==null)k=$.bx()
j=B.h(B.a([new A.a0o(p,h),E.bfo(F.C(B.a([w,F.R(new B.a6(!0,B.h(B.a([x,B.d(s+" \u2013 "+a3,h,h,h,h,h,h,h,h,h,a4.c.x.u(k.a.x),h,h,h,h,h)],n),C.v,h,C.b,C.j,6,C.c),h),1)],n),C.h,h,C.b,C.j,20,h,h),V.b3)],n),C.k,h,C.b,C.j,0,C.c)
k=a5.a.c.b.b
a4=new D.e(k).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
k=new D.e(k).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio.")
a3=a5.c
a3.toString
a3=E.bz(a3)
if(a3==null)a3=$.bx()
x=a5.c
x.toString
x=E.bz(x)
if(x==null)x=$.bx()
i=B.h(B.a([new A.a0o(a4,h),E.Jk(B.d(k,h,h,h,h,h,h,h,h,h,a3.c.d.u(x.a.at),h,h,h,h,h),h,h,!1)],n),C.k,h,C.b,C.j,0,C.c)
return a5.aIe(new D.e(a5.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),new G.a5(new A.lxA(l,new A.JB(v,r,16,h),j,i),h))},
nPQ(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
oCw(d){return d.aIf(new D.e(d.a.c.b.b).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),d.lw(new A.lMy(d)),B.a([E.x9(Ak.C5,null,d.gip(),null,null,new D.e(d.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new G.co(d.giB(),d.z)],y.p))},
oBh(d,e,f,g){var x=null,w=new A.lDU(d),v=new A.lDV()
return B.h(B.a([v.$2(new A.a0o(e.c,x),new A.a0o(f.c,x)),v.$3$level(B.iy(new G.co(w.$1(e),d.x),x,x,x),w.$1(f),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oBG(d,e){var x,w,v=null,u=d.c
u.toString
x=E.bz(u)
if(x==null)x=$.bx()
u=d.c
u.toString
w=B.aB(u,!0)
if(E.bz(u)==null)$.bx()
u=d.c
u.toString
if(E.bz(u)==null)$.bx()
return w.dJ(M.tV(v,v,x.a.gr4(),v,v,new A.lEP(x,e),v,v,!0,v,1,!1,new M.cg(1,650),v,v,v,1400,y.N))},
oC9(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj6()
v=B.aM(w).l("aU<1>")
u=B.aL(new B.aU(w,new A.lIj(j),v),v.l("b7.E"))
w=d.c
w.toString
w=E.bz(w)
t=(w==null?$.bx():w).a
w=d.c
w.toString
w=E.bz(w)
s=(w==null?$.bx():w).c
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gR()
q=(w==null?C.w:w).Z(1)
w=new A.lIi(d,j,s,x,t)
v=C.i.G(q,1,1.5)
p=d.a
p=B.d(x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
if(x)o=t.ch.cT()>0.4?t.j9(K.ez):t.j8(K.ev)
else o=t.at
n=y.p
o=F.C(B.a([new E.u2(x,l,8*v,AP.ny),new F.au(1,C.R,new E.Jl(p,o,1,AR.m7),l)],n),C.h,l,C.b,C.j,8,l,l)
v=d.a
if(k)k=w.$1(v.c.a.e.$0())
else{k=v.c.jw(C.eI)
k=O.lm(new A.lIk(w),d.a.c.a.e.$0(),k,y.k)}w=i==null?l:i.a
v=t.gyX()
if(x)p=t.ch.cT()>0.4?t.j9(K.ez):t.j8(K.ev)
else p=t.at
m=d.c
m.toString
m=M.bS(m)!==N.aa?C.ac:C.fR
p=B.a([M.fn(new A.lIl(x,d,i,s),l,C.dt,m,new G.aw(w,y.cb),l,new B.k1(v,p),y.d1)],n)
if(x)p.push(B.d(d.a.c.c4(i.d)+A.nPQ(d)+new D.e(d.a.c.b.b).on(j.a),l,l,l,l,l,l,l,l,l,s.f.u(t.gyX()),l,l,l,l,l))
else{if(r!=null){w=r.a
w=w[1]===H.lc&&w[3]==="maya"}else w=!1
if(w){w=d.a.c
p.push(B.d(new D.e(w.b.b).l3(r,w.cW(r.a[3])),l,l,l,l,l,l,l,l,l,s.f.u(t.ax),l,l,l,l,l))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.f.u(t.gyX()),l,l,l,l,l))}return new G.co(E.bfo(new G.a5(new A.lIm(x,d,q,u,new A.lIn(x,d,q,u),E.Jk(B.h(B.a([o,k,B.h(p,C.k,l,C.b,C.j,2,C.c)],n),C.k,l,C.cU,C.j,8,C.c),AO.lb,AD.Si,x)),l),Z.aX),L.iL)},
oB9(d){var x,w,v,u=d.c
u.toString
u=E.bz(u)
if(u==null)u=$.bx()
x=d.c
x.toString
x=E.bz(x)
if(x==null)x=$.bx()
w=$.dl()
v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0)
return E.bfo(new G.a5(new A.lDS(d,d.a.c.jb(v),d.a.c.hq(v),new A.lDT(x.c,u.a,d)),null),Z.aX)},
oBm(d,e){var x,w,v,u,t=null,s=d.c
s.toString
s=E.bz(s)
if(s==null)s=$.bx()
x=d.a.c
w=x.z.a[4]
w=w==null?t:w.b
v=e.a
u=w===v
x=B.a([D.aW(e.b,x.b.b),x.c4(e.d)],y.s)
if(u)x.push(new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"))
return M.bA(t,!1,new A.lEa(e,s.a,d,u),e.y,t,!0,t,!0,t,t,!1,new G.aw("plan-"+v,y.O),!0,C.r,!1,t,t,t,new A.lEb(d,e),t,N.el,!1,t,C.d.aC(x,", "),t,t,t,t)},
nPE(d,e,f,g,h,i,j){var x,w,v,u,t,s=null,r=d.c
r.toString
r=E.bz(r)
x=(r==null?$.bx():r).a
r=d.c
r.toString
r=E.bz(r)
w=(r==null?$.bx():r).c
r=e?20:0
v=f?s:0
if(f)u=e?0:20
else u=s
t=y.p
return B.J(s,s,s,new B.ac(C.N,s,C.a0,C.m,B.a([new B.dk(23,r,s,v,2,u,new B.aA(x.ay,!0,s,s),s),new B.n(Aq.nh,F.C(B.a([new B.u(24,20,B.Q(new E.u2(!1,s,9,new G.aw(g,y.O)),s,s),s),F.R(B.h(B.a([B.d(i,s,s,s,s,s,s,s,s,s,w.x.d5(As.a5),s,s,s,s,s),B.d(j,s,s,s,s,s,s,s,s,s,w.e.u(x.at),s,s,s,s,s),B.d(h,s,s,s,s,s,s,s,s,s,w.f,s,s,s,s,s)],t),C.k,s,C.b,C.j,2,C.c),1)],t),C.v,s,C.b,C.j,12,s,s),s)],t),s),!0,s,s,s,s,s,!0,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,i+", "+j+", "+h,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)},
mY0(d){var x=0,w=B.ar(y.l),v
var $async$mY0=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae($.o9N(),$async$mY0)
case 3:v=new A.bQR(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mY0,w)},
nj8(d){return AF.zF(new A.mbk(d),C.ac,null,C.ac,y.H)},
ci9:function ci9(d,e,f){this.c=d
this.d=e
this.a=f},
cie:function cie(){var _=this
_.e=_.d=$
_.c=_.a=null},
l2C:function l2C(d){this.a=d},
l2D:function l2D(d){this.a=d},
l2I:function l2I(d){this.a=d},
l2J:function l2J(d){this.a=d},
l3s:function l3s(d,e){this.a=d
this.b=e},
l3p:function l3p(d,e,f){this.a=d
this.b=e
this.c=f},
l2R:function l2R(d){this.a=d},
l2O:function l2O(d){this.a=d},
l2P:function l2P(d,e){this.a=d
this.b=e},
l2Q:function l2Q(d,e){this.a=d
this.b=e},
l30:function l30(d,e){this.a=d
this.b=e},
l3b:function l3b(d,e){this.a=d
this.b=e},
l3j:function l3j(d,e){this.a=d
this.b=e},
l3k:function l3k(d,e){this.a=d
this.b=e},
l3l:function l3l(d,e){this.a=d
this.b=e},
l3m:function l3m(d,e){this.a=d
this.b=e},
l3n:function l3n(d,e){this.a=d
this.b=e},
l3o:function l3o(d){this.a=d},
bXf:function bXf(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
ihK:function ihK(d,e){this.a=d
this.b=e},
ihJ:function ihJ(d,e){this.a=d
this.b=e},
ihI:function ihI(d,e,f){this.a=d
this.b=e
this.c=f},
ihF:function ihF(d,e){this.a=d
this.b=e},
ihE:function ihE(d,e){this.a=d
this.b=e},
ihG:function ihG(d){this.a=d},
ihH:function ihH(d,e){this.a=d
this.b=e},
dRz:function dRz(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
keI:function keI(d){this.a=d},
ci5:function ci5(d,e){this.a=d
this.b=e},
l2x:function l2x(d){this.a=d},
l2w:function l2w(d){this.a=d},
l2t:function l2t(d){this.a=d},
l2q:function l2q(d){this.a=d},
l2n:function l2n(d){this.a=d},
l2g:function l2g(d){this.a=d},
l2f:function l2f(d,e){this.a=d
this.b=e},
l29:function l29(){},
l28:function l28(d,e){this.a=d
this.b=e},
l25:function l25(d,e){this.a=d
this.b=e},
l2a:function l2a(d){this.a=d},
l1z:function l1z(d){this.a=d},
l1C:function l1C(){},
l1Z:function l1Z(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
l1Q:function l1Q(d){this.a=d},
l1M:function l1M(d){this.a=d},
l1R:function l1R(d){this.a=d},
l1S:function l1S(d,e){this.a=d
this.b=e},
l1L:function l1L(d,e){this.a=d
this.b=e},
l0G:function l0G(d,e,f){this.a=d
this.b=e
this.c=f},
l0F:function l0F(d,e){this.a=d
this.b=e},
l0I:function l0I(d){this.a=d},
l0J:function l0J(){},
l0K:function l0K(d,e,f){this.a=d
this.b=e
this.c=f},
l0L:function l0L(d,e,f){this.a=d
this.b=e
this.c=f},
l0M:function l0M(d,e,f){this.a=d
this.b=e
this.c=f},
l1H:function l1H(d){this.a=d},
l1K:function l1K(d,e){this.a=d
this.b=e},
l1w:function l1w(d){this.a=d},
l1t:function l1t(d,e){this.a=d
this.b=e},
l1n:function l1n(d,e){this.a=d
this.b=e},
l1c:function l1c(d,e){this.a=d
this.b=e},
l14:function l14(d,e){this.a=d
this.b=e},
l1d:function l1d(d,e){this.a=d
this.b=e},
l10:function l10(d,e){this.a=d
this.b=e},
l1e:function l1e(d,e){this.a=d
this.b=e},
l1_:function l1_(d,e){this.a=d
this.b=e},
l1f:function l1f(d,e){this.a=d
this.b=e},
l0Z:function l0Z(d,e){this.a=d
this.b=e},
l1s:function l1s(d,e){this.a=d
this.b=e},
l1o:function l1o(d,e){this.a=d
this.b=e},
l1p:function l1p(d,e,f){this.a=d
this.b=e
this.c=f},
l1g:function l1g(d){this.a=d},
c3T:function c3T(d,e,f){this.c=d
this.d=e
this.a=f},
jge:function jge(d){this.a=d},
jgd:function jgd(d,e,f){this.a=d
this.b=e
this.c=f},
m2H:function m2H(d){this.a=d},
lxI:function lxI(d){this.a=d},
lxJ:function lxJ(d,e,f){this.a=d
this.b=e
this.c=f},
lxK:function lxK(d){this.a=d},
lxH:function lxH(d,e){this.a=d
this.b=e},
lxG:function lxG(d,e){this.a=d
this.b=e},
lxF:function lxF(d){this.a=d},
lxk:function lxk(d,e,f){this.a=d
this.b=e
this.c=f},
lxj:function lxj(d,e){this.a=d
this.b=e},
lxi:function lxi(d){this.a=d},
lxp:function lxp(d){this.a=d},
lxo:function lxo(d,e){this.a=d
this.b=e},
lxn:function lxn(d,e){this.a=d
this.b=e},
lxm:function lxm(d,e){this.a=d
this.b=e},
lxq:function lxq(d){this.a=d},
lxE:function lxE(d){this.a=d},
lxC:function lxC(d){this.a=d},
lxD:function lxD(d){this.a=d},
lxv:function lxv(d){this.a=d},
lxu:function lxu(d,e){this.a=d
this.b=e},
lxw:function lxw(d){this.a=d},
lxt:function lxt(d,e){this.a=d
this.b=e},
lxx:function lxx(d){this.a=d},
lxs:function lxs(d,e){this.a=d
this.b=e},
lxz:function lxz(d){this.a=d},
lxy:function lxy(d){this.a=d},
lxr:function lxr(d,e){this.a=d
this.b=e},
lxA:function lxA(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aWn:function aWn(d,e){this.c=d
this.a=e},
cj_:function cj_(){this.d=$
this.c=this.a=null},
lyi:function lyi(d){this.a=d},
ly7:function ly7(d){this.a=d},
ly0:function ly0(d,e){this.a=d
this.b=e},
ly8:function ly8(d){this.a=d},
ly_:function ly_(d,e){this.a=d
this.b=e},
ly9:function ly9(d){this.a=d},
lxZ:function lxZ(d,e){this.a=d
this.b=e},
dqf:function dqf(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
iuC:function iuC(){},
iuD:function iuD(){},
iuB:function iuB(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iuy:function iuy(d,e){this.a=d
this.b=e},
iuz:function iuz(d,e){this.a=d
this.b=e},
iuA:function iuA(d,e){this.a=d
this.b=e},
lMy:function lMy(d){this.a=d},
lLL:function lLL(d){this.a=d},
lKa:function lKa(){},
lKb:function lKb(d){this.a=d},
lKc:function lKc(d){this.a=d},
lKn:function lKn(d,e){this.a=d
this.b=e},
lKy:function lKy(d,e){this.a=d
this.b=e},
lMb:function lMb(){},
lDU:function lDU(d){this.a=d},
lDV:function lDV(){},
lEP:function lEP(d,e){this.a=d
this.b=e},
lIj:function lIj(d){this.a=d},
lIn:function lIn(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lIu:function lIu(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lIo:function lIo(d){this.a=d},
lIt:function lIt(d){this.a=d},
lIq:function lIq(d){this.a=d},
lIp:function lIp(d){this.a=d},
lIr:function lIr(d){this.a=d},
lIs:function lIs(){},
lIi:function lIi(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lIk:function lIk(d){this.a=d},
lIl:function lIl(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lIm:function lIm(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lDT:function lDT(d,e,f){this.a=d
this.b=e
this.c=f},
lDS:function lDS(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lEb:function lEb(d,e){this.a=d
this.b=e},
lEa:function lEa(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eog:function eog(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lU1:function lU1(){},
br1:function br1(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lZG:function lZG(){},
lYs:function lYs(d,e,f){this.a=d
this.b=e
this.c=f},
lYr:function lYr(d,e){this.a=d
this.b=e},
lYt:function lYt(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lYp:function lYp(d,e){this.a=d
this.b=e},
lYq:function lYq(d){this.a=d},
lZl:function lZl(d){this.a=d},
lYu:function lYu(d){this.a=d},
lYv:function lYv(d){this.a=d},
lYw:function lYw(d){this.a=d},
m_i:function m_i(d){this.a=d},
lZY:function lZY(d,e){this.a=d
this.b=e},
lZZ:function lZZ(d){this.a=d},
lXX:function lXX(d){this.a=d},
lWN:function lWN(d){this.a=d},
lX_:function lX_(d){this.a=d},
lWO:function lWO(d){this.a=d},
lWP:function lWP(d){this.a=d},
lXa:function lXa(d){this.a=d},
a0o:function a0o(d,e){this.c=d
this.a=e},
ioK:function ioK(d){this.a=d},
JB:function JB(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
bQR:function bQR(d,e){this.c=d
this.a=e},
eds:function eds(d){var _=this
_.d=$
_.e=!1
_.f=d
_.c=_.a=null},
kOf:function kOf(d){this.a=d},
kOg:function kOg(d,e){this.a=d
this.b=e},
kOe:function kOe(d,e){this.a=d
this.b=e},
kOd:function kOd(d,e,f){this.a=d
this.b=e
this.c=f},
kOh:function kOh(d,e){this.a=d
this.b=e},
kOb:function kOb(d){this.a=d},
kOc:function kOc(d){this.a=d},
kOa:function kOa(d,e){this.a=d
this.b=e},
kO9:function kO9(d){this.a=d},
kO8:function kO8(d){this.a=d},
mbk:function mbk(d){this.a=d},
cld:function cld(d,e,f){this.c=d
this.d=e
this.a=f},
eej:function eej(){},
kR0:function kR0(d){this.a=d},
edt:function edt(d){this.a=d},
d1X(d,e,f,g,h){return new E.Ua(d,h,e,g,f,null)},
d1o:function d1o(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h},
nI9(d,e,f,g){return new A.d2e(d,g,e,f,null)},
d2e:function d2e(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.f=f
_.x=g
_.a=h},
hvn:function hvn(d,e,f){this.a=d
this.b=e
this.c=f},
neK(d,e,f,g,h,i){return new E.a_T(g,h,i,d,e,null,f,null)}},I,E,K,AH,AI,AJ,L,AK,AL,A9,AM,Aa,H,Z,AN,Ab,Ac,Q,Ad,U,AO,AP,AQ,AR,Ae,Af,AS,M,R,P,AT,Ag,A_,AU,Ah,AV,Ai,AW,AX,AY,N,F,V,AZ,B_,B0,B1,W,B2,B3,Aj,B4,Ak,Al,Am,B5,B6,B7,A0,B8,B9,A1,Ba,Bb,Bc,X,An,Ao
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
AC=c[1025]
A6=c[419]
AD=c[1105]
A7=c[1095]
A8=c[1113]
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
AJ=c[306]
L=c[989]
AK=c[279]
AL=c[257]
A9=c[390]
AM=c[221]
Aa=c[331]
H=c[986]
Z=c[517]
AN=c[314]
Ab=c[352]
Ac=c[456]
Q=c[220]
Ad=c[992]
U=c[210]
AO=c[1021]
AP=c[1018]
AQ=c[355]
AR=c[1019]
Ae=c[1020]
Af=c[1003]
AS=c[749]
M=c[347]
R=c[330]
P=c[372]
AT=c[995]
Ag=c[1048]
A_=c[384]
AU=c[1042]
Ah=c[254]
AV=c[441]
Ai=c[563]
AW=c[308]
AX=c[1002]
AY=c[209]
N=c[364]
F=c[359]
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
A.ci9.prototype={
p(){return new A.cie()}}
A.cie.prototype={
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
ciA(){var x=this,w=null,v=x.a
if(v.c.a.c.jG(v.d).length===0)return E.bRZ(w,Aw.x9,w,w,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.qI(v.c.a.c,v.d,new A.l2C(x),new A.l2D(x),L.lt,w)},
b5S(){return new AY.t6(new A.l2I(this),new A.l2J(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cH(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.l3s(this,d),null,this.a.c.a.c,null)}}
A.bXf.prototype={
h(d){var x=this,w=null,v=x.d,u=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),t=x.c,s=x.e,r=B.d(t.fN(s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return E.DG(!1,w,A2.rb,new A.ihK(x,d),v+", "+t.fN(s),w,w,r,u,w)}}
A.dRz.prototype={
h(d){var x,w,v,u=null,t=this.c,s=t.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),r=B.a([],y._)
for(x=y.cy,w=0;w<3;++w){v=L.j3[w]
r.push(new E.Ub(v,new B.N([t.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),t.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),t.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][v.a],u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x))}return E.nHW(!0,this.e,r,s,this.d,y.W)}}
A.ci5.prototype={
aa(){return"_TaskAction."+this.b}}
A.c3T.prototype={
h(d){return new G.a5(new A.jge(this),null)}}
A.aWn.prototype={
p(){return new A.cj_()}}
A.cj_.prototype={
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
h(d){return new B.bv(new A.lyi(this),null,this.gc_(),null)}}
A.dqf.prototype={
h(d){var x,w=E.bz(d)
if(w==null)w=$.bx()
x=w.a
x=x.ch.cT()>0.4?x.j9(K.ez):x.j8(K.ev)
return AN.i7(E.Jk(new G.a5(new A.iuB(this,w.c.x.u(x),C.q.cs(C.d.aM(this.e,480,new A.iuC())+479,480)*480,new A.iuD()),null),null,Am.z_,!0),1.3,0)}}
A.eog.prototype={
h(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=E.bz(a5)
if(a4==null)a4=$.bx()
x=$.dl()
w=B.U(B.an(x),B.av(x),B.aF(x)+(1-B.b5(x)),0,0,0,0)
x=this.d
v=C.q.cs(C.d.aM(x,480,new A.lU1())+479,480)*480
u=this.c
t=u.aW(v)
s=a4.c.x
r=a4.a
q=r.ch
p=y.p
t=F.C(B.a([B.d(t,a3,a3,a3,a3,a3,a3,a3,a3,a3,s.u(q.cT()>0.4?r.j9(K.ez):r.j8(K.ev)),a3,a3,a3,a3,a3),F.R(new B.aA(r.gyX().C(0.3),!0,Ai.m3,a3),1)],p),C.cl,a3,C.b,C.j,6,a3,a3)
o=B.a([],p)
for(x=G.a_(x,0,y.q),n=J.O(x.a),x=x.b,m=new G.a0(n,x),l=y.O,k=this.e,j=r.p4,i=u.a===H.ao,h=j==null;m.B();){g=m.c
g=g>=0?new B.v(x+g,n.gF()):B.M(B.Z())
f=g.a
e=g.b
g=B.U(B.an(w),B.av(w),B.aF(w)+f,0,0,0,0)
g=u.gcr()[B.b5(g)-1]
d=u.aW(e)
a0=""+f
a1="today-day-slot-"+a0
if(e===0){if(h)a2=q.cT()>0.4?r.j9(K.op):r.j8(At.nG)
else a2=j
a1=new B.u(16,2,new B.aA(a2.C(0.7),!0,a3,a3),new G.aw(a1,l))}else a1=new E.bRN(e/v,12,1,C.x,16,a3,new G.aw(a1,l))
if(k){a2=B.U(B.an(w),B.av(w),B.aF(w)+f,0,0,0,0)
a2=(i?H.cd[B.b5(a2)-1]:u.gcr()[B.b5(a2)-1])[0]}else{a2=B.U(B.an(w),B.av(w),B.aF(w)+f,0,0,0,0)
a2=i?H.cd[B.b5(a2)-1]:u.gcr()[B.b5(a2)-1]}a0=B.h(B.a([new F.bn(1,C.a8,new B.a7(Ay.be,a3,a3,a1,a3),a3),new B.N(a2,a3,s.u(q.cT()>0.4?r.j9(K.ez):r.j8(K.ev)),a3,a3,a3,a3,a3,a3,a3,1,a3,a3,a3,a3,a3,new G.aw("today-day-label-"+a0,l))],p),C.h,a3,C.b,C.j,4,C.c)
o.push(new F.bn(1,C.a8,new B.dh(new B.fZ(a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,g+", "+d,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.o,a3,a3,a3,a3),!1,!1,a3,!0,!1,a0,a3),a3))}return E.Jk(B.h(B.a([t,F.R(F.C(o,C.k,a3,C.b,C.j,0,a3,a3),1)],p),C.k,a3,C.b,C.j,0,C.c),L.iM,AG.axb,!0)}}
A.br1.prototype={
gfi(){var x=this.d
return x===$?this.d=AI.zI(new A.lZG()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.S()},
bfE(d,e,f,g){var x,w=this.c
w.toString
w=B.a2(w,C.ab,y.w).w
x=this.c
if(w.a.a<600){x.toString
w=E.nmt(new A.lYs(e,d,g),x,f,g)}else{x.toString
w=E.crb(new A.lYt(this,d,f,e,g),x,!1,g)}return w},
ON(d){var x=B.aZ()===C.bW||B.aZ()===C.b2,w=this.c
w.toString
return AK.id(w,new B.cG(d,!x,!1,!1,x,C.aO),!1)},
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
return B.ae(E.crb(new A.lZl(r),p,!0,y.y),$async$cH)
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
bv(d){return this.bm1(d)},
bm1(d){var x=0,w=B.ar(y.H),v,u=this,t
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
dt(d){return this.cGs(d)},
cGs(d){var x=0,w=B.ar(y.H),v=this,u,t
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
hl(){var x,w=this,v=w.a.c
if(v.f){v=v.as
v=(v==null?null:v.ghS())===!0&&w.a.c.jz()}else v=!1
if(v){AM.wp()
v=w.gfi()
x=w.c
x.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=x
E.n2Z(v,new D.e(w.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
eb(){var x=0,w=B.ar(y.H),v=this,u
var $async$eb=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(H.bj),$async$eb)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fd(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$eb,w)},
i5(){var x=0,w=B.ar(y.H),v,u=this,t,s
var $async$i5=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:s=u.a.c
if(!s.f||u.r||s.CW!=null){x=1
break}s=u.c
s.toString
x=3
return B.ae(E.crb(new A.m_i(u),s,!1,y.ch),$async$i5)
case 3:t=e
if(u.c!=null)if(t!=null)t.b.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$i5,w)},
giB(){var x=this.a.c.b.b,w=new D.e(x).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
x=x===H.ao?"\u060c ":" \xb7 "
return E.x9(Al.k3,null,this.gkT(),null,null,w+x+this.ON(C.f8))},
lw(d){var x,w,v=null,u=this.a.c
switch(u.y.a){case 1:u=d.$0()
break
case 2:u=u.b.b
x=B.d(new D.e(u).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=B.d(new D.e(u).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=this.c
w.toString
w=B.d(M.T(w).ghP(),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=new A.d1o(x,u,this.a.c.gdU(),w,v)
u=w
break
case 0:u=B.J(v,v,v,I.f_H,!0,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,new D.e(u.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen"),v,v,!0,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)
break
default:u=v}return u},
h(d){return new B.bv(new A.lXX(this),null,this.a.c,null)},
aIf(d,e,f){var x,w=null,v=B.d(d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
v=E.d17(f==null?B.a([this.giB()],y.p):f,!1,w,v)
x=this.c
x.toString
x=B.a2(x,C.ab,y.w).w.a.a
if(x>=1024)x=32
else x=x>=600?24:12
return A.d1X(new B.a7(C.N,w,1,new B.t(new B.D(0,1200,0,1/0),new B.n(new B.K(x,24,x,24),e,w),w),w),w,!0,!0,v)},
aIe(d,e){return this.aIf(d,e,null)}}
A.a0o.prototype={
h(d){return new G.a5(new A.ioK(this),null)}}
A.JB.prototype={
h(d){return B.h(B.a([new A.a0o(this.c,null),E.nHP(this.d,this.e,null)],y.p),C.k,null,C.b,C.j,0,C.c)}}
A.bQR.prototype={
p(){return new A.eds(new B.al(null,y.t))}}
A.eds.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oF()
w=O.uy(x,v.a.c,$.o9_())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bv(new A.kOf(this),null,this.gfw().b,null)}}
A.cld.prototype={
p(){var x=null,w=y.z
return new A.br1(new F.cC(V.bv,$.a4()),new B.al(x,y.bs),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.eej.prototype={
n5(d){return C.d.cg(L.i8,new A.kR0(d))},
ir(d){return this.cDX(d)},
cDX(d){var x=0,w=B.ar(y.cr),v
var $async$ir=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.gfs()==="en"?K.ajt:new A.edt(new D.e(B8.hot(d.gfs())))
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$ir,w)},
mQ(d){return!1}}
A.edt.prototype={
a2S(d){return this.a.oi(d)}}
A.d1o.prototype={
h(d){var x,w=this,v=null,u=E.bz(d)
if(u==null)u=$.bx()
x=B.a([E.nHY(w.r,w.e,w.f,w.d)],y.p)
return E.n6(d,B.Q(new B.t(AH.jl,new B.n(A9.d3,B.h(x,C.k,v,C.b,C.f,0,C.c),v),v),v,v),u.at.bP,v)}}
A.d2e.prototype={
h(d){var x=E.bz(d)
if(x==null)x=$.bx()
return E.n6(d,this.bDo(d),x.at.U,null)},
bDo(d){var x=null,w=E.bz(d)
if(w==null)w=$.bx()
return M.bA(x,!1,new A.hvn(this,w.a,w),x,x,!0,x,!1,x,x,!1,x,!0,C.r,!1,x,x,x,this.f,x,N.ad,!1,x,this.e,x,x,x,x)}}
var z=a.updateTypes(["A(ha)","U5(c)","~(k0)","bX<~>()","hu(c)","fg(c)","bfj(c,~(),A)","a5()","bfl(c,W<x>)","ka<l>(c,D)","a_R<~>(b(c))","Ua(c)","b8(c,cC,~()?)","k9<a8?>(c,b?)","~(en)","aMs(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j5))","~(el)","~(ek)","hu(c,D)","U5(c,~(~()))","aWn(c)","~(Ug)","~(eS)","~(ef)","JB(c,iF<aX>)","b(JB)","Ck(c,jR)","bB(c,Y<V>,b?)","Pz(c,e0)","DH(c,bV,Y<V>)","LZ(c,Y<V>,b?)","~()","a7D(b)","a5(c,b?)","~(He)","E0(c,dU,hL)","bfn(c,hH)","aMp(c,b?)","~(r8)","wg(dB)","ho(c,b?)","~(bV)"])
A.l2C.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c.c
v.toString
v=E.bz(v)
if(v==null)v=$.bx()
w=w.a.c.c
w.toString
w=E.bz(w)
if(w==null)w=$.bx()
return B.d(e,x,x,x,x,x,x,x,x,x,v.c.x.u(w.a.x),C.a1,x,x,x,x)},
$S:59}
A.l2D.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
v=v.cW(x)
w=t[0]
return E.d1J(null,x==="maya",e.c,v,t[3],u,w)},
$S:z+15}
A.l2I.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.l2J.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.R(E.PA(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,S.pF,x),1),E.x9(AC.qc,x,f,x,x,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,10,x,x)},
$S:z+12}
A.l3s.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.l3p(x,v,this.b),null,v,null)},
$S:11}
A.l3p.prototype={
$2(a9,b0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Estimate (minutes)",g="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",f="\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e="Sch\xe4tzung (Minuten)",d=this.a,a0=this.b,a1=d.a.c.a.c.jG(a0.b.a),a2=d.a.c.a.c.x===H.h7,a3=B.a2(this.c,C.ab,y.w).w.a.a>=600,a4=a0.b,a5=a0.c?a0.jl(new D.e(d.a.c.a.c.b.b)):C.dE,a6=d.a.c,a7=a6.a.c.b.b,a8=B.d(new D.e(a7).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
a8=E.d17(C.aC,!1,E.x9(A4.FZ,i,d.giv(),i,i,new D.e(a7).j("Back","\u0631\u062c\u0648\u0639","\u623b\u308b","Zur\xfcck")),a8)
if(a2)a6=a3?i:d.b5S()
else{a6=a6.ON(C.cT)
a7=B.d(new D.e(d.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
a6=E.nI7(E.U4(a7,!1,Y.pk,i,a0.ghS()?d.a.c.gi9():i),a6)}a7=d.a.c.a.c
x=a7.x
a7=a7.b.b
w=y.p
a7=B.a([E.neM(new A.l2O(d),x.a,B.a([B.d(new D.e(a7).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),B.d(new D.e(a7).pH(a1.length),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)],w))],w)
if(a2){a0=B.a([d.ciA()],w)
if(a3)a0.push(d.b5S())
C.d.D(a7,a0)}else{x=E.hug(a4.a,0)
v=new D.e(d.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
v=E.PA(i,!1,d.gec(),!0,i,a5.v(0,"title"),i,i,i,i,i,i,i,v,1,i,!1,new A.l2P(d,a0),i,i,i,i,i,i,S.pF,i)
u=new D.e(d.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
u=E.PA(i,!1,d.giP(),!0,i,i,i,i,i,i,i,i,i,u,5,3,!1,new A.l2Q(d,a0),i,i,i,i,i,i,S.pF,i)
t=new D.e(d.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
s=y.s
r=B.a([],s)
for(q=0;q<3;++q)r.push(H.bh[q].a)
p=d.a.c.a.c
o=y.N
r=E.neF(i,a5.v(0,"project"),i,p.gkX(),t,new A.l30(a0,a4),r,!0,a4.d,o)
t=d.a.c.a.c.b.b
p=new D.e(t).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=new D.e(t).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=new D.e(t).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder")
s=B.a([],s)
for(q=0;q<5;++q)s.push(H.bT[q].a)
m=d.a.c.a.c
o=E.neF(t,a5.v(0,"assignee"),n,m.gkU(),p,new A.l3b(a0,a4),s,!0,a4.e,o)
s=new D.e(d.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.U(2020,1,1,0,0,0,0)
m=B.U(2040,12,31,0,0,0,0)
m=E.nHI($.dl(),a5.v(0,"due"),p,s,m,a0.gqF(),a4.f)
s=new D.e(d.a.c.a.c.b.b).j(h,g,f,e)
p=a5.v(0,"estimate")
n=C.q.G(a4.r,5,480)
t=d.a.c.a.c.b.b
l=new D.e(t).j(h,g,f,e)
t=new D.e(t).I7(new D.e(t).j(h,g,f,e),!1)
k=d.a.c.a.c.b.b
s=E.bRC(new B.a7(C.F,i,i,E.nHZ(t,new D.e(k).I7(new D.e(k).j(h,g,f,e),!0),480,5,new A.l3j(a0,a4),l,5,n),i),!0,p,i,!1,s,!1)
p=d.a.c.a.c.b.b
n=E.bRC(new A.dRz(new D.e(p),a4.w,new A.l3k(a0,a4),i),!0,i,i,!1,new D.e(p).j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),!1)
p=new D.e(p).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
l=B.a([],w)
for(t=a4.x.a,q=0;q<3;++q){j=H.hP[q]
k=new D.e(d.a.c.a.c.b.b)
l.push(new E.bRr(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][j.a],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),t.k(0,j),new A.l3l(a0,j),i))}t=E.bRC(AW.i3(l,V.av,8,8),!0,i,i,!1,p,!1)
p=d.a.c.a.c.b.b
l=a4.z
p=B.a([E.nHD(!1,B.d(new D.e(p).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),!1,new A.l3m(a0,a4),a4.y),K.Au,new E.LZ(B.d(new D.e(p).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,i,i,i,!1,!1,i,i,l,new A.l3n(a0,a4),K.b5U,i)],w)
if(l){l=d.a.c.a.c.b.b
p.push(new A.bXf(new D.e(l),new D.e(l).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a4.Q,new A.l3o(a0),i))}C.d.D(a7,B.a([new B.a7(C.F,i,i,x,i),v,u,r,o,m,s,n,t,E.Jk(B.h(p,C.k,i,C.b,C.j,5,C.c),i,Am.z_,!1)],w))}return F.pL(!1,A.d1X(B.h(a7,C.k,i,C.b,C.j,14,C.c),a6,!1,!0,a8),new A.l2R(d),y.cM)},
$S:z+13}
A.l2R.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.l2O.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B7.ln[d]
x.W()
return null},
$S:2}
A.l2P.prototype={
$1(d){return this.b.oS(d,this.a.a.c.a.c.b.b)},
$S:1}
A.l2Q.prototype={
$1(d){return this.b.oO(d,this.a.a.c.a.c.b.b)},
$S:1}
A.l30.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.l3b.prototype={
$1(d){var x=this.a
x.b=this.b.ox(d)
x.W()
return null},
$S:1}
A.l3j.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:2}
A.l3k.prototype={
$1(d){var x=this.a
x.b=this.b.oB(d)
x.W()
return null},
$S:z+14}
A.l3l.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.l3m.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d)
x.W()
return null},
$S:3}
A.l3n.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.l3o.prototype={
$1(d){var x=this.a
x.b=x.b.oD(d)
x.W()
return null},
$S:2}
A.ihK.prototype={
$0(){return this.bld()},
bld(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.e
t.a=new E.Ug(C.q.cs(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.ae(E.crb(new A.ihJ(t,s),r,!1,y.q),$async$$0)
case 2:u=e
if(r.e!=null&&u!=null)s.f.$1(u)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.ihJ.prototype={
$1(d){return new Ah.fg(new A.ihI(this.a,this.b,d),null)},
$S:z+5}
A.ihI.prototype={
$2(d,e){var x,w=null,v=this.b,u=v.d,t=B.d(u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),s=this.a
u=B.Q(E.nI5(1,new A.ihF(s,e),u,s.a),w,w)
v=v.c
x=this.c
return E.bfh(B.a([E.bfb(B.d(v.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,new A.ihG(x)),E.U4(B.d(v.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),!1,w,w,new A.ihH(s,x))],y.p),u,t)},
$S:z+19}
A.ihF.prototype={
$1(d){return this.b.$1(new A.ihE(this.a,d))},
$S:z+21}
A.ihE.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ihG.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.ihH.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x.a*60+x.b)
return null},
$S:0}
A.keI.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d))},
$S:4}
A.l2x.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iS()},
$S:96}
A.l2w.prototype={
$1(d){return A.nj8(new A.l2t(this.a))},
$S:103}
A.l2t.prototype={
$1(d){var x=this.a
return new B.bv(new A.l2q(x),null,x.a.c,null)},
$S:136}
A.l2q.prototype={
$2(d,e){return new G.a5(new A.l2n(this.a),null)},
$S:z+33}
A.l2n.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vX(new A.l28(w,x),new A.l29(),new A.l2a(w),new A.l2f(w,x),454,new A.l2g(w),v,null,y.N)},
$S:z+9}
A.l2g.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:63}
A.l2f.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.owK(x),this.b)},
$S:7}
A.l29.prototype={
$1(d){return E.neI(d,null,y.H)},
$S:z+10}
A.l28.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new G.a5(new A.l25(e,x),null),this.b)},
$S:88}
A.l25.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.ci9(this.b,x,new G.aw(x,y.O))}return x},
$S:9}
A.l2a.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.d17(C.aC,!1,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.ep&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.d1X(A.oEG(AZ.oY(E.bRZ(w,Ap.Lb,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,x),!1,!1,!1,u)),w,!1,!1,t)},
$S:z+11}
A.l1z.prototype={
$0(){return A.nNW(this.a)},
$S:0}
A.l1C.prototype={
$1(d){return d.lm()},
$S:z+2}
A.l1Z.prototype={
$0(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=o.a.c.b.b,m=new D.e(n).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
n=E.nHV(new D.e(n).j("Clear","\u0645\u0633\u062d","\u30af\u30ea\u30a2","Leeren"),o.e,m,new A.l1Q(o),new D.e(n).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"))
m=B.a([],y.r)
x=o.a.c
if(!x.e){w=x.b.b
v=new D.e(w).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
x=new D.e(w).dI(x.c.gj_())
m.push(new B.a10(A.owB(o),v+" ("+x+")"))}x=o.a.c
w=x.e
x=x.b.b
x=w?new D.e(x).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(x).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen")
m.push(new B.a10(new A.l1R(o),x))
x=o.a.c
if(x.e)m.push(new B.a10(x.gol(),new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen")))
x=o.a.c
w=x.e
x=x.b.b
x=w?new D.e(x).om(q.b.a.a):new D.e(x).oi(q.c.length)
v=o.c
v.toString
v=E.bz(v)
if(v==null)v=$.bx()
u=o.c
u.toString
u=E.bz(u)
if(u==null)u=$.bx()
t=y.p
w=B.a([n,new A.c3T(m,!1,p),B.J(p,p,p,B.d(x,p,p,p,p,p,p,p,p,p,v.c.e.u(u.a.w),p,p,p,p,p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,w,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)],t)
if(o.a.c.e)w.push(new B.a7(C.F,p,1,A.owv(o),p))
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
w.push(E.bRZ(m,p,u,n?A.owE(o):p,x))}else{m=B.a([],t)
for(x=n.length,r=0;r<n.length;n.length===x||(0,B.H)(n),++r)C.d.D(m,B.a([K.Au,new B.aI(new A.l1S(o,n[r]),p)],t))
w.push(E.Jk(B.h(m,C.k,p,C.b,C.j,0,C.c),p,C.H,!1))}return B.h(w,C.k,p,C.b,C.j,10,C.c)},
$S:281}
A.l1Q.prototype={
$1(d){var x=this.a.a.c
new A.l1M(d).$1(x.c)
x.W()
return null},
$S:1}
A.l1M.prototype={
$1(d){return d.c=this.a},
$S:z+2}
A.l1R.prototype={
$0(){return this.a.a.c.oV()},
$S:0}
A.l1S.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=y.N,m=this.b,l=m.a
if(!T.fI(o.a.c.d,n).a.k(0,l)){x=o.a.c.as
w=(x==null?p:x.b.a)===l}else w=!0
x=o.c
x.toString
x=E.bz(x)
v=(x==null?$.bx():x).a
x=w?B.dE(v.fy.C(0.12),v.Q):p
u=w?v.id:C.E
t=o.a.c
s=B.d(D.aW(m.b,t.b.b),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
t=t.c4(m.d)
r=o.a.c.b.b
q=r===H.ao?"\u060c ":" \xb7 "
r=new D.e(r).hH(m.f)
t=B.d(t+q+B.jF(r," ","\xa0"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
r=o.a.c
if(r.e){q=B.b6(T.fI(r.d,n).a.k(0,l)?Av.tw:Af.pj,p,p,p,p,p,p,p,p,p,p,18,p,p)
r=q}else r=new E.u2(!m.y,p,8,p)
s=F.R(E.DG(!1,p,r,new A.l1L(o,m),p,!1,p,t,s,p),1)
n=B.cs([l],n)
t=o.a.c.b.b
m=new D.e(t).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return B.J(p,p,p,new B.ad(new B.ah(x,p,new B.iS(C.p,new B.at(u,3,C.O,-1),C.p,C.p),p,p,p,p,C.V),C.S,new B.n(I.cmm,F.C(B.a([s,A.owH(o,n,m+(t===H.ao?"\u060c ":" \xb7 ")+l)],y.p),C.h,p,C.b,C.j,0,p,p),p),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,w,p,p,p,p,p,p,p,p,C.o,p)},
$S:387}
A.l1L.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l0G.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.A)
for(x=J.O(e),w=this.b;x.B();)t.push(w[x.gF()])
return E.neH(!0,new A.l0F(v,this.c),t,u)},
$S:z+8}
A.l0F.prototype={
$3(d,e,f){var x=new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr")
return E.x9(A5.nS,null,this.b?null:e,f,null,x)},
$S:z+6}
A.l0I.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+0}
A.l0J.prototype={
$1(d){return d.y},
$S:z+0}
A.l0K.prototype={
$0(){return A.bpt(this.a,this.b,I.fqd,this.c)},
$S:0}
A.l0L.prototype={
$0(){return A.bpt(this.a,this.b,I.fqg,this.c)},
$S:0}
A.l0M.prototype={
$0(){return A.bpt(this.a,this.b,I.fqj,this.c)},
$S:0}
A.l1H.prototype={
$3(d,e,f){return E.x9(A5.nS,null,e,f,null,this.a)},
$S:z+6}
A.l1K.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oQ(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.l1w.prototype={
$0(){return A.l0O(this.a)},
$S:10}
A.l1t.prototype={
$1(d){return new Ah.fg(new A.l1n(this.a,this.b),null)},
$S:z+5}
A.l1n.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.b,p=new D.e(q.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status"),o=this.a,n=o.a,m=B.a([],y.P)
for(x=y.aj,w=0;w<3;++w){v=L.iV[w]
u=new D.e(q.a.c.b.b)
m.push(new E.pS(v,[u.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),u.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),u.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][v.a],x))}p=E.aMu(m,p,new A.l1c(o,e),n,y.b3)
n=new D.e(q.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
m=o.b
x=B.a([],y.o)
for(u=y.g,w=0;w<3;++w){v=L.iZ[w]
t=new D.e(q.a.c.b.b)
x.push(new E.pS(v,[t.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),t.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),t.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][v.a],u))}u=y.p
m=B.a([p,E.aMu(x,n,new A.l1d(o,e),m,y.B)],u)
n=new D.e(q.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
x=y.s
p=B.a([],x)
for(w=0;w<3;++w)p.push(H.bh[w].a)
t=q.a.c
s=y.N
p=E.neE(r,r,t.gkX(),n,new A.l1e(o,e),p,r,o.c,s)
t=new D.e(t.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
x=B.a([],x)
for(w=0;w<5;++w)x.push(H.bT[w].a)
return B.h(B.a([new U.hI(m,180,12,r),new U.hI(B.a([p,E.neE(r,r,q.a.c.gkU(),t,new A.l1f(o,e),x,r,o.d,s)],u),180,12,r)],u),C.k,r,C.b,C.f,12,C.c)},
$S:121}
A.l1c.prototype={
$1(d){return this.b.$1(new A.l14(this.a,d))},
$S:z+16}
A.l14.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.l1d.prototype={
$1(d){return this.b.$1(new A.l10(this.a,d))},
$S:z+17}
A.l10.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.l1e.prototype={
$1(d){return this.b.$1(new A.l1_(this.a,d))},
$S:17}
A.l1_.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.l1f.prototype={
$1(d){return this.b.$1(new A.l0Z(this.a,d))},
$S:17}
A.l0Z.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.l1s.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.a10(new A.l1o(x,d),new D.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen")),new B.a10(new A.l1p(this.a,x,d),new D.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"))],y.r)},
$S:1558}
A.l1o.prototype={
$0(){A.nNW(this.a)
this.b.$0()},
$S:0}
A.l1p.prototype={
$0(){var x=this.b.a.c
new A.l1g(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.l1g.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+2}
A.jge.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=E.bz(d)
if(j==null)j=$.bx()
x=this.a
w=x.c
v=J.cv(w)
u=v.cg(w,new A.jgd(j,d,(e.b-6*(v.gaf(w)-1))/v.gaf(w)))
t=B.a([],y.j)
for(s=G.a_(w,0,y.F),r=J.O(s.a),s=s.b,q=new G.a0(r,s),x=x.d;q.B();){p=q.c
p=p>=0?new B.v(s+p,r.gF()):B.M(B.Z())
o=p.b
p=x&&p.a===v.gaf(w)-1
n=o.b
m=o.a
if(p)t.push(new E.B0(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,!1,!1,K.a1d,k))
else t.push(new E.B0(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,!1,!1,K.O7,k))}if(u)x=B.h(t,C.k,k,C.b,C.j,6,C.c)
else{x=B.a([],y.p)
for(w=t.length,l=0;l<t.length;t.length===w||(0,B.H)(t),++l)x.push(new F.bn(1,C.a8,t[l],k))
x=F.C(x,C.h,k,C.b,C.j,6,k,k)}return x},
$S:49}
A.jgd.prototype={
$1(d){var x=null,w=B.bd(x,x,x,x,x,x,x,x,x,this.a.c.e,d.b),v=this.b,u=v.q(y.I).w
v=B.S(v,C.z)
v=v==null?x:v.gR()
return W.ks(x,w,u,v==null?C.w:v)+48>this.c},
$S:1559}
A.m2H.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+18}
A.lxI.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lxJ.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.c
s.toString
s=E.bz(s)
if(s==null)s=$.bx()
t=t.c
t.toString
t=E.bz(t)
if(t==null)t=$.bx()
x=s.c.c.u(t.a.at)
t=this.b
s=B.bd(u,u,u,u,u,u,u,u,u,x,t)
w=d.q(y.I).w
v=B.S(d,C.z)
v=v==null?u:v.gR()
return B.d(W.ks(u,s,w,v==null?C.w:v)<=e.b?t:C.A.k8(this.c," \u2013 "," \u2013\n"),u,u,u,u,u,u,u,u,u,x,C.a1,u,u,u,u)},
$S:97}
A.lxK.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lxH.prototype={
$0(){return new G.a5(new A.lxG(this.a,this.b),null)},
$S:z+7}
A.lxG.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=e.b,p=q>=740,o=this.a.a,n=this.b,m=y.p,l=B.a([],m)
for(x=0;x<2;++x){w=Ad.eL[x]
v=new D.e(n.a.c.b.b)
l.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}u=E.neM(new A.lxF(n),o,l)
t=E.Jk(A.oAg(n),r,r,!1)
l=B.a([],m)
if(p)l.push(F.C(B.a([F.R(u,1),new B.u(360,r,t,r)],m),C.h,r,C.b,C.j,24,r,r))
else C.d.D(l,B.a([u,t],m))
switch(o){case 0:q=A.oAc(n)
n=A.oAb(n,p)
q=p?F.C(B.a([F.R(q,5),F.R(n,6)],m),C.v,r,C.b,C.j,24,r,r):B.h(B.a([q,n],m),C.k,r,C.b,C.j,18,C.c)
break
case 1:q=p?(q-24)/2:r
s=A.ovo(n)
if(q==null){q=B.a([new U.hI(A.nN1(n),150,12,r),A.nMJ(n)],m)
if(s!=null)q.push(s)
q.push(A.nMn(n,220))}else{o=B.aL(A.nN1(n),y.l)
if(s!=null)o.push(s)
q=B.a([new U.hI(o,150,12,r),new U.hI(B.a([A.nMJ(n),A.nMn(n,Math.max(220,q*7/12-48))],m),300,24,r)],m)}q=B.h(q,C.k,r,C.b,C.j,16,C.c)
break
default:q=r}l.push(q)
return B.h(l,C.k,r,C.b,C.j,16,C.c)},
$S:16}
A.lxF.prototype={
$1(d){var x=this.a.a.c
x.w=Ad.eL[d]
x.W()
return null},
$S:2}
A.lxk.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gR()
o=(o==null?C.w:o).Z(1)
x=this.a
w=B.a([new D.e(x.a.c.b.b).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")],y.s)
for(v=this.b,u=this.c,t=0;t<7;++t){s=x.a.c.b.b
r=v[t]
w.push(new D.e(s).gcr()[B.b5(r)-1]+" "+new D.e(s).aW(u[t]))}q=C.d.aC(w,", ")
return B.J(p,p,p,new B.a6(!0,new A.dqf(new D.e(x.a.c.b.b),v,u,e.b/o<290,p),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,q,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)},
$S:117}
A.lxj.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:116}
A.lxi.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:91}
A.lxp.prototype={
$0(){return A.lxl(this.a)},
$S:10}
A.lxo.prototype={
$1(d){return new A.aWn(this.a.a.c,this.b)},
$S:z+20}
A.lxn.prototype={
$1(d){return B.a([new B.a10(new A.lxm(this.b,d),new D.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"))],y.r)},
$S:1560}
A.lxm.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ot(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lxq.prototype={
$0(){return A.lxB(this.a)},
$S:10}
A.lxE.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bfh(B.a([E.bfb(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lxC(d)),E.kE(B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lxD(d))],y.p),x,v)},
$S:z+1}
A.lxC.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lxD.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lxv.prototype={
$1(d){var x=this.a
new A.lxu(x,d).$0()
x.W()
return null},
$S:z+22}
A.lxu.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lxw.prototype={
$1(d){var x=this.a
new A.lxt(x,d).$0()
x.W()
return null},
$S:8}
A.lxt.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lxx.prototype={
$1(d){var x=this.a
new A.lxs(x,d).$0()
x.W()
return null},
$S:z+23}
A.lxs.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lxz.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aW(C.i.a2(5+d*55)*60)},
$S:4}
A.lxy.prototype={
$1(d){var x=this.a
new A.lxr(x,d).$0()
x.W()
return null},
$S:8}
A.lxr.prototype={
$0(){return this.a.e=C.i.a2(5+this.b*55)*60},
$S:0}
A.lxA.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=x.d,r=y.p
return e.b>=720?F.C(B.a([F.R(v,6),F.R(B.h(B.a([u,t,s],r),C.k,w,C.b,C.j,20,C.c),5)],r),C.v,w,C.b,C.j,24,w,w):B.h(B.a([u,v,t,s],r),C.k,w,C.b,C.j,16,C.c)},
$S:49}
A.lyi.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qK(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.nHJ($.dl(),p.v(0,"start"),m,o,l,q.gpB(),n)
l=p.v(0,"end")
l=E.Jk(E.bRC(new A.bXf(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.ly7(t),u),!0,l,u,!1,u,!1),u,C.H,!1)
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.G)
for(x=y.c9,w=0;w<3;++w){v=H.bh[w]
m.push(new E.pS(v.a,D.aW(v.b,s),x))}s=E.aMu(m,o,new A.ly8(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
o=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,l,s,E.PA(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,o,u,u,q,4,2,!1,new A.ly9(t),u,u,u,u,u,u,S.pF,u)],y.p),C.k,u,C.b,C.f,10,C.c)},
$S:87}
A.ly7.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.ly0(x,d).$0()
w.W()
return null},
$S:2}
A.ly0.prototype={
$0(){return this.a.gc_().c=this.b},
$S:0}
A.ly8.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.ly_(x,d).$0()
w.W()
return null},
$S:1}
A.ly_.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.ly9.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.lxZ(x,d).$0()
w.W()
return null},
$S:1}
A.lxZ.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.iuC.prototype={
$2(d,e){return e>d?e:d},
$S:41}
A.iuD.prototype={
$2$align(d,e){var x,w=null,v=e==null?C.h:e,u=B.a([],y.p)
for(x=0;x<7;++x)u.push(new F.bn(1,C.a8,d.$1(x),w))
return F.C(u,v,w,C.b,C.j,0,w,w)},
$1(d){return this.$2$align(d,null)},
$S:1561}
A.iuB.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=v.c,t=x.b,s=Ar.a89(d,v.e,e.b/7-2,t,u),r=u.j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden"),q=u.a===H.ao?"\u060c ":" \xb7 ",p=x.c,o=x.d
return B.h(B.a([B.d(r+q+u.aW(0)+"\u2013"+u.aW(p),w,w,w,w,w,w,w,w,w,t,w,w,w,w,w),o.$2$align(new A.iuy(s,t),C.cl),o.$1(new A.iuz(v,p)),o.$2$align(new A.iuA(v,t),C.v)],y.p),C.k,w,C.b,C.j,6,C.c)},
$S:16}
A.iuy.prototype={
$1(d){var x=null
return B.d(this.a.a[d],x,x,1,x,x,x,x,!1,x,this.b,C.a1,x,x,x,x)},
$S:348}
A.iuz.prototype={
$1(d){var x=null
return B.Q(new B.u(x,102,E.nHR(C.x,1,x,this.a.e[d]/this.b,20,x,20),x),x,x)},
$S:644}
A.iuA.prototype={
$1(d){var x=null,w=this.a,v=w.c,u=w.d
w=w.f?C.A.cU(v.JV(u[d]),0,1):v.JV(u[d])
return B.d(w,x,x,x,x,x,x,x,x,x,this.b,C.a1,x,x,x,x)},
$S:348}
A.lMy.prototype={
$0(){return new G.a5(new A.lLL(this.a),null)},
$S:z+7}
A.lLL.prototype={
$2(b1,b2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=null,b0=B.S(b1,C.z)
b0=b0==null?a9:b0.gR()
b0=(b0==null?C.w:b0).Z(1)
x=B.S(b1,C.z)
x=x==null?a9:x.gR()
w=32*C.i.G((x==null?C.w:x).Z(1),1,1.25)
x=this.a
v=x.a.c.gnN()
u=new D.e(x.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
t=y.p
s=B.a([],t)
if(v.length===0)s.push(E.DG(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=v.length,q=0;p=v.length,q<p;v.length===r||(0,B.H)(v),++q)s.push(A.oBm(x,v[q]))
r=x.a.c.b.b
o=B.d(new D.e(r).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
r=p===0?a9:new D.e(r).nY(new B.aU(v,new A.lKa(),B.aM(v).l("aU<1>")).gaf(0),v.length)
r=r==null?a9:B.d(r,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
s.push(E.DG(!1,AA.ah2,I.dC8,new A.lKb(x),a9,a9,a9,r,o,a9))
n=new A.JB(u,s,48,AT.ik)
m=x.a.c.gnZ()
s=new D.e(x.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
u=B.a([],t)
if(m.length===0)u.push(E.DG(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=G.a_(m,0,y.a5),p=J.O(r.a),r=r.b,o=new G.a0(p,r);o.B();){l=o.c
l=l>=0?new B.v(r+l,p.gF()):B.M(B.Z())
k=l.a
j=l.b
l=m.length
i=new D.e(x.a.c.b.b).nM(j)
h=x.a.c
g=h.b.b
f=j.a
g=D.aW(f[3],g)
u.push(A.nPE(x,k===0,k===l-1,"today-blocks-lead-"+k,h.c4(f[4]),i,g))}u.push(E.DG(!1,a9,I.dDo,new A.lKc(x),a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
e=new A.JB(s,u,48,A1.nx)
d=x.a.c.gmJ()
u=new D.e(x.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
s=B.a([],t)
if(d.length===0)s.push(E.DG(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=d.length,p=y.w,o=y.O,q=0;q<d.length;d.length===r||(0,B.H)(d),++q){a0=d[q]
l=x.a.c.b.b
i=D.aW(a0.b,l)
l=new D.e(l).gcr()[B.b5(a0.f)-1]
h=x.c
h.toString
h=B.a2(h,C.z,p)
h=h==null?a9:h.w
h=h==null?a9:h.gR()
if((h==null?C.w:h).Z(1)>=1.5)h="\n"
else h=x.a.c.b.b===H.ao?"\u060c ":" \xb7 "
s.push(new E.LZ(new B.N(i,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.N(l+h+x.a.c.c4(a0.d),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.c4(I.djt,24,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,new G.aw("today-later-lead-"+a0.a,o)),a9,new A.lKn(x,a0),a9,!1,a9,a9,!1,a9,K.a1x,a9))}a1=new A.JB(u,s,48,A1.nz)
u=new D.e(x.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
s=B.a([],t)
for(q=0;q<5;++q){a2=H.bT[q]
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
break A}s.push(new E.LZ(new B.N(l,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.N(p,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.a6(!0,new B.u(24,24,new B5.GK(C.J,w,w,w,w,B6.eE,new E.bfa(h,w,new G.aw("today-team-lead-"+r,o)),a9),a9),a9),a9,a9,a9,!1,a9,a9,!1,a9,K.a1x,a9))}a4=new A.JB(u,s,48,A1.m8)
u=x.a.c
a5=u.z.a[0]
u=u.jw(H.iQ)
a6=O.lm(new A.lKy(x,a5),x.a.c.a.e.$0(),u,y.k)
u=new A.lMb()
a7=new G.co(A.oC9(x),x.w)
a8=new G.co(A.oB9(x),x.y)
s=x.a.c.b.b
r=$.dl()
p=new D.e(s).gcr()[B.b5(r)-1]
o=s===H.ao?"\u060c ":" \xb7 "
r=B.d(p+o+new D.e(s).hH(r),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
s=x.c
s.toString
s=E.bz(s)
if(s==null)s=$.bx()
p=new D.e(x.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
o=x.c
o.toString
o=E.bz(o)
if(o==null)o=$.bx()
l=x.c
l.toString
l=E.bz(l)
if(l==null)l=$.bx()
l=B.a([B.h(B.a([new E.Jl(r,s.a.x,1,a9),B.J(a9,a9,a9,B.d(p,a9,a9,a9,a9,a9,a9,a9,a9,a9,o.c.b.u(l.a.w),a9,a9,a9,a9,a9),!1,a9,a9,a9,a9,a9,!1,a9,!1,a9,a9,!0,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,C.o,a9)],t),C.v,a9,C.b,C.j,4,C.c)],t)
if(b2.b>=580*b0)C.d.D(l,B.a([R.lT(a9,B.a([new R.fu(a9,a9,B.a([a7,C.an,a8],t))],y.S),A7.YK,P.dC,P.fD),A.oBh(x,n,a4,v.length!==0),F.C(B.a([F.R(u.$1(B.a([e,a1],t)),1),F.R(a6,1)],t),C.v,a9,C.b,C.j,20,a9,a9)],t))
else C.d.D(l,B.a([a7,a8,B.iy(new G.co(n,x.x),a9,a9,a9),e,a4,a6,a1],t))
return u.$1(l)},
$S:9}
A.lKa.prototype={
$1(d){return d.y},
$S:z+0}
A.lKb.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lKc.prototype={
$0(){return this.a.bv(H.f9)},
$S:0}
A.lKn.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lKy.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=this.a,k=new D.e(l.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),j=B.a([],y.p),i=this.b,h=J.cv(i)
if(h.gaR(i))j.push(E.DG(!1,m,m,m,m,m,m,m,B.d(new D.e(l.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),m))
for(x=G.a_(i,0,y.n),w=J.O(x.a),x=x.b,v=new G.a0(w,x),u=e.b;v.B();){t=v.c
t=t>=0?new B.v(x+t,w.gF()):B.M(B.Z())
s=t.a
r=t.b
t=h.gaf(i)
q=l.a.c.b.b
p=r.a
o=p[0]
u.toString
o=new D.e(q).oR(o,u)
q=l.a.c
q=new D.e(q.b.b).l3(r,q.cW(p[3]))
n=l.a.c.b.b
j.push(A.nPE(l,s===0,s===t-1,"today-feed-lead-"+s,D.aW(p[4],n),o,q))}return new A.JB(k,j,48,Ba.pL)},
$S:z+24}
A.lMb.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,16,C.c)},
$S:60}
A.lDU.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=null,n=y.p,m=B.a([],n)
for(x=G.a_(d.d,0,y.l),w=J.O(x.a),x=x.b,v=new G.a0(w,x),u=d.e,t=this.a,s=y.v;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.Z())
q=B.a([],n)
if(r.a>0){p=t.c.q(s)
p=p==null?o:p.w.c
if(p==null)p=$.bx()
q.push(new B.n(new B.af(u,0,8,0),new B.aA(p.a.ay,!0,Ai.m3,o),o))}q.push(r.b)
C.d.D(m,q)}return E.Jk(B.h(m,C.k,o,C.cU,C.f,0,C.c),d.a,A_.b1,!1)},
$S:z+25}
A.lDV.prototype={
$3$level(d,e,f){var x=f?P.fD:P.m5
return R.lT(null,B.a([new R.fu(null,null,B.a([d,C.an,e],y.p))],y.S),A7.YK,P.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:174}
A.lEP.prototype={
$2(d,e){var x=null,w=y.be
return new E.Ck(this.a,new B.n(new B.K(0,0,0,B.a2(d,C.ht,y.w).w.f.d),AL.EC(G.eq(!0,B.Q(new B.n(A9.d3,Az.F_(C.J,new B.aI(this.b,x),x,new B.bh(y.m.a(e.a),new B.bk(0.96,1,w),w.l("bh<bK.T>"))),x),x,x),!0,!1,C.H,!0,!0),d,!0,!1,!1,!1),x),x)},
$S:z+26}
A.lIj.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+0}
A.lIn.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=v.c
x=2
return B.ae(A.oBG(t,new A.lIu(r,t,44*C.i.G(s,1,1.6),s,v.d)),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lIu.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([E.kE(B.d(new D.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,!1,q,new A.lIo(d))],y.p),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.c)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new Aa.bV(D.aW(t.b,s.b.b),q,q,q,q,B.a([s.c4(t.d)],v),q,!0,t.a))}return E.bfh(m,Aa.qA(!0,j,q,new A.lIp(n),new A.lIq(n),q,q,new A.lIr(l),new A.lIs(),l*k,q,new A.lIt(d),q,p),o)},
$S:z+1}
A.lIo.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lIt.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+41}
A.lIq.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return E.PA(x,!1,e.a,!0,x,x,e.b,x,x,x,new D.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,1,x,!1,x,e.c,x,Al.k3,new D.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,S.pF,x)},
$S:z+28}
A.lIp.prototype={
$1(d){var x=null
return new B.n(Z.aX,B.d(new D.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:27}
A.lIr.prototype={
$3(d,e,f){var x=null,w=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.a_Q(f.k(0,C.t),this.a,x,x,!1,w,!0,f,x)},
$S:z+29}
A.lIs.prototype={
$3(d,e,f){return B.h(B.a([e,new F.au(1,C.R,E.Jk(f,null,A_.b1,!1),null)],y.p),C.k,null,C.b,C.f,8,C.c)},
$S:125}
A.lIi.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).oa(s)
u=new D.e(u.a.c.b.b).oJ(x)
t=w.e
t=w.d?t.gkg():t.ax
return new B.hf(B.J(v,v,v,Ab.cJ(C.F,B.d(x,L.jh,v,v,v,v,v,v,v,v,w.c.w.lo(t,46,1.1),v,C.U,v,v,v),Ac.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.lIk.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.lIl.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=D.aW(x.c.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,L.jg,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:362}
A.lIm.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=r.b,n=o.a
n=B.d(p?new D.e(n.c.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"):new D.e(n.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=p?Af.pj:AS.lG
w=r.c
x=B.b6(x,q,q,q,q,q,q,q,q,q,q,14*C.i.G(w,1,1.4),q,q)
if(p)v=o.a.c.gop()
else v=r.d.length===0?q:r.e
u=E.kE(n,x,!1,Ae.hG,v)
o=B.d(new D.e(o.a.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
t=E.kE(o,q,!1,Ae.i_,p&&r.d.length!==0?r.e:q)
p=y.p
s=e.b<242*w?B.h(B.a([u,t],p),C.k,q,C.b,C.j,6,C.c):F.C(B.a([F.R(u,1),F.R(t,1)],p),C.h,q,C.b,C.j,8,q,q)
o=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,o,r.f,q),s],p),C.k,q,C.b,C.f,10,C.c)},
$S:16}
A.lDT.prototype={
$4(d,e,f,g){var x=null,w=e.toUpperCase()!==e.toLowerCase()?e.toUpperCase():e,v=this.a,u=this.b,t=this.c.a.c.b.b===H.ao?0:0.9
return E.Jk(B.J(x,x,x,B.h(B.a([B.d(w,x,x,x,x,x,x,x,x,x,v.r.yz(u.ax,t),x,x,x,x,x),Ab.cJ(C.F,B.d(f,x,x,x,x,x,x,x,x,x,v.w.u(u.at),x,x,x,x,x),Ac.aB)],y.p),C.k,x,C.cU,C.j,3,C.c),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e+", "+g,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new G.aw("today-stat-"+d,y.O),Bb.q5,!1)},
$S:354}
A.lDS.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this,p=null,o=B.S(d,C.z)
o=o==null?p:o.gR()
x=(o==null?C.w:o).Z(1)
o=q.a
w=o.a.c
v=new D.e(w.b.b).dI(w.gj6().length)
u=new D.e(o.a.c.b.b).aW(q.b)
w=o.a.c.b.b
t=new A.eog(new D.e(w),q.c,e.b/x<230,p)
s=q.d
r=y.p
r=B.a([R.lT(p,B.a([new R.fu(p,p,B.a([s.$4("tasks",new D.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,v),C.an,s.$4("hours",new D.e(o.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,u)],r))],y.S),AE.YL,P.dC,P.fD)],r)
if(e.d<1/0)r.push(F.R(t,1))
else r.push(new B.u(p,106*C.i.G(x,1,1.5),t,p))
return B.h(r,C.k,p,C.b,C.j,10,C.c)},
$S:16}
A.lEb.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.lEa.prototype={
$3(d,e,f){var x,w,v,u,t=this,s=null,r=t.a,q=r.y,p=q||e.k(0,C.B),o=t.b,n=E.Cj(o),m=t.c,l=m.c
l.toString
l=E.bz(l)
if(l==null)l=$.bx()
x=p?1:0
w=E.a7s(n.cv0(l.as.a.c,x),o,q,!1)
v=e.k(0,C.t)
x=m.a.c
l=B.d(D.aW(r.b,x.b.b),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
n=t.d
u=r.d
m=B.d(n?x.c4(u)+A.nPQ(m)+new D.e(m.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):x.c4(u),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
if(q)n=An.ep(s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,Ao.aS,s,new B.aH(B.dj(s,s,o.ax,s,C.ki,s,s,s,s,s,s,s,s,s,s,s,s,!0,s,s,s,s,s,s,s,s),y.e))
else n=n?An.ep(s,s,s,s,s,s,s,s,new B.aH(o.id,y.x),s,s,s,s,s,s,s,s,s,s,s,s,Ao.aS,s,A8.b4l):s
if(v){x=o.ok
x=w.cuy(x.C(0),x)}else x=w
return E.DG(!1,s,B.b9(E.o2(q?B.b6(Au.cW,s,s,o.id,s,s,s,s,s,s,s,17,s,s):s,x,s,s,!1,C.n,s),24,new G.aw("today-plan-lead-"+r.a,y.O)),s,s,s,n,m,l,s)},
$S:z+30}
A.lU1.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.lZG.prototype={
$1(d){return new E.a7D(d,null)},
$S:z+32}
A.lYs.prototype={
$1(d){var x=null,w=B.a([this.a.$1(d)],y.p),v=this.b.$1(new A.lYr(d,this.c))
w.push(new A.c3T(v,!0,x))
return F.a3(B.h(w,C.k,x,C.b,C.f,12,C.c),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+4}
A.lYr.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lYt.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.b.$1(new A.lYp(d,q.e))
if(o==null)o=I.dVS
x=B.d(q.c,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=q.d.$1(d)
v=B.a([],y.p)
for(u=J.iI(o),t=u.gC3(o),t=B.fm(t,1,p,t.$ti.l("cp.E")),s=t.$ti,t=new B.df(t,t.gaf(0),s.l("df<cp.E>")),s=s.l("cp.E");t.B();){r=t.d
if(r==null)r=s.a(r)
v.push(new E.B0(new B.N(r.b,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),r.a,p,!1,!1,K.O7,p))}v.push(E.kE(B.d(new D.e(q.a.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,new A.lYq(d)))
if(u.gf6(o))v.push(E.U4(B.d(u.gb5(o).b,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!1,p,p,u.gb5(o).a))
return F.a3(E.bfh(v,w,x),C.m,p,C.u,p,p,p,p,p,p,!1,C.x)},
$S:z+4}
A.lYp.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lYq.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZl.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bfh(B.a([E.bfb(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lYu(d)),E.kE(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lYv(d)),E.U4(B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,x,new A.lYw(d))],y.p),u,v)},
$S:z+1}
A.lYu.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lYv.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lYw.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m_i.prototype={
$1(d){var x,w,v,u,t,s=null,r=this.a,q=r.a.c.b.b,p=B.d(new D.e(q).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),o=new D.e(q).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
q=new D.e(q).j("No matching commands","\u0644\u0627 \u062a\u0648\u062c\u062f \u0623\u0648\u0627\u0645\u0631 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30b3\u30de\u30f3\u30c9\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Befehle")
x=B.a([],y.u)
for(w=0;w<4;++w){v=H.bJ[w]
u=new D.e(r.a.c.b.b)
t=v.a
x.push(new E.He([u.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),u.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),u.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),u.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],new A.lZY(r,v),new B.c4(I.aaA[t],s,s,s,s,s,s,s,s,s,s,s,s,s),s))}x.push(new E.He(new D.e(r.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.nPk(r),A6.ek,s))
x.push(new E.He(new D.e(r.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),r.gip(),Ak.C5,s))
u=r.a.c
if(u.as!=null)x.push(new E.He(new D.e(u.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),r.gi9(),Y.pk,r.ON(C.cT)))
return E.bfh(C.aC,E.nHF(!0,x,q,o,new A.lZZ(d),s),p)},
$S:z+1}
A.lZY.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lZZ.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$S:z+34}
A.lXX.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Aufgaben",j="Zeiterfassung",i="Settings",h="\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a",g="Einstellungen",f=this.a,e=f.a.c
if(!e.f){e=e.b.b
x=B.d(new D.e(e).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
return A.d1X(E.bRZ(B.d(new D.e(e).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,l,new A.lWN(f),x),l,!1,!0,l)}switch(e.r.a){case 0:e=A.oCw(f)
break
case 1:e=A.owN(f)
break
case 2:e=A.oAf(f)
break
case 3:e=A.oAe(f)
break
default:e=l}if(B.a2(d,C.ab,y.w).w.a.a<600){x=B.S(d,C.z)
x=x==null?l:x.gR()
w=(x==null?C.w:x).Z(1)>1.5}else w=!1
if(w){x=f.a.c
v=x.r
x=x.as
u=B.a([],y.T)
for(t=0;t<4;++t){s=H.bJ[t]
r=new D.e(f.a.c.b.b)
q=s.a
u.push(new M.dU([r.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),r.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",k),r.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",j),r.j(i,h,"\u8a2d\u5b9a",g)][q],new B.c4(I.aaA[q],l,l,l,l,l,l,l,l,l,l,l,l,l),l,!0,l))}p=B2.ur(e,new A.lWO(f),u,!1,N.bl,l,l,new A.lWP(f),l,new A.lX_(f),v.a,x==null)}else{x=B.d("Stint",l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
v=B.a([],y.f)
for(u=y.E,t=0;t<4;++t){s=H.bJ[t]
r=s.a
q=I.aaA[r]
o=new D.e(f.a.c.b.b)
v.push(new E.a_O(new G.aw(s,u),new B.c4(q,l,l,l,l,l,l,l,l,l,l,l,l,l),new B.N([o.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),o.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",k),o.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",j),o.j(i,h,"\u8a2d\u5b9a",g)][r],l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)))}u=f.a.c
p=new E.bRp(v,u.r.a,new A.lXa(f),e,l,x,u.as==null,l)}e=B.a([],y.cD)
for(x=G.a_(B.a([new B.v(f.w,N.aG),new B.v(f.x,N.bp),new B.v(f.y,N.bp),new B.v(f.z,N.aG)],y.U),0,y.b),v=J.O(x.a),x=x.b,u=new G.a0(v,x);u.B();){r=u.c
r=r>=0?new B.v(x+r,v.gF()):B.M(B.Z())
n=r.a
m=r.b
r=f.a.c.b.b
e.push(new E.a7E(m.a,new D.e(r).gkh()[n].a,new B.N(new D.e(r).gkh()[n].b,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),m.b))}f=f.a.c
return E.nI8(p,f.gpE(),f.CW,e)},
$S:138}
A.lWN.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fd(H.bj)
return null},
$S:0}
A.lX_.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.lWO.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.c
o.toString
o=E.bz(o)
x=(o==null?$.bx():o).a
o=f.a
w=o.k(0,C.Y)
v=w?x.id:x.db
u=E.Cj(x)
t=w||o.k(0,C.B)?1:0
s=E.a7s(u.IA(o.k(0,C.t)?x.ok:q,t),x,w,!1)
u=H.bJ[f.c]
t=y.p
r=F.C(B.a([B.mY(e.b,new B.ba(17,q,q,q,q,v,q,q,q),q),new E.u2(w,q,5,q)],t),C.h,q,C.b,C.f,3,q,q)
p=p.c
p.toString
p=E.bz(p)
return E.o2(new B.n(I.cof,B.h(B.a([r,B.d(e.a,q,q,q,q,q,q,q,q,q,(p==null?$.bx():p).c.x.u(v),C.a1,q,q,q,q)],t),C.h,q,C.b,C.f,0,C.c),q),s,new G.aw(u,y.E),q,!1,C.n,q)},
$S:z+35}
A.lWP.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=B.a([],y.p)
for(x=e.b,w=y.I,v=y.w,u=this.a,t=y.v,s=0;s<4;++s){r=H.bJ[s]
q=new D.e(u.a.c.b.b)
p=r.a
q=[q.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),q.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),q.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),q.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][p]
o=u.c.q(t)
o=o==null?l:o.w.c
if(o==null)o=$.bx()
n=d.q(w).w
m=B.a2(d,C.z,v)
m=m==null?l:m.w
m=m==null?l:m.gR()
if(m==null)m=C.w
k.push(new F.bn(C.i.ca(W.ks(l,new B.bP(q,l,l,C.a2,l,l,l,l,l,l,o.c.x),n,m)+12),C.a8,x[p],l))}return E.bfo(G.eq(!0,F.C(k,C.h,l,C.b,C.j,2,l,l),!0,!1,C.H,!0,!1),A_.b1)},
$S:z+36}
A.lXa.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.ioK.prototype={
$2(d,e){var x,w,v,u,t=null,s=E.bz(d),r=(s==null?$.bx():s).c.r,q=this.a.c,p=q.toUpperCase()!==q.toLowerCase()
if(p)x=r
else{s=r.r
x=r.zG((s==null?12:s)+1,0)}w=p?q.toUpperCase():q
s=B.bd(t,t,t,t,t,t,t,t,t,x,w)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?t:u.gR()
if(W.ks(t,s,v,u==null?C.w:u)+12<=e.b)return E.neJ(B.d(q,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))
return B.J(t,t,t,new B.n(AV.ch,B.h(B.a([B.d(w,t,t,t,t,t,t,q,t,t,x,t,t,t,t,t),K.Au],y.p),C.k,t,C.b,C.j,4,C.c),t),!1,t,t,t,t,t,!1,t,!1,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)},
$S:9}
A.kOf.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.kOg(w,v),t=new A.kOh(w,v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return E.nHB(q,new A.kOa(w,v),r,!1,x,new B.lN(v.b.b,x,x),I.dU7,x,new A.kOb(u),new A.kOc(u),L.i8,s,"Stint")},
$S:z+37}
A.kOg.prototype={
$1(d){var x=this.a
return new A.cld(x.gfw(),new A.kOe(x,this.b),x.f)},
$S:7}
A.kOe.prototype={
$1(d){var x=this.b
new A.kOd(this.a,d,x).$0()
x.W()},
$S:z+38}
A.kOd.prototype={
$0(){var x=this.b
this.a.e=x.i(0,A0.o7)
this.c.c=x.i(0,X.hY)},
$S:0}
A.kOh.prototype={
$1(d){var x=this.b,w=E.o3C(x.r,x.f,d)
if(x.c)return w.lD(X.hY)
if(this.a.e)return w.lD(A0.o7)
return w},
$S:z+39}
A.kOb.prototype={
$1(d){return B.a([A.nj8(this.a)],y.R)},
$S:150}
A.kOc.prototype={
$1(d){return A.nj8(this.a)},
$S:103}
A.kOa.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oE(!0,q)
r=this.a
x=B.az(y.C,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cG(C.cT,!u,!1,!1,u,C.aO),new A.kO8(r))}e.toString
return new O.ho(s,B.hy(Bc.Dn(new AQ.hw(x,e,t),new A.kO9(r)),q),t)},
$S:z+40}
A.kO9.prototype={
$0(){var x=this.a.f.gbc()
return x==null?null:x.i5()},
$S:0}
A.kO8.prototype={
$0(){var x=this.a.f.gbc()
return x==null?null:x.hl()},
$S:0}
A.mbk.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:128}
A.kR0.prototype={
$1(d){return d.gfs()===this.a.gfs()},
$S:401}
A.hvn.prototype={
$3(d,e,f){var x,w,v,u,t=null,s=e.k(0,C.G),r=e.k(0,C.B),q=this.b,p=E.Cj(q),o=this.a,n=o.x,m=r?1:0,l=s?B.z(q.cx,q.e,0.5):t,k=s?0.4:1
if(s)x=q.dx
else x=q.db
w=p.Sf(l,E.q2(q,e),x,k,n/2,m)
m=this.c
v=new AJ.w(B.a([null,m.at.U],y.L),e)
k=E.JY(d,v.gdk())
x=E.xa(v,w)
q=w.d
l=m.a
u=q==null?l.db:q
u=m.z.OM(l,u)
m=u
m=B.a([B.bs(o.d,new B.ba(n*0.38,t,t,t,t,q,t,m,t))],y.p)
return new M.bB(k,N.a7,B.b9(E.o2(new B.ac(C.J,t,C.a0,C.m,m,t),x,t,t,!0,C.n,t),n,t),t)},
$S:z+27};(function installTearOffs(){var x=a._instance_0u
x(A.cie.prototype,"giv","cd",3)
var w
x(w=A.br1.prototype,"gi9","hl",31)
x(w,"gip","eb",3)
x(w,"gkT","i5",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.k,[A.ci9,A.aWn,A.bQR,A.cld])
x(B.m,[A.cie,A.cj_,A.br1,A.eds])
x(B.dV,[A.l2C,A.l2D,A.l3s,A.l3p,A.l2R,A.ihI,A.l2q,A.l2n,A.l28,A.l25,A.l0G,A.l1n,A.jge,A.m2H,A.lxJ,A.lxG,A.lxk,A.lxA,A.lyi,A.iuC,A.iuB,A.lLL,A.lKy,A.lEP,A.lIq,A.lIk,A.lIm,A.lDS,A.lU1,A.lXX,A.lWP,A.ioK,A.kOf,A.kOa])
x(B.d6,[A.l2I,A.l2J,A.l2O,A.l2P,A.l2Q,A.l30,A.l3b,A.l3j,A.l3k,A.l3l,A.l3m,A.l3n,A.l3o,A.ihJ,A.ihF,A.keI,A.l2x,A.l2w,A.l2t,A.l2g,A.l2f,A.l29,A.l2a,A.l1C,A.l1Q,A.l1M,A.l1S,A.l0F,A.l0I,A.l0J,A.l1H,A.l1t,A.l1c,A.l1d,A.l1e,A.l1f,A.l1s,A.l1g,A.jgd,A.lxF,A.lxj,A.lxi,A.lxo,A.lxn,A.lxE,A.lxv,A.lxw,A.lxx,A.lxz,A.lxy,A.ly7,A.ly8,A.ly9,A.iuD,A.iuy,A.iuz,A.iuA,A.lKa,A.lMb,A.lDU,A.lDV,A.lIj,A.lIu,A.lIt,A.lIp,A.lIr,A.lIs,A.lIi,A.lIl,A.lDT,A.lEa,A.lZG,A.lYs,A.lYr,A.lYt,A.lYp,A.lZl,A.m_i,A.lZZ,A.lX_,A.lWO,A.lXa,A.kOg,A.kOe,A.kOh,A.kOb,A.kOc,A.mbk,A.kR0,A.hvn])
x(B.i,[A.bXf,A.dRz,A.c3T,A.dqf,A.eog,A.a0o,A.JB,A.d1o,A.d2e])
x(B.dR,[A.ihK,A.ihE,A.ihG,A.ihH,A.l1z,A.l1Z,A.l1R,A.l1L,A.l0K,A.l0L,A.l0M,A.l1K,A.l1w,A.l14,A.l10,A.l1_,A.l0Z,A.l1o,A.l1p,A.lxI,A.lxK,A.lxH,A.lxp,A.lxm,A.lxq,A.lxC,A.lxD,A.lxu,A.lxt,A.lxs,A.lxr,A.ly0,A.ly_,A.lxZ,A.lMy,A.lKb,A.lKc,A.lKn,A.lIn,A.lIo,A.lEb,A.lYq,A.lYu,A.lYv,A.lYw,A.lZY,A.lWN,A.kOd,A.kO9,A.kO8])
w(A.ci5,B.fv)
w(A.eej,B.eh)
w(A.edt,E.b0A)})()
B.cy(b.typeUniverse,JSON.parse('{"ci9":{"k":[],"b":[]},"aWn":{"k":[],"b":[]},"cj_":{"m":["aWn"]},"br1":{"m":["cld"]},"JB":{"i":[],"b":[]},"bQR":{"k":[],"b":[]},"cld":{"k":[],"b":[]},"cie":{"m":["ci9"]},"bXf":{"i":[],"b":[]},"dRz":{"i":[],"b":[]},"c3T":{"i":[],"b":[]},"dqf":{"i":[],"b":[]},"eog":{"i":[],"b":[]},"a0o":{"i":[],"b":[]},"eds":{"m":["bQR"]},"eej":{"eh":["F4"],"eh.T":"F4"},"edt":{"F4":[]},"d1o":{"i":[],"b":[]},"d2e":{"i":[],"b":[]}}'))
var y=(function rtii(){var x=B.L
return{m:x("cz<r>"),h:x("eS"),k:x("aX"),I:x("e2"),c:x("o<bV>"),T:x("o<dU>"),U:x("o<+(dM<m<k>>,jv)>"),r:x("o<+act,label(~(),l)>"),R:x("o<d4<@>>"),s:x("o<l>"),j:x("o<B0>"),u:x("o<He>"),f:x("o<a_O>"),A:x("o<Jm>"),_:x("o<Ub<en>>"),J:x("o<pS<eS>>"),Q:x("o<pS<r8>>"),V:x("o<pS<ef>>"),G:x("o<pS<l>>"),o:x("o<pS<ek>>"),P:x("o<pS<el>>"),Y:x("o<pS<r>>"),a:x("o<Uc<l>>"),d:x("o<a_T>"),cD:x("o<a7E>"),S:x("o<fu>"),p:x("o<b>"),L:x("o<be?>"),bs:x("al<fk>"),z:x("al<m<k>>"),cd:x("al<cj_>"),t:x("al<br1>"),w:x("eT"),W:x("en"),by:x("r8"),b:x("+(dM<m<k>>,jv)"),F:x("+act,label(~(),l)"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),a5:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),C:x("h_"),X:x("ef"),N:x("l"),ch:x("He"),cr:x("F4"),cy:x("Ub<en>"),D:x("pS<eS>"),Z:x("pS<r8>"),K:x("pS<ef>"),c9:x("pS<l>"),g:x("pS<ek>"),aj:x("pS<el>"),db:x("pS<r>"),a2:x("Uc<l>"),B:x("ek"),b3:x("el"),be:x("bk<r>"),E:x("aw<vK>"),O:x("aw<l>"),cb:x("aw<l?>"),l:x("b"),x:x("aH<f?>"),e:x("aH<aD?>"),v:x("bjI"),y:x("A"),i:x("r"),q:x("x"),d1:x("f?"),cM:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
I.cmm=new B.af(3,0,15,0)
I.cof=new B.K(1,7,1,7)
I.djt=new B.j(58116,"Lucide","lucide_icons_flutter",!1)
I.dC8=new B.c4(Ag.lF,24,null,null,null,null,null,null,null,null,null,null,null,AU.oS)
I.dDo=new B.c4(Aj.kC,24,null,null,null,null,null,null,null,null,null,null,null,A8.b43)
I.aaA=x([B3.a9H,Ag.lF,Aj.kC,AX.FS],B.L("o<j>"))
I.bj_=new A.eej()
I.dU7=x([I.bj_],B.L("o<eh<@>>"))
I.dVS=x([],y.r)
I.agl=new E.aMw(null,16,null)
I.e_0=x([I.agl,I.agl,I.agl],y.p)
I.ccH=new B.cw(C.x,C.b,C.j,C.k,null,C.c,null,12,I.e_0,null)
I.f_H=new E.bRx(I.ccH,null,!1,null)
I.fqd=new A.ci5(0,"done")
I.fqg=new A.ci5(1,"move")
I.fqj=new A.ci5(2,"delete")})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pem","o9N",()=>{var w=E.o4k(),v=M.n9B("packages/lucide_icons_flutter/Lucide")
v.Rz($.a1R().ir("packages/lucide_icons_flutter/assets/lucide.ttf"))
return B.zs(B.a([w,v.rC()],B.L("o<bX<~>>")),y.H)})
x($,"pdx","o9_",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.np2(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["CUqMzw7gVgiykeCmab7wegLHIr0="]=a.current})($__dart_deferred_initializers__);