((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ap,Aq,A2,Ar,As,At,G,S,A3,Au,Av,A4,Aw,Ax,A5,Y,Ay,Az,AA,T,AB,A6,AC,A7,A8,AD,AE,AF,A={
nl5(d){var x,w,v,u,t=Q.wD(d.a.c).a,s=t[3],r=t[1],q=t[0],p=t[2]
t=d.a.c.b.b
x=new D.e(t).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
t=new D.e(t).aZ(s)
w=new D.e(d.a.c.b.b).mz(s)
v=r===0
u=v?null:new D.e(d.a.c.b.b).aZ(Math.abs(r))
v=v?null:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche")
w=A.mOy(u,r>0,v,x,t,w)
t=d.a.c.b.b
x=new D.e(t).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
t=new D.e(t).aZ(q)
v=new D.e(d.a.c.b.b).mz(q)
return B.a([w,A.mOy(null,!0,new D.e(d.a.c.b.b).q4(p),x,t,v)],y.d)},
o2w(d){var x,w,v,u=d.a.c.glu().length
A:{if(0===u){x=null
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pz(x.gpN(),u)
x=A.mOy(null,!0,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,x,null)
break A}return x},
nkq(d,e,f){var x=null
return E.bbu(B.h(B.a([B.J(x,x,x,new E.ID(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,x),!1,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),f],y.p),C.k,x,C.b,C.j,12,C.c),V.b4)},
nkN(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wB(d.a.c),t=d.a.c,s=t.b.b,r=new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),q=new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v)
s=new D.e(s).gkY()
return A.nkq(d,r,E.nfX(u.b,60,0,u.a,q,Q.wC(t),s,u.c))},
nks(d,e){var x,w,v,u,t=null,s="Estimate and actual time",r="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",q="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",p="Gesch\xe4tzte und tats\xe4chliche Zeit",o=d.a.c.b.b,n=new D.e(o).j(s,r,q,p)
o=new D.e(o).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.bv(x)
if(x==null)x=$.bt()
w=d.c
w.toString
w=E.bv(w)
if(w==null)w=$.bt()
w=B.d(o,t,t,t,t,t,t,t,t,t,x.c.d.u(w.a.x),t,t,t,t,t)
x=d.a.c
o=new D.e(x.b.b).j(s,r,q,p)
x=Q.wz(x)
v=d.a.c
u=new D.e(v.b.b).gkY()
v=Q.wA(v)
return A.nkq(d,n,B.h(B.a([w,E.ng3(new D.e(d.a.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.jW1(d),e,o,v,x,u)],y.p),C.k,t,C.b,C.j,12,C.c))},
o3R(d){var x=null
return AZ.w3(B.J(x,x,x,B.u0(C.n,x,d.f,C.e0,B.uY(),new A.kHF(d),x,x,C.jb,!1,x,C.jr),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kHG(d),y.H)},
o3I(d){return new A.kGI(d)},
nlZ(d){var x
d.e.fN(V.dt)
x=d.a.c
new A.kGL().$1(x.c)
x.W()},
o3O(d){var x=null,w=d.a.c.gjx(),v=T.fJ(d.a.c.d,y.N),u=d.a.c.c.gno()&&J.hf(d.a.c.z.a[3]),t=d.a.c,s=t.b.b,r=B.d(new D.e(s).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
r=E.cV9(B.a([E.wE(B3.uU,x,t.ge_(),x,x,new D.e(s).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.giM()],y.p),!1,x,r)
return A.cVZ(d.lq(new A.kH7(d,v,w,u)),x,!1,!0,r)},
o3z(d){var x,w,v,u,t=y.N,s=A.nlY(d,T.fJ(d.a.c.d,t)),r=T.fJ(d.a.c.d,t).gag(0)===0
t=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
x=B.a([],y.p)
for(w=0;w<3;++w){v=s[w]
u=r?null:v.b
x.push(new E.At(v.a,u,v.c,v.e,!1,K.Nx,null))}return E.ngg(x,new A.kFP(d,s,r),t)},
nlY(d,e){var x,w,v,u=null,t=B.aU(e,y.N),s=t.a!==0&&J.nl(d.a.c.z.a[3],new A.kFR(t)).cJ(0,new A.kFS()),r=d.a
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
return B.a([new E.IE(x,new A.kFT(d,t,s),Y.p4,!1),new E.IE(B.d(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.kFU(d,t,s),A3.BP,!1),new E.IE(B.d(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.kFV(d,t,s),AA.SU,!0)],y.A)},
o3L(d,e,f){return E.mOv(!0,new A.kGQ(f),A.nlY(d,e),f)},
blj(d,e,f,g){var x=0,w=B.aq(y.H),v,u,t,s,r,q,p,o,n,m,l
var $async$blj=B.ar(function(h,i){if(h===1)return B.an(i,w)
for(;;)switch(x){case 0:m=d.a.c.as
l=e.k(0,m==null?null:m.b.a)
if(l){x=3
break}else i=l
x=4
break
case 3:x=5
return B.ae(d.cK(),$async$blj)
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
case 8:d.a.c.iU(e,!g)
x=7
break
case 9:u=d.a.c.p0(e)
m=d.gfq()
t=d.c
t.toString
m=$.aE.CW$.x.v(0,m.b)
if(m==null)m=t
t=d.a.c.b.b
E.mDg(m,new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.kGT(d,u))
x=7
break
case 10:t=d.a.c.b.b
s=new D.e(t).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
t=new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen")
r=B.a([],y.a)
for(q=y.a2,p=0;p<3;++p){o=H.bl[p]
r.push(new E.Ta(new B.N(D.aX(o.b,d.a.c.b.b),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),o.a,A3.BP,q))}x=11
return B.ae(E.nC6(r,t,m,s,y.N),$async$blj)
case 11:n=i
if(d.c!=null&&n!=null)d.a.c.oR(e,n)
x=7
break
case 7:case 1:return B.ao(v,w)}})
return B.ap($async$blj,w)},
kFX(d){return A.o3C(d)},
o3C(d){var x=0,w=B.aq(y.H),v,u,t
var $async$kFX=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v={}
u=d.a.c
t=u.c
v.a=t.a
v.b=t.b
v.c=t.d
v.d=t.e
x=2
return B.ae(d.bdj(new A.kGB(v,d),new A.kGC(v,d),new D.e(u.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$kFX)
case 2:return B.ao(null,w)}})
return B.ap($async$kFX,w)},
o3F(d){return new A.kGF(d)},
obs(d){return new G.a6(new A.lFc(d),null)},
o79(d){var x,w=null,v=d.a.c,u=new D.e(v.b.b).qv(v.Q)
v=d.a.c
x=new D.e(v.b.b).pn(v.Q,!0)
v=d.a.c.b.b
return F.B(B.a([A.ngj(A4.Fw,new A.lac(d),48,new D.e(v).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),F.R(B.J(w,w,w,new B.a4(!0,new G.a6(new A.lad(d,u,x),w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),1),A.ngj(Aw.ST,new A.lae(d),48,new D.e(v).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,w,C.b,C.j,6,w,w)},
o78(d){var x=d.a.c,w=x.w
return d.aGA(new D.e(x.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),d.lq(new A.lab(w,d)))},
o75(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.Q,j=l.hC(k),i=J.kt(7,y.k)
for(x=0;x<7;++x)i[x]=B.U(B.am(k),B.au(k),B.aF(k)+x,0,0,0,0)
w=d.a.c.jd(k)
l=d.a.c
v=l.b.e
u=B_.vv(l)
l=d.c
l.toString
l=B.S(l,C.z)
l=l==null?m:l.gT()
t=(l==null?C.w:l).a1(1)
l=d.c
l.toString
l=E.bv(l)
s=(l==null?$.bt():l).a
l=d.c
l.toString
l=E.bv(l)
r=(l==null?$.bt():l).c
l=d.a.c.b.b
q=new D.e(l).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
p=new D.e(l).gna()
o=E.nfW(m,q,m,u.b,m,new D.e(l).pI(w,v),160*C.i.H(t,1,1.6),u.a,p)
p=r.x
l=s.x
q=y.p
n=B.h(B.a([B.d(new D.e(d.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),m,m,m,m,m,m,m,m,m,p.u(l),m,m,m,m,m),B.d(new D.e(d.a.c.b.b).aZ(v),m,m,m,m,m,m,m,m,m,r.c.u(s.w),m,m,m,m,m),B.d(new D.e(d.a.c.b.b).pj(w,v),m,m,m,m,m,m,m,m,m,p.u(l),m,m,m,m,m)],q),C.v,m,C.b,C.j,4,C.c)
l=B.a([],q)
if(t>1.4)C.d.D(l,B.a([B.Q(o,m,m),n],q))
else l.push(F.B(B.a([o,F.R(n,1)],q),C.h,m,C.b,C.j,18,m,m))
l.push(new G.a6(new A.l9P(d,i,j),m))
l.push(E.T2(B.d(new D.e(d.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),!1,A6.ed,m,A.nnh(d)))
return B.h(l,C.k,m,C.b,C.j,10,C.c)},
o74(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1=a4.a.c,a2=a1.Q,a3=a1.mA(a2)
a1=a4.c
a1.toString
a1=B.S(a1,C.z)
a1=a1==null?a0:a1.gT()
x=(a1==null?C.w:a1).a1(1)>=1.6
if(a3.length===0)return E.bN4(a0,A2.qS,a0,a0,B.d(new D.e(a4.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0))
a1=a4.a.c.pJ(a2,a5)
w=y.p
v=B.a([],w)
for(u=a4.a.c.nt(a2),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a4.a.c.b.b).nK(r)
p=a4.a.c
o=p.b.b
n=o===H.ao?"\u060c ":" \xb7 "
p=new D.e(o).aZ(p.hC(a2)[B.b7(r)-1])
o=B.a([],w)
for(m=C.d.gaO(a3),l=new B.m3(m,new A.l9N(r));l.B();){k=m.gF()
j=a4.a.c.b.b
i=k.a
h=D.aX(i[3],j)
j=new D.e(j).fV(i[5])
g=new D.e(a4.a.c.b.b).fV(i[1])
f=a4.a.c
e=f.b.b===H.ao?"\u060c ":" \xb7 "
f=f.ca(i[4])
d=x?"\n"+new D.e(a4.a.c.b.b).aZ(i[1]-i[5]):""
i=x?a0:new B.N(new D.e(a4.a.c.b.b).aZ(i[1]-i[5]),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
o.push(new E.L4(new B.N(h,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),new B.N(j+"\u2013"+g+e+f+d,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),a0,i,a0,!1,!1,a0,a0,!1,a0,K.a0A,a0))}v.push(new E.a67(r,new B.N(q+n+p,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),B.h(o,C.k,a0,C.b,C.j,0,C.c),!1,a0,a0))}return E.nfK(v,a1,B8.dK,!0,new A.l9O(a4,a2),y.k)},
l9Q(d){var x=0,w=B.aq(y.H),v,u,t
var $async$l9Q=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=new B.ak(null,y.cd)
x=2
return B.ae(d.bdj(new A.l9S(d,v),new A.l9T(d,v),new D.e(d.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$l9Q)
case 2:u=f
t=d.c
if(t!=null&&u===!0)E.mDg(t,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)
return B.ao(null,w)}})
return B.ap($async$l9Q,w)},
nnh(d){return new A.l9U(d)},
o76(d){return new A.l9V(d)},
la5(d){var x=0,w=B.aq(y.H),v,u
var $async$la5=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=d.c
u.toString
x=2
return B.ae(E.cla(new A.la8(d),u,!0,y.y),$async$la5)
case 2:v=f
if(d.c!=null&&v===!0){u=d.a.c
u.f=!1
u.fg(H.bk)}return B.ao(null,w)}})
return B.ap($async$la5,w)},
o77(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="System",f="Standard",e="Fieldwork Studio",d="Weekly target",a0="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a1="Wochenziel",a2=a5.a.c.b,a3=a2.b,a4=new D.e(a3).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a3=new D.e(a3).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a2.a
w=B.a([],y.J)
for(v=y.D,u=0;u<3;++u){t=L.iB[u]
s=new D.e(a5.a.c.b.b)
w.push(new E.pE(t,[s.j(g,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",g),s.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),s.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][t.a],v))}a3=E.aJD(w,a3,new A.la_(a2),x,y.h)
x=a5.a.c.b.b
w=new D.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
v=a2.d
if(v==null)v=0
s=y.db
x=B.a([new E.pE(0,new D.e(x).j(g,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",g),s)],y.Y)
for(r=[1,1.5,2],u=0;u<3;++u){q=r[u]
p=new D.e(a5.a.c.b.b)
o=p.dI(C.i.a3(q*100))
n=o+"%"
x.push(new E.pE(q,p.j(n,o+"\u066a",n,o+"\xa0%"),s))}x=E.aJD(x,w,new A.la0(a2),v,y.i)
w=new D.e(a5.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
v=a2.b
s=B.a([],y.V)
for(r=y.K,u=0;u<4;++u){m=H.i9[u]
s.push(new E.pE(m,m.c,r))}w=E.aJD(s,w,new A.la1(a2),v,y.X)
v=new D.e(a5.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte")
s=a5.c
s.toString
s=E.bv(s)
if(s==null)s=$.bt()
r=a5.a.c.b.b
p=y.Z
n=y.p
l=B.h(B.a([new A.a_e(a4,h),a3,x,w,E.aJD(B.a([new E.pE(X.xd,new D.e(r).j(f,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",f),p),new E.pE(A0.o_,new D.e(r).j("Comfortable","\u0645\u0631\u064a\u062d\u0629","\u3086\u3063\u305f\u308a","Komfortabel"),p),new E.pE(X.hK,new D.e(r).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),p)],y.Q),v,a5.a.d,s.e,y.by)],n),C.k,h,C.b,C.j,12,C.c)
s=a5.a.c
v=new D.e(s.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
s=B.d(s.d0("maya"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
p=a5.a.c
r=B.d(new D.e(p.b.b).j(e,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",e),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
s=E.D4(!1,h,E.nfM(h,p.d0("maya"),36),h,h,h,h,r,s,h)
r=B.d(new D.e(a5.a.c.b.b).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
r=B.a([s,E.D4(!0,h,B0.FA,A.o76(a5),h,!1,h,h,r,h)],n)
s=a5.a.c.b.b
p=new D.e(s).j(d,a0,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a1)
w=new D.e(s).j(d,a0,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a1)
x=a2.e
w=E.nfY(55,new A.la2(a2),new A.la3(a5),w,(x/60-5)/55)
x=E.hfk(new D.e(s).aZ(x),0)
s=new D.e(a5.a.c.b.b).aZ(300)
a3=new D.e(a5.a.c.b.b).aZ(3600)
a4=a5.c
a4.toString
a4=E.bv(a4)
if(a4==null)a4=$.bt()
k=a5.c
k.toString
k=E.bv(k)
if(k==null)k=$.bt()
j=B.h(B.a([new A.a_e(p,h),E.bbu(F.B(B.a([w,F.R(new B.a4(!0,B.h(B.a([x,B.d(s+" \u2013 "+a3,h,h,h,h,h,h,h,h,h,a4.c.x.u(k.a.x),h,h,h,h,h)],n),C.v,h,C.b,C.j,6,C.c),h),1)],n),C.h,h,C.b,C.j,20,h,h),V.b4)],n),C.k,h,C.b,C.j,0,C.c)
k=a5.a.c.b.b
a4=new D.e(k).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
k=new D.e(k).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio.")
a3=a5.c
a3.toString
a3=E.bv(a3)
if(a3==null)a3=$.bt()
x=a5.c
x.toString
x=E.bv(x)
if(x==null)x=$.bt()
i=B.h(B.a([new A.a_e(a4,h),E.IC(B.d(k,h,h,h,h,h,h,h,h,h,a3.c.d.u(x.a.at),h,h,h,h,h),h,h,!1)],n),C.k,h,C.b,C.j,0,C.c)
return a5.aGA(new D.e(a5.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),new G.a6(new A.la4(l,new A.IQ(v,r,16,h),j,i),h))},
nnN(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gT()
if((x==null?C.w:x).a1(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
o9l(d){return d.aGB(new D.e(d.a.c.b.b).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),d.lq(new A.loF(d)),B.a([E.wE(Ak.BN,null,d.gis(),null,null,new D.e(d.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new G.co(d.giM(),d.z)],y.p))},
o8a(d,e,f,g){var x=null,w=new A.lgi(d),v=new A.lgj()
return B.h(B.a([v.$2(new A.a_e(e.c,x),new A.a_e(f.c,x)),v.$3$level(B.jp(new G.co(w.$1(e),d.x),x,x,x),w.$1(f),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
o8y(d,e){var x,w,v=null,u=d.c
u.toString
x=E.bv(u)
if(x==null)x=$.bt()
u=d.c
u.toString
w=B.aC(u,!0)
if(E.bv(u)==null)$.bt()
u=d.c
u.toString
if(E.bv(u)==null)$.bt()
return w.dS(M.uJ(v,v,x.a.gqU(),v,v,new A.lhb(x,e),v,v,!0,v,1,!1,new M.cf(1,650),v,v,v,1400,y.N))},
o9_(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jq("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj9()
v=B.aM(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lku(j),v),v.l("b4.E"))
w=d.c
w.toString
w=E.bv(w)
t=(w==null?$.bt():w).a
w=d.c
w.toString
w=E.bv(w)
s=(w==null?$.bt():w).c
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gT()
q=(w==null?C.w:w).a1(1)
w=new A.lkt(d,j,s,x,t)
v=C.i.H(q,1,1.5)
p=d.a
p=B.d(x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
if(x)o=t.ch.d3()>0.4?t.j5(K.er):t.j4(K.el)
else o=t.at
n=y.p
o=F.B(B.a([new E.tI(x,l,8*v,AO.nt),new F.at(1,C.T,new E.ID(p,o,1,AP.mo),l)],n),C.h,l,C.b,C.j,8,l,l)
v=d.a
if(k)k=w.$1(v.c.a.e.$0())
else{k=v.c.jF(C.eD)
k=O.lr(new A.lkv(w),d.a.c.a.e.$0(),k,y.k)}w=i==null?l:i.a
v=t.gyJ()
if(x)p=t.ch.d3()>0.4?t.j5(K.er):t.j4(K.el)
else p=t.at
m=d.c
m.toString
m=M.bR(m)!==N.a9?C.ac:C.h0
p=B.a([M.fr(new A.lkw(x,d,i,s),l,C.dT,m,new G.aw(w,y.cb),l,new B.jK(v,p),y.d1)],n)
if(x)p.push(B.d(d.a.c.ca(i.d)+A.nnN(d)+new D.e(d.a.c.b.b).oD(j.a),l,l,l,l,l,l,l,l,l,s.f.u(t.gyJ()),l,l,l,l,l))
else{if(r!=null){w=r.a
w=w[1]===H.lk&&w[3]==="maya"}else w=!1
if(w){w=d.a.c
p.push(B.d(new D.e(w.b.b).lf(r,w.d0(r.a[3])),l,l,l,l,l,l,l,l,l,s.f.u(t.ax),l,l,l,l,l))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.f.u(t.gyJ()),l,l,l,l,l))}return new G.co(E.bbu(new G.a6(new A.lkx(x,d,q,u,new A.lky(x,d,q,u),E.IC(B.h(B.a([o,k,B.h(p,C.k,l,C.b,C.j,2,C.c)],n),C.k,l,C.cQ,C.j,8,C.c),AN.lj,AC.Ry,x)),l),Z.aW),L.iR)},
o82(d){var x,w,v,u=d.c
u.toString
u=E.bv(u)
if(u==null)u=$.bt()
x=d.c
x.toString
x=E.bv(x)
if(x==null)x=$.bt()
w=$.du()
v=B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0)
return E.bbu(new G.a6(new A.lgg(d,d.a.c.jd(v),d.a.c.hC(v),new A.lgh(x.c,u.a,d)),null),Z.aW)},
o8f(d,e){var x,w,v,u,t=null,s=d.c
s.toString
s=E.bv(s)
if(s==null)s=$.bt()
x=d.a.c
w=x.z.a[4]
w=w==null?t:w.b
v=e.a
u=w===v
x=B.a([D.aX(e.b,x.b.b),x.ca(e.d)],y.s)
if(u)x.push(new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"))
return M.bH(t,!1,new A.lgz(e,s.a,d,u),e.y,t,!0,t,!0,t,t,!1,new G.aw("plan-"+v,y.O),!0,C.r,!1,t,t,t,new A.lgA(d,e),t,N.ev,!1,t,C.d.aE(x,", "),t,t,t,t)},
nnB(d,e,f,g,h,i,j){var x,w,v,u,t,s=null,r=d.c
r.toString
r=E.bv(r)
x=(r==null?$.bt():r).a
r=d.c
r.toString
r=E.bv(r)
w=(r==null?$.bt():r).c
r=e?20:0
v=f?s:0
if(f)u=e?0:20
else u=s
t=y.p
return B.J(s,s,s,new B.ad(C.N,s,C.a0,C.n,B.a([new B.dj(23,r,s,v,2,u,new B.az(x.ay,!0,s,s),s),new B.n(Aq.nf,F.B(B.a([new B.u(24,20,B.Q(new E.tI(!1,s,9,new G.aw(g,y.O)),s,s),s),F.R(B.h(B.a([B.d(i,s,s,s,s,s,s,s,s,s,w.x.d7(At.a4),s,s,s,s,s),B.d(j,s,s,s,s,s,s,s,s,s,w.e.u(x.at),s,s,s,s,s),B.d(h,s,s,s,s,s,s,s,s,s,w.f,s,s,s,s,s)],t),C.k,s,C.b,C.j,2,C.c),1)],t),C.v,s,C.b,C.j,12,s,s),s)],t),s),!0,s,s,s,s,s,!0,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,i+", "+j+", "+h,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)},
mxt(d){var x=0,w=B.aq(y.l),v
var $async$mxt=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae($.nI6(),$async$mxt)
case 3:v=new A.bMq(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$mxt,w)},
mSQ(d){return AE.Ae(new A.lNC(d),C.ac,null,C.ac,y.H)},
ccm:function ccm(d,e,f){this.c=d
this.d=e
this.a=f},
ccr:function ccr(){var _=this
_.e=_.d=$
_.c=_.a=null},
kHL:function kHL(d){this.a=d},
kHM:function kHM(d){this.a=d},
kHR:function kHR(d){this.a=d},
kHS:function kHS(d){this.a=d},
kIB:function kIB(d,e){this.a=d
this.b=e},
kIy:function kIy(d,e,f){this.a=d
this.b=e
this.c=f},
kI_:function kI_(d){this.a=d},
kHX:function kHX(d){this.a=d},
kHY:function kHY(d,e){this.a=d
this.b=e},
kHZ:function kHZ(d,e){this.a=d
this.b=e},
kI9:function kI9(d,e){this.a=d
this.b=e},
kIk:function kIk(d,e){this.a=d
this.b=e},
kIs:function kIs(d,e){this.a=d
this.b=e},
kIt:function kIt(d,e){this.a=d
this.b=e},
kIu:function kIu(d,e){this.a=d
this.b=e},
kIv:function kIv(d,e){this.a=d
this.b=e},
kIw:function kIw(d,e){this.a=d
this.b=e},
kIx:function kIx(d){this.a=d},
bSd:function bSd(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
i1u:function i1u(d,e){this.a=d
this.b=e},
i1t:function i1t(d,e){this.a=d
this.b=e},
i1s:function i1s(d,e,f){this.a=d
this.b=e
this.c=f},
i1p:function i1p(d,e){this.a=d
this.b=e},
i1o:function i1o(d,e){this.a=d
this.b=e},
i1q:function i1q(d){this.a=d},
i1r:function i1r(d,e){this.a=d
this.b=e},
dIC:function dIC(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
jW1:function jW1(d){this.a=d},
cci:function cci(d,e){this.a=d
this.b=e},
kHG:function kHG(d){this.a=d},
kHF:function kHF(d){this.a=d},
kHC:function kHC(d){this.a=d},
kHz:function kHz(d){this.a=d},
kHw:function kHw(d){this.a=d},
kHp:function kHp(d){this.a=d},
kHo:function kHo(d,e){this.a=d
this.b=e},
kHi:function kHi(){},
kHh:function kHh(d,e){this.a=d
this.b=e},
kHe:function kHe(d,e){this.a=d
this.b=e},
kHj:function kHj(d){this.a=d},
kGI:function kGI(d){this.a=d},
kGL:function kGL(){},
kH7:function kH7(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kGZ:function kGZ(d){this.a=d},
kGV:function kGV(d){this.a=d},
kH_:function kH_(d){this.a=d},
kH0:function kH0(d,e){this.a=d
this.b=e},
kGU:function kGU(d,e){this.a=d
this.b=e},
kFP:function kFP(d,e,f){this.a=d
this.b=e
this.c=f},
kFO:function kFO(d,e){this.a=d
this.b=e},
kFR:function kFR(d){this.a=d},
kFS:function kFS(){},
kFT:function kFT(d,e,f){this.a=d
this.b=e
this.c=f},
kFU:function kFU(d,e,f){this.a=d
this.b=e
this.c=f},
kFV:function kFV(d,e,f){this.a=d
this.b=e
this.c=f},
kGQ:function kGQ(d){this.a=d},
kGT:function kGT(d,e){this.a=d
this.b=e},
kGF:function kGF(d){this.a=d},
kGC:function kGC(d,e){this.a=d
this.b=e},
kGw:function kGw(d,e){this.a=d
this.b=e},
kGl:function kGl(d,e){this.a=d
this.b=e},
kGd:function kGd(d,e){this.a=d
this.b=e},
kGm:function kGm(d,e){this.a=d
this.b=e},
kG9:function kG9(d,e){this.a=d
this.b=e},
kGn:function kGn(d,e){this.a=d
this.b=e},
kG8:function kG8(d,e){this.a=d
this.b=e},
kGo:function kGo(d,e){this.a=d
this.b=e},
kG7:function kG7(d,e){this.a=d
this.b=e},
kGB:function kGB(d,e){this.a=d
this.b=e},
kGx:function kGx(d,e){this.a=d
this.b=e},
kGy:function kGy(d,e,f){this.a=d
this.b=e
this.c=f},
kGp:function kGp(d){this.a=d},
bZB:function bZB(d,e,f){this.c=d
this.d=e
this.a=f},
iYU:function iYU(d){this.a=d},
iYT:function iYT(d,e,f){this.a=d
this.b=e
this.c=f},
lFc:function lFc(d){this.a=d},
lac:function lac(d){this.a=d},
lad:function lad(d,e,f){this.a=d
this.b=e
this.c=f},
lae:function lae(d){this.a=d},
lab:function lab(d,e){this.a=d
this.b=e},
laa:function laa(d,e){this.a=d
this.b=e},
la9:function la9(d){this.a=d},
l9P:function l9P(d,e,f){this.a=d
this.b=e
this.c=f},
l9O:function l9O(d,e){this.a=d
this.b=e},
l9N:function l9N(d){this.a=d},
l9U:function l9U(d){this.a=d},
l9T:function l9T(d,e){this.a=d
this.b=e},
l9S:function l9S(d,e){this.a=d
this.b=e},
l9R:function l9R(d,e){this.a=d
this.b=e},
l9V:function l9V(d){this.a=d},
la8:function la8(d){this.a=d},
la6:function la6(d){this.a=d},
la7:function la7(d){this.a=d},
la_:function la_(d){this.a=d},
l9Z:function l9Z(d,e){this.a=d
this.b=e},
la0:function la0(d){this.a=d},
l9Y:function l9Y(d,e){this.a=d
this.b=e},
la1:function la1(d){this.a=d},
l9X:function l9X(d,e){this.a=d
this.b=e},
la3:function la3(d){this.a=d},
la2:function la2(d){this.a=d},
l9W:function l9W(d,e){this.a=d
this.b=e},
la4:function la4(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aTb:function aTb(d,e){this.c=d
this.a=e},
cda:function cda(){this.d=$
this.c=this.a=null},
laG:function laG(d){this.a=d},
lav:function lav(d){this.a=d},
lao:function lao(d,e){this.a=d
this.b=e},
law:function law(d){this.a=d},
lan:function lan(d,e){this.a=d
this.b=e},
lax:function lax(d){this.a=d},
lam:function lam(d,e){this.a=d
this.b=e},
dix:function dix(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
ie0:function ie0(){},
ie1:function ie1(){},
ie_:function ie_(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
idX:function idX(d,e){this.a=d
this.b=e},
idY:function idY(d,e){this.a=d
this.b=e},
idZ:function idZ(d,e){this.a=d
this.b=e},
loF:function loF(d){this.a=d},
lnT:function lnT(d){this.a=d},
lmi:function lmi(){},
lmj:function lmj(d){this.a=d},
lmk:function lmk(d){this.a=d},
lmv:function lmv(d,e){this.a=d
this.b=e},
lmG:function lmG(d,e){this.a=d
this.b=e},
loi:function loi(){},
lgi:function lgi(d){this.a=d},
lgj:function lgj(){},
lhb:function lhb(d,e){this.a=d
this.b=e},
lku:function lku(d){this.a=d},
lky:function lky(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lkF:function lkF(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lkz:function lkz(d){this.a=d},
lkE:function lkE(d){this.a=d},
lkB:function lkB(d){this.a=d},
lkA:function lkA(d){this.a=d},
lkC:function lkC(d){this.a=d},
lkD:function lkD(){},
lkt:function lkt(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lkv:function lkv(d){this.a=d},
lkw:function lkw(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lkx:function lkx(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lgh:function lgh(d,e,f){this.a=d
this.b=e
this.c=f},
lgg:function lgg(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lgA:function lgA(d,e){this.a=d
this.b=e},
lgz:function lgz(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
edQ:function edQ(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lvO:function lvO(){},
bmO:function bmO(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lBg:function lBg(){},
lA6:function lA6(d,e,f){this.a=d
this.b=e
this.c=f},
lA5:function lA5(d,e){this.a=d
this.b=e},
lA7:function lA7(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lA3:function lA3(d,e){this.a=d
this.b=e},
lA4:function lA4(d){this.a=d},
lAX:function lAX(d){this.a=d},
lA8:function lA8(d){this.a=d},
lA9:function lA9(d){this.a=d},
lAa:function lAa(d){this.a=d},
lBS:function lBS(d){this.a=d},
lBx:function lBx(d,e){this.a=d
this.b=e},
lBy:function lBy(d){this.a=d},
lzC:function lzC(d){this.a=d},
lyv:function lyv(d){this.a=d},
lyI:function lyI(d){this.a=d},
lyw:function lyw(d){this.a=d},
lyx:function lyx(d){this.a=d},
lyT:function lyT(d){this.a=d},
a_e:function a_e(d,e){this.c=d
this.a=e},
i8c:function i8c(d){this.a=d},
IQ:function IQ(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
bMq:function bMq(d,e){this.c=d
this.a=e},
e3n:function e3n(d){var _=this
_.d=$
_.e=!1
_.f=d
_.c=_.a=null},
ksV:function ksV(d){this.a=d},
ksW:function ksW(d,e){this.a=d
this.b=e},
ksU:function ksU(d,e){this.a=d
this.b=e},
ksT:function ksT(d,e,f){this.a=d
this.b=e
this.c=f},
ksX:function ksX(d,e){this.a=d
this.b=e},
ksR:function ksR(d){this.a=d},
ksS:function ksS(d){this.a=d},
ksQ:function ksQ(d,e){this.a=d
this.b=e},
ksP:function ksP(d){this.a=d},
ksO:function ksO(d){this.a=d},
lNC:function lNC(d){this.a=d},
cfk:function cfk(d,e,f){this.c=d
this.d=e
this.a=f},
e47:function e47(){},
kvB:function kvB(d){this.a=d},
e3o:function e3o(d){this.a=d},
cVZ(d,e,f,g,h){return new E.T8(d,h,e,g,f,null)},
cVq:function cVq(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h},
ngj(d,e,f,g){return new A.cWg(d,g,e,f,null)},
cWg:function cWg(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.f=f
_.x=g
_.a=h},
hgr:function hgr(d,e,f){this.a=d
this.b=e
this.c=f},
mOy(d,e,f,g,h,i){return new E.ZJ(g,h,i,d,e,null,f,null)}},I,E,K,AG,D,O,AH,AI,L,AJ,AK,A9,AL,Aa,H,Z,AM,Ab,Ac,Q,Ad,U,AN,AO,AP,Ae,Af,AQ,AR,M,R,P,AS,Ag,AT,Ah,AU,A_,Ai,AV,AW,AX,N,F,AY,V,AZ,B_,B0,W,B1,B2,Aj,B3,Ak,Al,Am,B4,B5,B6,A0,B7,B8,A1,B9,Ba,Bb,Bc,X,An,Ao
J=c[1]
B=c[0]
C=c[2]
Ap=c[1008]
Aq=c[773]
A2=c[1011]
Ar=c[133]
As=c[933]
At=c[362]
G=c[352]
S=c[804]
A3=c[925]
Au=c[1027]
Av=c[1018]
A4=c[1033]
Aw=c[1034]
Ax=c[399]
A5=c[776]
Y=c[1024]
Ay=c[175]
Az=c[1041]
AA=c[1043]
T=c[351]
AB=c[984]
A6=c[410]
AC=c[1062]
A7=c[1053]
A8=c[1069]
AD=c[1055]
AE=c[345]
AF=c[1105]
A=a.updateHolder(c[53],A)
I=c[1106]
E=c[82]
K=c[932]
AG=c[425]
D=c[240]
O=c[230]
AH=c[176]
AI=c[304]
L=c[948]
AJ=c[273]
AK=c[257]
A9=c[381]
AL=c[212]
Aa=c[320]
H=c[945]
Z=c[507]
AM=c[300]
Ab=c[343]
Ac=c[447]
Q=c[211]
Ad=c[951]
U=c[203]
AN=c[980]
AO=c[977]
AP=c[978]
Ae=c[979]
Af=c[962]
AQ=c[736]
AR=c[346]
M=c[338]
R=c[326]
P=c[363]
AS=c[954]
Ag=c[1006]
AT=c[1001]
Ah=c[250]
AU=c[432]
A_=c[375]
Ai=c[553]
AV=c[301]
AW=c[961]
AX=c[202]
N=c[355]
F=c[350]
AY=c[263]
V=c[372]
AZ=c[228]
B_=c[222]
B0=c[975]
W=c[201]
B1=c[327]
B2=c[963]
Aj=c[989]
B3=c[981]
Ak=c[982]
Al=c[490]
Am=c[616]
B4=c[331]
B5=c[462]
B6=c[987]
A0=c[993]
B7=c[113]
B8=c[627]
A1=c[998]
B9=c[999]
Ba=c[604]
Bb=c[1015]
Bc=c[167]
X=c[959]
An=c[310]
Ao=c[374]
A.ccm.prototype={
p(){return new A.ccr()}}
A.ccr.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aX(x.as.b.b,w)
v=this.d=new F.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
giW(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aX(x.as.b.c,w)
v=this.e=new F.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
m(){var x=this.gee(),w=$.a3()
x.k1$=w
x.id$=0
x=this.giW()
x.k1$=w
x.id$=0
this.R()},
ceV(){var x=this,w=null,v=x.a
if(v.c.a.c.jO(v.d).length===0)return E.bN4(w,Av.wO,w,w,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.qY(v.c.a.c,v.d,new A.kHL(x),new A.kHM(x),L.lf,w)},
b3I(){return new AX.tm(new A.kHR(this),new A.kHS(this),null)},
cf(){var x=0,w=B.aq(y.H),v=this
var $async$cf=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cK(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fi(null)
return B.ao(null,w)}})
return B.ap($async$cf,w)},
h(d){return new B.bu(new A.kIB(this,d),null,this.a.c.a.c,null)}}
A.bSd.prototype={
h(d){var x=this,w=null,v=x.d,u=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),t=x.c,s=x.e,r=B.d(t.fV(s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return E.D4(!1,w,A2.qS,new A.i1u(x,d),v+", "+t.fV(s),w,w,r,u,w)}}
A.dIC.prototype={
h(d){var x,w,v,u=null,t=this.c,s=t.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),r=B.a([],y._)
for(x=y.cy,w=0;w<3;++w){v=L.jc[w]
r.push(new E.T9(v,new B.N([t.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),t.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),t.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][v.a],u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x))}return E.ng5(!0,this.e,r,s,this.d,y.W)}}
A.cci.prototype={
a9(){return"_TaskAction."+this.b}}
A.bZB.prototype={
h(d){return new G.a6(new A.iYU(this),null)}}
A.aTb.prototype={
p(){return new A.cda()}}
A.cda.prototype={
gcc(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.du()
v=O.ut(x.i(0,B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gcc()
x.k1$=$.a3()
x.id$=0
this.R()},
h(d){return new B.bu(new A.laG(this),null,this.gcc(),null)}}
A.dix.prototype={
h(d){var x,w=E.bv(d)
if(w==null)w=$.bt()
x=w.a
x=x.ch.d3()>0.4?x.j5(K.er):x.j4(K.el)
return AM.i2(E.IC(new G.a6(new A.ie_(this,w.c.x.u(x),C.q.cs(C.d.aM(this.e,480,new A.ie0())+479,480)*480,new A.ie1()),null),null,Am.yJ,!0),1.3,0)}}
A.edQ.prototype={
h(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=E.bv(a5)
if(a4==null)a4=$.bt()
x=$.du()
w=B.U(B.am(x),B.au(x),B.aF(x)+(1-B.b7(x)),0,0,0,0)
x=this.d
v=C.q.cs(C.d.aM(x,480,new A.lvO())+479,480)*480
u=this.c
t=u.aZ(v)
s=a4.c.x
r=a4.a
q=r.ch
p=y.p
t=F.B(B.a([B.d(t,a3,a3,a3,a3,a3,a3,a3,a3,a3,s.u(q.d3()>0.4?r.j5(K.er):r.j4(K.el)),a3,a3,a3,a3,a3),F.R(new B.az(r.gyJ().C(0.3),!0,Ai.lS,a3),1)],p),C.co,a3,C.b,C.j,6,a3,a3)
o=B.a([],p)
for(x=G.a_(x,0,y.q),n=J.P(x.a),x=x.b,m=new G.a0(n,x),l=y.O,k=this.e,j=r.p4,i=u.a===H.ao,h=j==null;m.B();){g=m.c
g=g>=0?new B.v(x+g,n.gF()):B.M(B.X())
f=g.a
e=g.b
g=B.U(B.am(w),B.au(w),B.aF(w)+f,0,0,0,0)
g=u.gct()[B.b7(g)-1]
d=u.aZ(e)
a0=""+f
a1="today-day-slot-"+a0
if(e===0){if(h)a2=q.d3()>0.4?r.j5(K.of):r.j4(As.nz)
else a2=j
a1=new B.u(16,2,new B.az(a2.C(0.7),!0,a3,a3),new G.aw(a1,l))}else a1=new E.bMT(e/v,12,1,C.x,16,a3,new G.aw(a1,l))
if(k){a2=B.U(B.am(w),B.au(w),B.aF(w)+f,0,0,0,0)
a2=(i?H.ci[B.b7(a2)-1]:u.gct()[B.b7(a2)-1])[0]}else{a2=B.U(B.am(w),B.au(w),B.aF(w)+f,0,0,0,0)
a2=i?H.ci[B.b7(a2)-1]:u.gct()[B.b7(a2)-1]}a0=B.h(B.a([new F.bo(1,C.a8,new B.a7(Ax.bh,a3,a3,a1,a3),a3),new B.N(a2,a3,s.u(q.d3()>0.4?r.j5(K.er):r.j4(K.el)),a3,a3,a3,a3,a3,a3,a3,1,a3,a3,a3,a3,a3,new G.aw("today-day-label-"+a0,l))],p),C.h,a3,C.b,C.j,4,C.c)
o.push(new F.bo(1,C.a8,new B.df(new B.h4(a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,g+", "+d,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.o,a3,a3,a3,a3),!1,!1,a3,!0,!1,a0,a3),a3))}return E.IC(B.h(B.a([t,F.R(F.B(o,C.k,a3,C.b,C.j,0,a3,a3),1)],p),C.k,a3,C.b,C.j,0,C.c),L.iS,AF.avB,!0)}}
A.bmO.prototype={
gfq(){var x=this.d
return x===$?this.d=AH.Af(new A.lBg()):x},
m(){var x=this.e
x.k1$=$.a3()
x.id$=0
this.R()},
bdj(d,e,f,g){var x,w=this.c
w.toString
w=B.a2(w,C.ab,y.w).w
x=this.c
if(w.a.a<600){x.toString
w=E.mW3(new A.lA6(e,d,g),x,f,g)}else{x.toString
w=E.cla(new A.lA7(this,d,f,e,g),x,!1,g)}return w},
Ob(d){var x=B.aY()===C.bQ||B.aY()===C.b0,w=this.c
w.toString
return AJ.io(w,new B.cF(d,!x,!1,!1,x,C.aO),!1)},
cK(){var x=0,w=B.aq(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cK=B.ar(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghZ())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.cla(new A.lAX(r),p,!0,y.y),$async$cK)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jH()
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
case 5:case 1:return B.ao(v,w)
case 2:return B.an(t.at(-1),w)}})
return B.ap($async$cK,w)},
bA(d){return this.bjp(d)},
bjp(d){var x=0,w=B.aq(y.H),v,u=this,t
var $async$bA=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cK(),$async$bA)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fi(null)
x=6
return B.ae($.aE.gpB(),$async$bA)
case 6:case 5:if(u.c!=null)u.a.c.fg(d)
case 1:return B.ao(v,w)}})
return B.ap($async$bA,w)},
dz(d){return this.cCr(d)},
cCr(d){var x=0,w=B.aq(y.H),v=this,u,t
var $async$dz=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cK(),$async$dz)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fi(d)
return B.ao(null,w)}})
return B.ap($async$dz,w)},
hz(){var x,w=this,v=w.a.c
if(v.f){v=v.as
v=(v==null?null:v.ghZ())===!0&&w.a.c.jH()}else v=!1
if(v){AL.wP()
v=w.gfq()
x=w.c
x.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=x
E.mDg(v,new D.e(w.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
eo(){var x=0,w=B.aq(y.H),v=this,u
var $async$eo=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bA(H.bk),$async$eo)
case 2:if(v.c!=null&&v.a.c.r===H.bk){u=v.a.c
u.fg(H.bk)
u.CW=0
u.W()}return B.ao(null,w)}})
return B.ap($async$eo,w)},
ic(){var x=0,w=B.aq(y.H),v,u=this,t,s
var $async$ic=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:s=u.a.c
if(!s.f||u.r||s.CW!=null){x=1
break}s=u.c
s.toString
x=3
return B.ae(E.cla(new A.lBS(u),s,!1,y.ch),$async$ic)
case 3:t=e
if(u.c!=null)if(t!=null)t.b.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$ic,w)},
giM(){var x=this.a.c.b.b,w=new D.e(x).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
x=x===H.ao?"\u060c ":" \xb7 "
return E.wE(Al.jI,null,this.glc(),null,null,w+x+this.Ob(C.f9))},
lq(d){var x,w,v=null,u=this.a.c
switch(u.y.a){case 1:u=d.$0()
break
case 2:u=u.b.b
x=B.d(new D.e(u).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=B.d(new D.e(u).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=this.c
w.toString
w=B.d(M.T(w).gi0(),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=new A.cVq(x,u,this.a.c.ge_(),w,v)
u=w
break
case 0:u=B.J(v,v,v,I.eRb,!0,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,new D.e(u.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen"),v,v,!0,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)
break
default:u=v}return u},
h(d){return new B.bu(new A.lzC(this),null,this.a.c,null)},
aGB(d,e,f){var x,w=null,v=B.d(d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
v=E.cV9(f==null?B.a([this.giM()],y.p):f,!1,w,v)
x=this.c
x.toString
x=B.a2(x,C.ab,y.w).w.a.a
if(x>=1024)x=32
else x=x>=600?24:12
return A.cVZ(new B.a7(C.N,w,1,new B.t(new B.E(0,1200,0,1/0),new B.n(new B.K(x,24,x,24),e,w),w),w),w,!0,!0,v)},
aGA(d,e){return this.aGB(d,e,null)}}
A.a_e.prototype={
h(d){return new G.a6(new A.i8c(this),null)}}
A.IQ.prototype={
h(d){return B.h(B.a([new A.a_e(this.c,null),E.nfZ(this.d,this.e,null)],y.p),C.k,null,C.b,C.j,0,C.c)}}
A.bMq.prototype={
p(){return new A.e3n(new B.ak(null,y.t))}}
A.e3n.prototype={
gfG(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oY()
w=O.uN(x,v.a.c,$.nHk())
w.dn()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfG().m()
this.R()},
h(d){return new B.bu(new A.ksV(this),null,this.gfG().b,null)}}
A.cfk.prototype={
p(){var x=null,w=y.z
return new A.bmO(new F.cA(V.bu,$.a3()),new B.ak(x,y.bs),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
A.e47.prototype={
mW(d){return C.d.co(L.ib,new A.kvB(d))},
f6(d){return this.czV(d)},
czV(d){var x=0,w=B.aq(y.cr),v
var $async$f6=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=d.ghQ()==="en"?K.a1D:new A.e3o(new D.e(B7.hcU(d.ghQ())))
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$f6,w)},
mK(d){return!1}}
A.e3o.prototype={
a25(d){return this.a.oz(d)}}
A.cVq.prototype={
h(d){var x,w=this,v=null,u=E.bv(d)
if(u==null)u=$.bt()
x=B.a([E.ng7(w.r,w.e,w.f,w.d)],y.p)
return E.mM(d,B.Q(new B.t(AG.jz,new B.n(A9.d1,B.h(x,C.k,v,C.b,C.f,0,C.c),v),v),v,v),u.at.bN,v)}}
A.cWg.prototype={
h(d){var x=E.bv(d)
if(x==null)x=$.bt()
return E.mM(d,this.bAs(d),x.at.U,null)},
bAs(d){var x=null,w=E.bv(d)
if(w==null)w=$.bt()
return M.bH(x,!1,new A.hgr(this,w.a,w),x,x,!0,x,!1,x,x,!1,x,!0,C.r,!1,x,x,x,this.f,x,N.af,!1,x,this.e,x,x,x,x)}}
var z=a.updateTypes(["y(h5)","T3(c)","~(k7)","bI<~>()","hr(c)","fj(c)","bbp(c,~(),y)","a6()","bbr(c,Y<x>)","kj<m>(c,E)","ZH<~>(b(c))","T8(c)","b8(c,cA,~()?)","ki<a8?>(c,b?)","~(ep)","aJB(c,+comment,opensDay,position(+at,id,person,status,task,text(aW,m,m,dZ?,m,+(m,m,m,m)),y,jb))","~(en)","~(em)","hr(c,E)","T3(c,~(~()))","aTb(c)","~(Te)","~(eQ)","~(eg)","IQ(c,iD<aW>)","b(IQ)","BO(c,jS)","bz(c,W<V>,b?)","Ow(c,e0)","D5(c,bW,W<V>)","L4(c,W<V>,b?)","~()","a6d(b)","a6(c,b?)","~(Gx)","Dp(c,dT,hI)","bbt(c,hB)","aJy(c,b?)","~(qQ)","vw(dJ)","ho(c,b?)","~(bW)"])
A.kHL.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c.c
v.toString
v=E.bv(v)
if(v==null)v=$.bt()
w=w.a.c.c
w.toString
w=E.bv(w)
if(w==null)w=$.bt()
return B.d(e,x,x,x,x,x,x,x,x,x,v.c.x.u(w.a.x),C.a1,x,x,x,x)},
$S:58}
A.kHM.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aX(t[5],u)
x=t[2]
v=v.d0(x)
w=t[0]
return E.cVL(null,x==="maya",e.c,v,t[3],u,w)},
$S:z+15}
A.kHR.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mn(x.d,d)},
$S:1}
A.kHS.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.B(B.a([F.R(E.Ox(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,S.po,x),1),E.wE(AB.pV,x,f,x,x,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.co,x,C.b,C.j,10,x,x)},
$S:z+12}
A.kIB.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bu(new A.kIy(x,v,this.b),null,v,null)},
$S:11}
A.kIy.prototype={
$2(a9,b0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Estimate (minutes)",g="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",f="\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e="Sch\xe4tzung (Minuten)",d=this.a,a0=this.b,a1=d.a.c.a.c.jO(a0.b.a),a2=d.a.c.a.c.x===H.h7,a3=B.a2(this.c,C.ab,y.w).w.a.a>=600,a4=a0.b,a5=a0.c?a0.js(new D.e(d.a.c.a.c.b.b)):C.dI,a6=d.a.c,a7=a6.a.c.b.b,a8=B.d(new D.e(a7).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
a8=E.cV9(C.aE,!1,E.wE(A4.Fw,i,d.git(),i,i,new D.e(a7).j("Back","\u0631\u062c\u0648\u0639","\u623b\u308b","Zur\xfcck")),a8)
if(a2)a6=a3?i:d.b3I()
else{a6=a6.Ob(C.cX)
a7=B.d(new D.e(d.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
a6=E.ngh(E.T2(a7,!1,Y.p4,i,a0.ghZ()?d.a.c.gij():i),a6)}a7=d.a.c.a.c
x=a7.x
a7=a7.b.b
w=y.p
a7=B.a([E.mOA(new A.kHX(d),x.a,B.a([B.d(new D.e(a7).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),B.d(new D.e(a7).pW(a1.length),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)],w))],w)
if(a2){a0=B.a([d.ceV()],w)
if(a3)a0.push(d.b3I())
C.d.D(a7,a0)}else{x=E.hfk(a4.a,0)
v=new D.e(d.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
v=E.Ox(i,!1,d.gee(),!0,i,a5.v(0,"title"),i,i,i,i,i,i,i,v,1,i,!1,new A.kHY(d,a0),i,i,i,i,i,i,S.po,i)
u=new D.e(d.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
u=E.Ox(i,!1,d.giW(),!0,i,i,i,i,i,i,i,i,i,u,5,3,!1,new A.kHZ(d,a0),i,i,i,i,i,i,S.po,i)
t=new D.e(d.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
s=y.s
r=B.a([],s)
for(q=0;q<3;++q)r.push(H.bl[q].a)
p=d.a.c.a.c
o=y.N
r=E.mOt(i,a5.v(0,"project"),i,p.gl0(),t,new A.kI9(a0,a4),r,!0,a4.d,o)
t=d.a.c.a.c.b.b
p=new D.e(t).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=new D.e(t).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=new D.e(t).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder")
s=B.a([],s)
for(q=0;q<5;++q)s.push(H.bT[q].a)
m=d.a.c.a.c
o=E.mOt(t,a5.v(0,"assignee"),n,m.gkZ(),p,new A.kIk(a0,a4),s,!0,a4.e,o)
s=new D.e(d.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.U(2020,1,1,0,0,0,0)
m=B.U(2040,12,31,0,0,0,0)
m=E.nfS($.du(),a5.v(0,"due"),p,s,m,a0.gqV(),a4.f)
s=new D.e(d.a.c.a.c.b.b).j(h,g,f,e)
p=a5.v(0,"estimate")
n=C.q.H(a4.r,5,480)
t=d.a.c.a.c.b.b
l=new D.e(t).j(h,g,f,e)
t=new D.e(t).HE(new D.e(t).j(h,g,f,e),!1)
k=d.a.c.a.c.b.b
s=E.bMI(new B.a7(C.F,i,i,E.ng8(t,new D.e(k).HE(new D.e(k).j(h,g,f,e),!0),480,5,new A.kIs(a0,a4),l,5,n),i),!0,p,i,!1,s,!1)
p=d.a.c.a.c.b.b
n=E.bMI(new A.dIC(new D.e(p),a4.w,new A.kIt(a0,a4),i),!0,i,i,!1,new D.e(p).j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),!1)
p=new D.e(p).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
l=B.a([],w)
for(t=a4.x.a,q=0;q<3;++q){j=H.hU[q]
k=new D.e(d.a.c.a.c.b.b)
l.push(new E.bMx(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][j.a],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),t.k(0,j),new A.kIu(a0,j),i))}t=E.bMI(AV.i4(l,V.au,8,8),!0,i,i,!1,p,!1)
p=d.a.c.a.c.b.b
l=a4.z
p=B.a([E.nfN(!1,B.d(new D.e(p).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),!1,new A.kIv(a0,a4),a4.y),K.Ab,new E.L4(B.d(new D.e(p).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,i,i,i,!1,!1,i,i,l,new A.kIw(a0,a4),K.b3t,i)],w)
if(l){l=d.a.c.a.c.b.b
p.push(new A.bSd(new D.e(l),new D.e(l).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a4.Q,new A.kIx(a0),i))}C.d.D(a7,B.a([new B.a7(C.F,i,i,x,i),v,u,r,o,m,s,n,t,E.IC(B.h(p,C.k,i,C.b,C.j,5,C.c),i,Am.yJ,!1)],w))}return F.pY(!1,A.cVZ(B.h(a7,C.k,i,C.b,C.j,14,C.c),a6,!1,!0,a8),new A.kI_(d),y.cM)},
$S:z+13}
A.kI_.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.kHX.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B6.ly[d]
x.W()
return null},
$S:2}
A.kHY.prototype={
$1(d){return this.b.pi(d,this.a.a.c.a.c.b.b)},
$S:1}
A.kHZ.prototype={
$1(d){return this.b.pd(d,this.a.a.c.a.c.b.b)},
$S:1}
A.kI9.prototype={
$1(d){var x=this.a
x.b=this.b.oV(d)
x.W()
return null},
$S:1}
A.kIk.prototype={
$1(d){var x=this.a
x.b=this.b.oS(d)
x.W()
return null},
$S:1}
A.kIs.prototype={
$1(d){var x=this.a
x.b=this.b.oT(d)
x.W()
return null},
$S:2}
A.kIt.prototype={
$1(d){var x=this.a
x.b=this.b.oU(d)
x.W()
return null},
$S:z+14}
A.kIu.prototype={
$1(d){return this.a.nS(this.b)},
$S:3}
A.kIv.prototype={
$1(d){var x=this.a
x.b=this.b.ns(d)
x.W()
return null},
$S:3}
A.kIw.prototype={
$1(d){var x=this.a
x.b=this.b.nJ(d)
x.W()
return null},
$S:3}
A.kIx.prototype={
$1(d){var x=this.a
x.b=x.b.oW(d)
x.W()
return null},
$S:2}
A.i1u.prototype={
$0(){return this.biD()},
biD(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.e
t.a=new E.Te(C.q.cs(r,60),C.q.a6(r,60))
r=v.b
x=2
return B.ae(E.cla(new A.i1t(t,s),r,!1,y.q),$async$$0)
case 2:u=e
if(r.e!=null&&u!=null)s.f.$1(u)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.i1t.prototype={
$1(d){return new Ah.fj(new A.i1s(this.a,this.b,d),null)},
$S:z+5}
A.i1s.prototype={
$2(d,e){var x,w=null,v=this.b,u=v.d,t=B.d(u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),s=this.a
u=B.Q(E.ngf(1,new A.i1p(s,e),u,s.a),w,w)
v=v.c
x=this.c
return E.bbn(B.a([E.bbh(B.d(v.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,new A.i1q(x)),E.T2(B.d(v.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),!1,w,w,new A.i1r(s,x))],y.p),u,t)},
$S:z+19}
A.i1p.prototype={
$1(d){return this.b.$1(new A.i1o(this.a,d))},
$S:z+21}
A.i1o.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.i1q.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.i1r.prototype={
$0(){var x=this.a.a
B.aC(this.b,!1).aQ(x.a*60+x.b)
return null},
$S:0}
A.jW1.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(d))},
$S:4}
A.kHG.prototype={
$1(d){var x=this.a.f.gba()
return x==null?null:x.iQ()},
$S:90}
A.kHF.prototype={
$1(d){return A.mSQ(new A.kHC(this.a))},
$S:97}
A.kHC.prototype={
$1(d){var x=this.a
return new B.bu(new A.kHz(x),null,x.a.c,null)},
$S:136}
A.kHz.prototype={
$2(d,e){return new G.a6(new A.kHw(this.a),null)},
$S:z+33}
A.kHw.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.wk(new A.kHh(w,x),new A.kHi(),new A.kHj(w),new A.kHo(w,x),454,new A.kHp(w),v,null,y.N)},
$S:z+9}
A.kHp.prototype={
$1(d){if(d==null)this.a.a.c.fi(null)},
$S:62}
A.kHo.prototype={
$1(d){var x=this.a
return x.gfq().rZ(A.o3O(x),this.b)},
$S:7}
A.kHi.prototype={
$1(d){return E.mOw(d,null,y.H)},
$S:z+10}
A.kHh.prototype={
$2(d,e){var x=this.a
return x.gfq().rP(new G.a6(new A.kHe(e,x),null),this.b)},
$S:87}
A.kHe.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.ccm(this.b,x,new G.aw(x,y.O))}return x},
$S:10}
A.kHj.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.cV9(C.aE,!1,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.es&&u.gjx().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.cVZ(A.obs(AY.pG(E.bN4(w,Ap.KE,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,x),!1,!1,!1,u)),w,!1,!1,t)},
$S:z+11}
A.kGI.prototype={
$0(){return A.nlZ(this.a)},
$S:0}
A.kGL.prototype={
$1(d){return d.lk()},
$S:z+2}
A.kH7.prototype={
$0(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=o.a.c.b.b,m=new D.e(n).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
n=E.ng4(new D.e(n).j("Clear","\u0645\u0633\u062d","\u30af\u30ea\u30a2","Leeren"),o.e,m,new A.kGZ(o),new D.e(n).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"))
m=B.a([],y.r)
x=o.a.c
if(!x.e){w=x.b.b
v=new D.e(w).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
x=new D.e(w).dI(x.c.gj6())
m.push(new B.a_P(A.o3F(o),v+" ("+x+")"))}x=o.a.c
w=x.e
x=x.b.b
x=w?new D.e(x).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(x).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen")
m.push(new B.a_P(new A.kH_(o),x))
x=o.a.c
if(x.e)m.push(new B.a_P(x.goB(),new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen")))
x=o.a.c
w=x.e
x=x.b.b
x=w?new D.e(x).oC(q.b.a.a):new D.e(x).oz(q.c.length)
v=o.c
v.toString
v=E.bv(v)
if(v==null)v=$.bt()
u=o.c
u.toString
u=E.bv(u)
if(u==null)u=$.bt()
t=y.p
w=B.a([n,new A.bZB(m,!1,p),B.J(p,p,p,B.d(x,p,p,p,p,p,p,p,p,p,v.c.e.u(u.a.w),p,p,p,p,p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,w,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)],t)
if(o.a.c.e)w.push(new B.a7(C.F,p,1,A.o3z(o),p))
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
w.push(E.bN4(m,p,u,n?A.o3I(o):p,x))}else{m=B.a([],t)
for(x=n.length,r=0;r<n.length;n.length===x||(0,B.H)(n),++r)C.d.D(m,B.a([K.Ab,new B.aJ(new A.kH0(o,n[r]),p)],t))
w.push(E.IC(B.h(m,C.k,p,C.b,C.j,0,C.c),p,C.G,!1))}return B.h(w,C.k,p,C.b,C.j,10,C.c)},
$S:297}
A.kGZ.prototype={
$1(d){var x=this.a.a.c
new A.kGV(d).$1(x.c)
x.W()
return null},
$S:1}
A.kGV.prototype={
$1(d){return d.c=this.a},
$S:z+2}
A.kH_.prototype={
$0(){return this.a.a.c.pk()},
$S:0}
A.kH0.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=y.N,m=this.b,l=m.a
if(!T.fJ(o.a.c.d,n).a.k(0,l)){x=o.a.c.as
w=(x==null?p:x.b.a)===l}else w=!0
x=o.c
x.toString
x=E.bv(x)
v=(x==null?$.bt():x).a
x=w?B.dC(v.fy.C(0.12),v.Q):p
u=w?v.id:C.E
t=o.a.c
s=B.d(D.aX(m.b,t.b.b),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
t=t.ca(m.d)
r=o.a.c.b.b
q=r===H.ao?"\u060c ":" \xb7 "
r=new D.e(r).hK(m.f)
t=B.d(t+q+B.kn(r," ","\xa0"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
r=o.a.c
if(r.e){q=B.b2(T.fJ(r.d,n).a.k(0,l)?Au.tf:Af.p3,p,p,p,p,p,p,p,p,p,p,18,p,p)
r=q}else r=new E.tI(!m.y,p,8,p)
s=F.R(E.D4(!1,p,r,new A.kGU(o,m),p,!1,p,t,s,p),1)
n=B.cs([l],n)
t=o.a.c.b.b
m=new D.e(t).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return B.J(p,p,p,new B.ac(new B.ah(x,p,new B.iE(C.p,new B.as(u,3,C.L,-1),C.p,C.p),p,p,p,p,C.V),C.R,new B.n(I.cgO,F.B(B.a([s,A.o3L(o,n,m+(t===H.ao?"\u060c ":" \xb7 ")+l)],y.p),C.h,p,C.b,C.j,0,p,p),p),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,w,p,p,p,p,p,p,p,p,C.o,p)},
$S:322}
A.kGU.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mG(v.a):x.dz(v)},
$S:0}
A.kFP.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.A)
for(x=J.P(e),w=this.b;x.B();)t.push(w[x.gF()])
return E.mOv(!0,new A.kFO(v,this.c),t,u)},
$S:z+8}
A.kFO.prototype={
$3(d,e,f){var x=new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr")
return E.wE(A5.nK,null,this.b?null:e,f,null,x)},
$S:z+6}
A.kFR.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+0}
A.kFS.prototype={
$1(d){return d.y},
$S:z+0}
A.kFT.prototype={
$0(){return A.blj(this.a,this.b,I.fgi,this.c)},
$S:0}
A.kFU.prototype={
$0(){return A.blj(this.a,this.b,I.fgl,this.c)},
$S:0}
A.kFV.prototype={
$0(){return A.blj(this.a,this.b,I.fgo,this.c)},
$S:0}
A.kGQ.prototype={
$3(d,e,f){return E.wE(A5.nK,null,e,f,null,this.a)},
$S:z+6}
A.kGT.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pg(this.b)
x.z=w.giY()
x.W()
return null},
$S:0}
A.kGF.prototype={
$0(){return A.kFX(this.a)},
$S:8}
A.kGC.prototype={
$1(d){return new Ah.fj(new A.kGw(this.a,this.b),null)},
$S:z+5}
A.kGw.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.b,p=new D.e(q.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status"),o=this.a,n=o.a,m=B.a([],y.P)
for(x=y.aj,w=0;w<3;++w){v=L.j3[w]
u=new D.e(q.a.c.b.b)
m.push(new E.pE(v,[u.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),u.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),u.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][v.a],x))}p=E.aJD(m,p,new A.kGl(o,e),n,y.b3)
n=new D.e(q.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
m=o.b
x=B.a([],y.o)
for(u=y.g,w=0;w<3;++w){v=L.j9[w]
t=new D.e(q.a.c.b.b)
x.push(new E.pE(v,[t.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),t.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),t.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][v.a],u))}u=y.p
m=B.a([p,E.aJD(x,n,new A.kGm(o,e),m,y.B)],u)
n=new D.e(q.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
x=y.s
p=B.a([],x)
for(w=0;w<3;++w)p.push(H.bl[w].a)
t=q.a.c
s=y.N
p=E.mOs(r,r,t.gl0(),n,new A.kGn(o,e),p,r,o.c,s)
t=new D.e(t.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
x=B.a([],x)
for(w=0;w<5;++w)x.push(H.bT[w].a)
return B.h(B.a([new U.hS(m,180,12,r),new U.hS(B.a([p,E.mOs(r,r,q.a.c.gkZ(),t,new A.kGo(o,e),x,r,o.d,s)],u),180,12,r)],u),C.k,r,C.b,C.f,12,C.c)},
$S:126}
A.kGl.prototype={
$1(d){return this.b.$1(new A.kGd(this.a,d))},
$S:z+16}
A.kGd.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kGm.prototype={
$1(d){return this.b.$1(new A.kG9(this.a,d))},
$S:z+17}
A.kG9.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kGn.prototype={
$1(d){return this.b.$1(new A.kG8(this.a,d))},
$S:19}
A.kG8.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kGo.prototype={
$1(d){return this.b.$1(new A.kG7(this.a,d))},
$S:19}
A.kG7.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.kGB.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.a_P(new A.kGx(x,d),new D.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen")),new B.a_P(new A.kGy(this.a,x,d),new D.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"))],y.r)},
$S:1578}
A.kGx.prototype={
$0(){A.nlZ(this.a)
this.b.$0()},
$S:0}
A.kGy.prototype={
$0(){var x=this.b.a.c
new A.kGp(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.kGp.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+2}
A.iYU.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=E.bv(d)
if(j==null)j=$.bt()
x=this.a
w=x.c
v=J.cH(w)
u=v.co(w,new A.iYT(j,d,(e.b-6*(v.gag(w)-1))/v.gag(w)))
t=B.a([],y.j)
for(s=G.a_(w,0,y.F),r=J.P(s.a),s=s.b,q=new G.a0(r,s),x=x.d;q.B();){p=q.c
p=p>=0?new B.v(s+p,r.gF()):B.M(B.X())
o=p.b
p=x&&p.a===v.gag(w)-1
n=o.b
m=o.a
if(p)t.push(new E.At(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,!1,!1,K.a0i,k))
else t.push(new E.At(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,!1,!1,K.Nx,k))}if(u)x=B.h(t,C.k,k,C.b,C.j,6,C.c)
else{x=B.a([],y.p)
for(w=t.length,l=0;l<t.length;t.length===w||(0,B.H)(t),++l)x.push(new F.bo(1,C.a8,t[l],k))
x=F.B(x,C.h,k,C.b,C.j,6,k,k)}return x},
$S:47}
A.iYT.prototype={
$1(d){var x=null,w=B.bc(x,x,x,x,x,x,x,x,x,this.a.c.e,d.b),v=this.b,u=v.q(y.I).w
v=B.S(v,C.z)
v=v==null?x:v.gT()
return W.k8(x,w,u,v==null?C.w:v)+48>this.c},
$S:1579}
A.lFc.prototype={
$2(d,e){var x=null
return F.a5(new B.t(new B.E(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.n,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+18}
A.lac.prototype={
$0(){return this.a.a.c.jY(-1)},
$S:0}
A.lad.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.c
s.toString
s=E.bv(s)
if(s==null)s=$.bt()
t=t.c
t.toString
t=E.bv(t)
if(t==null)t=$.bt()
x=s.c.c.u(t.a.at)
t=this.b
s=B.bc(u,u,u,u,u,u,u,u,u,x,t)
w=d.q(y.I).w
v=B.S(d,C.z)
v=v==null?u:v.gT()
return B.d(W.k8(u,s,w,v==null?C.w:v)<=e.b?t:C.A.ka(this.c," \u2013 "," \u2013\n"),u,u,u,u,u,u,u,u,u,x,C.a1,u,u,u,u)},
$S:96}
A.lae.prototype={
$0(){return this.a.a.c.jY(1)},
$S:0}
A.lab.prototype={
$0(){return new G.a6(new A.laa(this.a,this.b),null)},
$S:z+7}
A.laa.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=e.b,p=q>=740,o=this.a.a,n=this.b,m=y.p,l=B.a([],m)
for(x=0;x<2;++x){w=Ad.eJ[x]
v=new D.e(n.a.c.b.b)
l.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}u=E.mOA(new A.la9(n),o,l)
t=E.IC(A.o79(n),r,r,!1)
l=B.a([],m)
if(p)l.push(F.B(B.a([F.R(u,1),new B.u(360,r,t,r)],m),C.h,r,C.b,C.j,24,r,r))
else C.d.D(l,B.a([u,t],m))
switch(o){case 0:q=A.o75(n)
n=A.o74(n,p)
q=p?F.B(B.a([F.R(q,5),F.R(n,6)],m),C.v,r,C.b,C.j,24,r,r):B.h(B.a([q,n],m),C.k,r,C.b,C.j,18,C.c)
break
case 1:q=p?(q-24)/2:r
s=A.o2w(n)
if(q==null){q=B.a([new U.hS(A.nl5(n),150,12,r),A.nkN(n)],m)
if(s!=null)q.push(s)
q.push(A.nks(n,220))}else{o=B.aL(A.nl5(n),y.l)
if(s!=null)o.push(s)
q=B.a([new U.hS(o,150,12,r),new U.hS(B.a([A.nkN(n),A.nks(n,Math.max(220,q*7/12-48))],m),300,24,r)],m)}q=B.h(q,C.k,r,C.b,C.j,16,C.c)
break
default:q=r}l.push(q)
return B.h(l,C.k,r,C.b,C.j,16,C.c)},
$S:16}
A.la9.prototype={
$1(d){var x=this.a.a.c
x.w=Ad.eJ[d]
x.W()
return null},
$S:2}
A.l9P.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gT()
o=(o==null?C.w:o).a1(1)
x=this.a
w=B.a([new D.e(x.a.c.b.b).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")],y.s)
for(v=this.b,u=this.c,t=0;t<7;++t){s=x.a.c.b.b
r=v[t]
w.push(new D.e(s).gct()[B.b7(r)-1]+" "+new D.e(s).aZ(u[t]))}q=C.d.aE(w,", ")
return B.J(p,p,p,new B.a4(!0,new A.dix(new D.e(x.a.c.b.b),v,u,e.b/o<290,p),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,q,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)},
$S:113}
A.l9O.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:119}
A.l9N.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:89}
A.l9U.prototype={
$0(){return A.l9Q(this.a)},
$S:8}
A.l9T.prototype={
$1(d){return new A.aTb(this.a.a.c,this.b)},
$S:z+20}
A.l9S.prototype={
$1(d){return B.a([new B.a_P(new A.l9R(this.b,d),new D.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"))],y.r)},
$S:1580}
A.l9R.prototype={
$0(){var x=this.a.gba()
x=x==null?null:x.a.c.oO(x.gcc())
if(x===!0)this.b.$1(!0)},
$S:0}
A.l9V.prototype={
$0(){return A.la5(this.a)},
$S:8}
A.la8.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bbn(B.a([E.bbh(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.la6(d)),E.kk(B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.la7(d))],y.p),x,v)},
$S:z+1}
A.la6.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.la7.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.la_.prototype={
$1(d){var x=this.a
new A.l9Z(x,d).$0()
x.W()
return null},
$S:z+22}
A.l9Z.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.la0.prototype={
$1(d){var x=this.a
new A.l9Y(x,d).$0()
x.W()
return null},
$S:9}
A.l9Y.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.la1.prototype={
$1(d){var x=this.a
new A.l9X(x,d).$0()
x.W()
return null},
$S:z+23}
A.l9X.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.la3.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(5+d*55)*60)},
$S:4}
A.la2.prototype={
$1(d){var x=this.a
new A.l9W(x,d).$0()
x.W()
return null},
$S:9}
A.l9W.prototype={
$0(){return this.a.e=C.i.a3(5+this.b*55)*60},
$S:0}
A.la4.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=x.d,r=y.p
return e.b>=720?F.B(B.a([F.R(v,6),F.R(B.h(B.a([u,t,s],r),C.k,w,C.b,C.j,20,C.c),5)],r),C.v,w,C.b,C.j,24,w,w):B.h(B.a([u,v,t,s],r),C.k,w,C.b,C.j,16,C.c)},
$S:47}
A.laG.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gcc(),p=q.f?q.js(r):C.dI,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.r4(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.nfT($.du(),p.v(0,"start"),m,o,l,q.gpQ(),n)
l=p.v(0,"end")
l=E.IC(E.bMI(new A.bSd(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.lav(t),u),!0,l,u,!1,u,!1),u,C.G,!1)
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.G)
for(x=y.c9,w=0;w<3;++w){v=H.bl[w]
m.push(new E.pE(v.a,D.aX(v.b,s),x))}s=E.aJD(m,o,new A.law(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
o=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,l,s,E.Ox(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,o,u,u,q,4,2,!1,new A.lax(t),u,u,u,u,u,u,S.po,u)],y.p),C.k,u,C.b,C.f,10,C.c)},
$S:85}
A.lav.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.lao(x,d).$0()
w.W()
return null},
$S:2}
A.lao.prototype={
$0(){return this.a.gcc().c=this.b},
$S:0}
A.law.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.lan(x,d).$0()
w.W()
return null},
$S:1}
A.lan.prototype={
$0(){return this.a.gcc().d=this.b},
$S:0}
A.lax.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.lam(x,d).$0()
w.W()
return null},
$S:1}
A.lam.prototype={
$0(){return this.a.gcc().e=this.b},
$S:0}
A.ie0.prototype={
$2(d,e){return e>d?e:d},
$S:40}
A.ie1.prototype={
$2$align(d,e){var x,w=null,v=e==null?C.h:e,u=B.a([],y.p)
for(x=0;x<7;++x)u.push(new F.bo(1,C.a8,d.$1(x),w))
return F.B(u,v,w,C.b,C.j,0,w,w)},
$1(d){return this.$2$align(d,null)},
$S:1581}
A.ie_.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=v.c,t=x.b,s=Ar.a6K(d,v.e,e.b/7-2,t,u),r=u.j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden"),q=u.a===H.ao?"\u060c ":" \xb7 ",p=x.c,o=x.d
return B.h(B.a([B.d(r+q+u.aZ(0)+"\u2013"+u.aZ(p),w,w,w,w,w,w,w,w,w,t,w,w,w,w,w),o.$2$align(new A.idX(s,t),C.co),o.$1(new A.idY(v,p)),o.$2$align(new A.idZ(v,t),C.v)],y.p),C.k,w,C.b,C.j,6,C.c)},
$S:16}
A.idX.prototype={
$1(d){var x=null
return B.d(this.a.a[d],x,x,1,x,x,x,x,!1,x,this.b,C.a1,x,x,x,x)},
$S:358}
A.idY.prototype={
$1(d){var x=null
return B.Q(new B.u(x,102,E.ng0(C.x,1,x,this.a.e[d]/this.b,20,x,20),x),x,x)},
$S:642}
A.idZ.prototype={
$1(d){var x=null,w=this.a,v=w.c,u=w.d
w=w.f?C.A.cV(v.NV(u[d]),0,1):v.NV(u[d])
return B.d(w,x,x,x,x,x,x,x,x,x,this.b,C.a1,x,x,x,x)},
$S:358}
A.loF.prototype={
$0(){return new G.a6(new A.lnT(this.a),null)},
$S:z+7}
A.lnT.prototype={
$2(b1,b2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=null,b0=B.S(b1,C.z)
b0=b0==null?a9:b0.gT()
b0=(b0==null?C.w:b0).a1(1)
x=B.S(b1,C.z)
x=x==null?a9:x.gT()
w=32*C.i.H((x==null?C.w:x).a1(1),1,1.25)
x=this.a
v=x.a.c.gnR()
u=new D.e(x.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
t=y.p
s=B.a([],t)
if(v.length===0)s.push(E.D4(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=v.length,q=0;p=v.length,q<p;v.length===r||(0,B.H)(v),++q)s.push(A.o8f(x,v[q]))
r=x.a.c.b.b
o=B.d(new D.e(r).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
r=p===0?a9:new D.e(r).oa(new B.aV(v,new A.lmi(),B.aM(v).l("aV<1>")).gag(0),v.length)
r=r==null?a9:B.d(r,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
s.push(E.D4(!1,Az.afL,I.dwa,new A.lmj(x),a9,a9,a9,r,o,a9))
n=new A.IQ(u,s,48,AS.iT)
m=x.a.c.god()
s=new D.e(x.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
u=B.a([],t)
if(m.length===0)u.push(E.D4(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=G.a_(m,0,y.a5),p=J.P(r.a),r=r.b,o=new G.a0(p,r);o.B();){l=o.c
l=l>=0?new B.v(r+l,p.gF()):B.M(B.X())
k=l.a
j=l.b
l=m.length
i=new D.e(x.a.c.b.b).nQ(j)
h=x.a.c
g=h.b.b
f=j.a
g=D.aX(f[3],g)
u.push(A.nnB(x,k===0,k===l-1,"today-blocks-lead-"+k,h.ca(f[4]),i,g))}u.push(E.D4(!1,a9,I.dxq,new A.lmk(x),a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
e=new A.IQ(s,u,48,A1.o9)
d=x.a.c.gmX()
u=new D.e(x.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
s=B.a([],t)
if(d.length===0)s.push(E.D4(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=d.length,p=y.w,o=y.O,q=0;q<d.length;d.length===r||(0,B.H)(d),++q){a0=d[q]
l=x.a.c.b.b
i=D.aX(a0.b,l)
l=new D.e(l).gct()[B.b7(a0.f)-1]
h=x.c
h.toString
h=B.a2(h,C.z,p)
h=h==null?a9:h.w
h=h==null?a9:h.gT()
if((h==null?C.w:h).a1(1)>=1.5)h="\n"
else h=x.a.c.b.b===H.ao?"\u060c ":" \xb7 "
s.push(new E.L4(new B.N(i,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.N(l+h+x.a.c.ca(a0.d),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.c1(I.ddv,24,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,new G.aw("today-later-lead-"+a0.a,o)),a9,new A.lmv(x,a0),a9,!1,a9,a9,!1,a9,K.a0A,a9))}a1=new A.IQ(u,s,48,A1.oa)
u=new D.e(x.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
s=B.a([],t)
for(q=0;q<5;++q){a2=H.bT[q]
r=a2.a
p=x.a.c
l=p.b.b
i=a2.b
h=D.aX(i,l)
l=D.aX(i,l)
a3=p.jq(r)
A:{if(a3!=null){p=x.a.c.b.b
p=D.aX(a3.b,p)
break A}p=new D.e(x.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}s.push(new E.L4(new B.N(l,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.N(p,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.a4(!0,new B.u(24,24,new B4.G7(C.J,w,w,w,w,B5.eM,new E.bbg(h,w,new G.aw("today-team-lead-"+r,o)),a9),a9),a9),a9,a9,a9,!1,a9,a9,!1,a9,K.a0A,a9))}a4=new A.IQ(u,s,48,A1.n5)
u=x.a.c
a5=u.z.a[0]
u=u.jF(H.iX)
a6=O.lr(new A.lmG(x,a5),x.a.c.a.e.$0(),u,y.k)
u=new A.loi()
a7=new G.co(A.o9_(x),x.w)
a8=new G.co(A.o82(x),x.y)
s=x.a.c.b.b
r=$.du()
p=new D.e(s).gct()[B.b7(r)-1]
o=s===H.ao?"\u060c ":" \xb7 "
r=B.d(p+o+new D.e(s).hK(r),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
s=x.c
s.toString
s=E.bv(s)
if(s==null)s=$.bt()
p=new D.e(x.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
o=x.c
o.toString
o=E.bv(o)
if(o==null)o=$.bt()
l=x.c
l.toString
l=E.bv(l)
if(l==null)l=$.bt()
l=B.a([B.h(B.a([new E.ID(r,s.a.x,1,a9),B.J(a9,a9,a9,B.d(p,a9,a9,a9,a9,a9,a9,a9,a9,a9,o.c.b.u(l.a.w),a9,a9,a9,a9,a9),!1,a9,a9,a9,a9,a9,!1,a9,!1,a9,a9,!0,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,C.o,a9)],t),C.v,a9,C.b,C.j,4,C.c)],t)
if(b2.b>=580*b0)C.d.D(l,B.a([R.lN(a9,B.a([new R.fn(a9,a9,B.a([a7,C.an,a8],t))],y.S),A7.XY,P.dB,P.fG),A.o8a(x,n,a4,v.length!==0),F.B(B.a([F.R(u.$1(B.a([e,a1],t)),1),F.R(a6,1)],t),C.v,a9,C.b,C.j,20,a9,a9)],t))
else C.d.D(l,B.a([a7,a8,B.jp(new G.co(n,x.x),a9,a9,a9),e,a4,a6,a1],t))
return u.$1(l)},
$S:10}
A.lmi.prototype={
$1(d){return d.y},
$S:z+0}
A.lmj.prototype={
$0(){return this.a.bA(H.dd)},
$S:0}
A.lmk.prototype={
$0(){return this.a.bA(H.fm)},
$S:0}
A.lmv.prototype={
$0(){return this.a.dz(this.b)},
$S:0}
A.lmG.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=this.a,k=new D.e(l.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),j=B.a([],y.p),i=this.b,h=J.cH(i)
if(h.gaP(i))j.push(E.D4(!1,m,m,m,m,m,m,m,B.d(new D.e(l.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),m))
for(x=G.a_(i,0,y.n),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=e.b;v.B();){t=v.c
t=t>=0?new B.v(x+t,w.gF()):B.M(B.X())
s=t.a
r=t.b
t=h.gag(i)
q=l.a.c.b.b
p=r.a
o=p[0]
u.toString
o=new D.e(q).ph(o,u)
q=l.a.c
q=new D.e(q.b.b).lf(r,q.d0(p[3]))
n=l.a.c.b.b
j.push(A.nnB(l,s===0,s===t-1,"today-feed-lead-"+s,D.aX(p[4],n),o,q))}return new A.IQ(k,j,48,B9.qj)},
$S:z+24}
A.loi.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,16,C.c)},
$S:63}
A.lgi.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=null,n=y.p,m=B.a([],n)
for(x=G.a_(d.d,0,y.l),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=d.e,t=this.a,s=y.v;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.X())
q=B.a([],n)
if(r.a>0){p=t.c.q(s)
p=p==null?o:p.w.c
if(p==null)p=$.bt()
q.push(new B.n(new B.ag(u,0,8,0),new B.az(p.a.ay,!0,Ai.lS,o),o))}q.push(r.b)
C.d.D(m,q)}return E.IC(B.h(m,C.k,o,C.cQ,C.f,0,C.c),d.a,A_.b1,!1)},
$S:z+25}
A.lgj.prototype={
$3$level(d,e,f){var x=f?P.fG:P.mj
return R.lN(null,B.a([new R.fn(null,null,B.a([d,C.an,e],y.p))],y.S),A7.XY,P.dB,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:176}
A.lhb.prototype={
$2(d,e){var x=null,w=y.be
return new E.BO(this.a,new B.n(new B.K(0,0,0,B.a2(d,C.hm,y.w).w.f.d),AK.E0(G.eu(!0,B.Q(new B.n(A9.d1,Ay.Em(C.J,new B.aJ(this.b,x),x,new B.bi(y.m.a(e.a),new B.bp(0.96,1,w),w.l("bi<bM.T>"))),x),x,x),!0,!1,C.G,!0,!0),d,!0,!1,!1,!1),x),x)},
$S:z+26}
A.lku.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+0}
A.lky.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=v.c
x=2
return B.ae(A.o8y(t,new A.lkF(r,t,44*C.i.H(s,1,1.6),s,v.d)),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oe(u)
t.z=s.giY()
t.W()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.lkF.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([E.kk(B.d(new D.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,!1,q,new A.lkz(d))],y.p),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.c)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new Aa.bW(D.aX(t.b,s.b.b),q,q,q,q,B.a([s.ca(t.d)],v),q,!0,t.a))}return E.bbn(m,Aa.qP(!0,j,q,new A.lkA(n),new A.lkB(n),q,q,new A.lkC(l),new A.lkD(),l*k,q,new A.lkE(d),q,p),o)},
$S:z+1}
A.lkz.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lkE.prototype={
$1(d){var x=B.fL(d.x)
B.aC(this.a,!1).aQ(x)
return null},
$S:z+41}
A.lkB.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return E.Ox(x,!1,e.a,!0,x,x,e.b,x,x,x,new D.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,1,x,!1,x,e.c,x,Al.jI,new D.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,S.po,x)},
$S:z+28}
A.lkA.prototype={
$1(d){var x=null
return new B.n(Z.aW,B.d(new D.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:27}
A.lkC.prototype={
$3(d,e,f){var x=null,w=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.ZG(f.k(0,C.t),this.a,x,x,!1,w,!0,f,x)},
$S:z+29}
A.lkD.prototype={
$3(d,e,f){return B.h(B.a([e,new F.at(1,C.T,E.IC(f,null,A_.b1,!1),null)],y.p),C.k,null,C.b,C.f,8,C.c)},
$S:129}
A.lkt.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.e3(s.a)
x=new D.e(t).or(s)
u=new D.e(u.a.c.b.b).p6(x)
t=w.e
t=w.d?t.gk9():t.ax
return new B.i5(B.J(v,v,v,Ab.cL(C.F,B.d(x,L.ju,v,v,v,v,v,v,v,v,w.c.w.le(t,46,1.1),v,C.U,v,v,v),Ac.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.lkv.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lkw.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=D.aX(x.c.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,L.jt,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:348}
A.lkx.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=r.b,n=o.a
n=B.d(p?new D.e(n.c.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"):new D.e(n.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=p?Af.p3:AQ.lt
w=r.c
x=B.b2(x,q,q,q,q,q,q,q,q,q,q,14*C.i.H(w,1,1.4),q,q)
if(p)v=o.a.c.goE()
else v=r.d.length===0?q:r.e
u=E.kk(n,x,!1,Ae.hN,v)
o=B.d(new D.e(o.a.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
t=E.kk(o,q,!1,Ae.i0,p&&r.d.length!==0?r.e:q)
p=y.p
s=e.b<242*w?B.h(B.a([u,t],p),C.k,q,C.b,C.j,6,C.c):F.B(B.a([F.R(u,1),F.R(t,1)],p),C.h,q,C.b,C.j,8,q,q)
o=e.d<1/0?C.a8:C.T
return B.h(B.a([new F.at(1,o,r.f,q),s],p),C.k,q,C.b,C.f,10,C.c)},
$S:16}
A.lgh.prototype={
$4(d,e,f,g){var x=null,w=e.toUpperCase()!==e.toLowerCase()?e.toUpperCase():e,v=this.a,u=this.b,t=this.c.a.c.b.b===H.ao?0:0.9
return E.IC(B.J(x,x,x,B.h(B.a([B.d(w,x,x,x,x,x,x,x,x,x,v.r.zt(u.ax,t),x,x,x,x,x),Ab.cL(C.F,B.d(f,x,x,x,x,x,x,x,x,x,v.w.u(u.at),x,x,x,x,x),Ac.aB)],y.p),C.k,x,C.cQ,C.j,3,C.c),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e+", "+g,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new G.aw("today-stat-"+d,y.O),Bb.pN,!1)},
$S:374}
A.lgg.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this,p=null,o=B.S(d,C.z)
o=o==null?p:o.gT()
x=(o==null?C.w:o).a1(1)
o=q.a
w=o.a.c
v=new D.e(w.b.b).dI(w.gj9().length)
u=new D.e(o.a.c.b.b).aZ(q.b)
w=o.a.c.b.b
t=new A.edQ(new D.e(w),q.c,e.b/x<230,p)
s=q.d
r=y.p
r=B.a([R.lN(p,B.a([new R.fn(p,p,B.a([s.$4("tasks",new D.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,v),C.an,s.$4("hours",new D.e(o.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,u)],r))],y.S),AD.XZ,P.dB,P.fG)],r)
if(e.d<1/0)r.push(F.R(t,1))
else r.push(new B.u(p,106*C.i.H(x,1,1.5),t,p))
return B.h(r,C.k,p,C.b,C.j,10,C.c)},
$S:16}
A.lgA.prototype={
$0(){var x=this.b
return this.a.a.c.iU(B.a([x.a],y.s),!x.y)},
$S:0}
A.lgz.prototype={
$3(d,e,f){var x,w,v,u,t=this,s=null,r=t.a,q=r.y,p=q||e.k(0,C.B),o=t.b,n=E.BN(o),m=t.c,l=m.c
l.toString
l=E.bv(l)
if(l==null)l=$.bt()
x=p?1:0
w=E.a62(n.cr7(l.as.a.c,x),o,q,!1)
v=e.k(0,C.t)
x=m.a.c
l=B.d(D.aX(r.b,x.b.b),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
n=t.d
u=r.d
m=B.d(n?x.ca(u)+A.nnN(m)+new D.e(m.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):x.ca(u),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
if(q)n=An.eh(s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,Ao.aQ,s,new B.aH(B.dk(s,s,o.ax,s,C.kp,s,s,s,s,s,s,s,s,s,s,s,s,!0,s,s,s,s,s,s,s,s),y.e))
else n=n?An.eh(s,s,s,s,s,s,s,s,new B.aH(o.id,y.x),s,s,s,s,s,s,s,s,s,s,s,s,Ao.aQ,s,A8.b1W):s
if(v){x=o.ok
x=w.cqE(x.C(0),x)}else x=w
return E.D4(!1,s,B.bd(E.nG(q?B.b2(Ba.cU,s,s,o.id,s,s,s,s,s,s,s,17,s,s):s,x,s,s,!1,C.m,s),24,new G.aw("today-plan-lead-"+r.a,y.O)),s,s,s,n,m,l,s)},
$S:z+30}
A.lvO.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.lBg.prototype={
$1(d){return new E.a6d(d,null)},
$S:z+32}
A.lA6.prototype={
$1(d){var x=null,w=B.a([this.a.$1(d)],y.p),v=this.b.$1(new A.lA5(d,this.c))
w.push(new A.bZB(v,!0,x))
return F.a5(B.h(w,C.k,x,C.b,C.f,12,C.c),C.n,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+4}
A.lA5.prototype={
$1(d){B.aC(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lA7.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.b.$1(new A.lA3(d,q.e))
if(o==null)o=I.dPi
x=B.d(q.c,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=q.d.$1(d)
v=B.a([],y.p)
for(u=J.iO(o),t=u.gBJ(o),t=B.fl(t,1,p,t.$ti.l("cx.E")),s=t.$ti,t=new B.dh(t,t.gag(0),s.l("dh<cx.E>")),s=s.l("cx.E");t.B();){r=t.d
if(r==null)r=s.a(r)
v.push(new E.At(new B.N(r.b,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),r.a,p,!1,!1,K.Nx,p))}v.push(E.kk(B.d(new D.e(q.a.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,new A.lA4(d)))
if(u.gf8(o))v.push(E.T2(B.d(u.gb7(o).b,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!1,p,p,u.gb7(o).a))
return F.a5(E.bbn(v,w,x),C.n,p,C.u,p,p,p,p,p,p,!1,C.x)},
$S:z+4}
A.lA3.prototype={
$1(d){B.aC(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lA4.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lAX.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bbn(B.a([E.bbh(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lA8(d)),E.kk(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lA9(d)),E.T2(B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,x,new A.lAa(d))],y.p),u,v)},
$S:z+1}
A.lA8.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lA9.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.lAa.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.lBS.prototype={
$1(d){var x,w,v,u,t,s=null,r=this.a,q=r.a.c.b.b,p=B.d(new D.e(q).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),o=new D.e(q).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
q=new D.e(q).j("No matching commands","\u0644\u0627 \u062a\u0648\u062c\u062f \u0623\u0648\u0627\u0645\u0631 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30b3\u30de\u30f3\u30c9\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Befehle")
x=B.a([],y.u)
for(w=0;w<4;++w){v=H.bK[w]
u=new D.e(r.a.c.b.b)
t=v.a
x.push(new E.Gx([u.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),u.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),u.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),u.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],new A.lBx(r,v),new B.c1(I.a9x[t],s,s,s,s,s,s,s,s,s,s,s,s,s),s))}x.push(new E.Gx(new D.e(r.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.nnh(r),A6.ed,s))
x.push(new E.Gx(new D.e(r.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),r.gis(),Ak.BN,s))
u=r.a.c
if(u.as!=null)x.push(new E.Gx(new D.e(u.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),r.gij(),Y.p4,r.Ob(C.cX)))
return E.bbn(C.aE,E.nfP(!0,x,q,o,new A.lBy(d),s),p)},
$S:z+1}
A.lBx.prototype={
$0(){return this.a.bA(this.b)},
$S:0}
A.lBy.prototype={
$1(d){B.aC(this.a,!1).aQ(d)
return null},
$S:z+34}
A.lzC.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Aufgaben",j="Zeiterfassung",i="Settings",h="\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a",g="Einstellungen",f=this.a,e=f.a.c
if(!e.f){e=e.b.b
x=B.d(new D.e(e).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
return A.cVZ(E.bN4(B.d(new D.e(e).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,l,new A.lyv(f),x),l,!1,!0,l)}switch(e.r.a){case 0:e=A.o9l(f)
break
case 1:e=A.o3R(f)
break
case 2:e=A.o78(f)
break
case 3:e=A.o77(f)
break
default:e=l}if(B.a2(d,C.ab,y.w).w.a.a<600){x=B.S(d,C.z)
x=x==null?l:x.gT()
w=(x==null?C.w:x).a1(1)>1.5}else w=!1
if(w){x=f.a.c
v=x.r
x=x.as
u=B.a([],y.T)
for(t=0;t<4;++t){s=H.bK[t]
r=new D.e(f.a.c.b.b)
q=s.a
u.push(new M.dT([r.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),r.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",k),r.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",j),r.j(i,h,"\u8a2d\u5b9a",g)][q],new B.c1(I.a9x[q],l,l,l,l,l,l,l,l,l,l,l,l,l),l,!0,l))}p=B1.uG(e,new A.lyw(f),u,!1,N.bp,l,l,new A.lyx(f),l,new A.lyI(f),v.a,x==null)}else{x=B.d("Stint",l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
v=B.a([],y.f)
for(u=y.E,t=0;t<4;++t){s=H.bK[t]
r=s.a
q=I.a9x[r]
o=new D.e(f.a.c.b.b)
v.push(new E.ZE(new G.aw(s,u),new B.c1(q,l,l,l,l,l,l,l,l,l,l,l,l,l),new B.N([o.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),o.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",k),o.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",j),o.j(i,h,"\u8a2d\u5b9a",g)][r],l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)))}u=f.a.c
p=new E.bMv(v,u.r.a,new A.lyT(f),e,l,x,u.as==null,l)}e=B.a([],y.cD)
for(x=G.a_(B.a([new B.v(f.w,N.aF),new B.v(f.x,N.br),new B.v(f.y,N.br),new B.v(f.z,N.aF)],y.U),0,y.b),v=J.P(x.a),x=x.b,u=new G.a0(v,x);u.B();){r=u.c
r=r>=0?new B.v(x+r,v.gF()):B.M(B.X())
n=r.a
m=r.b
r=f.a.c.b.b
e.push(new E.a6e(m.a,new D.e(r).gkn()[n].a,new B.N(new D.e(r).gkn()[n].b,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),m.b))}f=f.a.c
return E.ngi(p,f.gpS(),f.CW,e)},
$S:142}
A.lyv.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fg(H.bk)
return null},
$S:0}
A.lyI.prototype={
$1(d){return this.a.bA(H.bK[d])},
$S:2}
A.lyw.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.c
o.toString
o=E.bv(o)
x=(o==null?$.bt():o).a
o=f.a
w=o.k(0,C.Y)
v=w?x.id:x.db
u=E.BN(x)
t=w||o.k(0,C.B)?1:0
s=E.a62(u.I2(o.k(0,C.t)?x.ok:q,t),x,w,!1)
u=H.bK[f.c]
t=y.p
r=F.B(B.a([B.mX(e.b,new B.bb(17,q,q,q,q,v,q,q,q),q),new E.tI(w,q,5,q)],t),C.h,q,C.b,C.f,3,q,q)
p=p.c
p.toString
p=E.bv(p)
return E.nG(new B.n(I.ciC,B.h(B.a([r,B.d(e.a,q,q,q,q,q,q,q,q,q,(p==null?$.bt():p).c.x.u(v),C.a1,q,q,q,q)],t),C.h,q,C.b,C.f,0,C.c),q),s,new G.aw(u,y.E),q,!1,C.m,q)},
$S:z+35}
A.lyx.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=B.a([],y.p)
for(x=e.b,w=y.I,v=y.w,u=this.a,t=y.v,s=0;s<4;++s){r=H.bK[s]
q=new D.e(u.a.c.b.b)
p=r.a
q=[q.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),q.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),q.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),q.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][p]
o=u.c.q(t)
o=o==null?l:o.w.c
if(o==null)o=$.bt()
n=d.q(w).w
m=B.a2(d,C.z,v)
m=m==null?l:m.w
m=m==null?l:m.gT()
if(m==null)m=C.w
k.push(new F.bo(C.i.cb(W.k8(l,new B.bQ(q,l,l,C.a2,l,l,l,l,l,l,o.c.x),n,m)+12),C.a8,x[p],l))}return E.bbu(G.eu(!0,F.B(k,C.h,l,C.b,C.j,2,l,l),!0,!1,C.G,!0,!1),A_.b1)},
$S:z+36}
A.lyT.prototype={
$1(d){return this.a.bA(H.bK[d])},
$S:2}
A.i8c.prototype={
$2(d,e){var x,w,v,u,t=null,s=E.bv(d),r=(s==null?$.bt():s).c.r,q=this.a.c,p=q.toUpperCase()!==q.toLowerCase()
if(p)x=r
else{s=r.r
x=r.CQ((s==null?12:s)+1,0)}w=p?q.toUpperCase():q
s=B.bc(t,t,t,t,t,t,t,t,t,x,w)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?t:u.gT()
if(W.k8(t,s,v,u==null?C.w:u)+12<=e.b)return E.mOx(B.d(q,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))
return B.J(t,t,t,new B.n(AU.cg,B.h(B.a([B.d(w,t,t,t,t,t,t,q,t,t,x,t,t,t,t,t),K.Ab],y.p),C.k,t,C.b,C.j,4,C.c),t),!1,t,t,t,t,t,!1,t,!1,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)},
$S:10}
A.ksV.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfG().b,u=new A.ksW(w,v),t=new A.ksX(w,v),s=t.$1(C.ad),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ad
break
case 2:q=C.I
break}return E.nfL(q,new A.ksQ(w,v),r,!1,x,new B.lI(v.b.b,x,x),I.dND,x,new A.ksR(u),new A.ksS(u),L.ib,s,"Stint")},
$S:z+37}
A.ksW.prototype={
$1(d){var x=this.a
return new A.cfk(x.gfG(),new A.ksU(x,this.b),x.f)},
$S:7}
A.ksU.prototype={
$1(d){var x=this.b
new A.ksT(this.a,d,x).$0()
x.W()},
$S:z+38}
A.ksT.prototype={
$0(){var x=this.b
this.a.e=x.i(0,A0.o_)
this.c.c=x.i(0,X.hK)},
$S:0}
A.ksX.prototype={
$1(d){var x=this.b,w=E.nC9(x.r,x.f,d)
if(x.c)return w.lB(X.hK)
if(this.a.e)return w.lB(A0.o_)
return w},
$S:z+39}
A.ksR.prototype={
$1(d){return B.a([A.mSQ(this.a)],y.R)},
$S:149}
A.ksS.prototype={
$1(d){return A.mSQ(this.a)},
$S:97}
A.ksQ.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gT()
if(q==null)q=C.w}else q=new B.c4(q)
q=r.oX(!0,q)
r=this.a
x=B.ay(y.C,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a2(0,new B.cF(C.cX,!u,!1,!1,u,C.aO),new A.ksO(r))}e.toString
return new O.ho(s,B.hm(Bc.Ed(new AR.hv(x,e,t),new A.ksP(r)),q),t)},
$S:z+40}
A.ksP.prototype={
$0(){var x=this.a.f.gba()
return x==null?null:x.ic()},
$S:0}
A.ksO.prototype={
$0(){var x=this.a.f.gba()
return x==null?null:x.hz()},
$S:0}
A.lNC.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:130}
A.kvB.prototype={
$1(d){return d.ghQ()===this.a.ghQ()},
$S:390}
A.hgr.prototype={
$3(d,e,f){var x,w,v,u,t=null,s=e.k(0,C.H),r=e.k(0,C.B),q=this.b,p=E.BN(q),o=this.a,n=o.x,m=r?1:0,l=s?B.z(q.cx,q.e,0.5):t,k=s?0.4:1
if(s)x=q.dx
else x=q.db
w=p.Ru(l,E.pQ(q,e),x,k,n/2,m)
m=this.c
v=new AI.w(B.a([null,m.at.U],y.L),e)
k=E.Jb(d,v.gdd())
x=E.wF(v,w)
q=w.d
l=m.a
u=q==null?l.db:q
u=m.z.Oa(l,u)
m=u
m=B.a([B.bs(o.d,new B.bb(n*0.38,t,t,t,t,q,t,m,t))],y.p)
return new M.bz(k,N.a5,B.bd(E.nG(new B.ad(C.J,t,C.a0,C.n,m,t),x,t,t,!0,C.m,t),n,t),t)},
$S:z+27};(function installTearOffs(){var x=a._instance_0u
x(A.ccr.prototype,"git","cf",3)
var w
x(w=A.bmO.prototype,"gij","hz",31)
x(w,"gis","eo",3)
x(w,"glc","ic",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.k,[A.ccm,A.aTb,A.bMq,A.cfk])
x(B.l,[A.ccr,A.cda,A.bmO,A.e3n])
x(B.dW,[A.kHL,A.kHM,A.kIB,A.kIy,A.kI_,A.i1s,A.kHz,A.kHw,A.kHh,A.kHe,A.kFP,A.kGw,A.iYU,A.lFc,A.lad,A.laa,A.l9P,A.la4,A.laG,A.ie0,A.ie_,A.lnT,A.lmG,A.lhb,A.lkB,A.lkv,A.lkx,A.lgg,A.lvO,A.lzC,A.lyx,A.i8c,A.ksV,A.ksQ])
x(B.da,[A.kHR,A.kHS,A.kHX,A.kHY,A.kHZ,A.kI9,A.kIk,A.kIs,A.kIt,A.kIu,A.kIv,A.kIw,A.kIx,A.i1t,A.i1p,A.jW1,A.kHG,A.kHF,A.kHC,A.kHp,A.kHo,A.kHi,A.kHj,A.kGL,A.kGZ,A.kGV,A.kH0,A.kFO,A.kFR,A.kFS,A.kGQ,A.kGC,A.kGl,A.kGm,A.kGn,A.kGo,A.kGB,A.kGp,A.iYT,A.la9,A.l9O,A.l9N,A.l9T,A.l9S,A.la8,A.la_,A.la0,A.la1,A.la3,A.la2,A.lav,A.law,A.lax,A.ie1,A.idX,A.idY,A.idZ,A.lmi,A.loi,A.lgi,A.lgj,A.lku,A.lkF,A.lkE,A.lkA,A.lkC,A.lkD,A.lkt,A.lkw,A.lgh,A.lgz,A.lBg,A.lA6,A.lA5,A.lA7,A.lA3,A.lAX,A.lBS,A.lBy,A.lyI,A.lyw,A.lyT,A.ksW,A.ksU,A.ksX,A.ksR,A.ksS,A.lNC,A.kvB,A.hgr])
x(B.j,[A.bSd,A.dIC,A.bZB,A.dix,A.edQ,A.a_e,A.IQ,A.cVq,A.cWg])
x(B.dS,[A.i1u,A.i1o,A.i1q,A.i1r,A.kGI,A.kH7,A.kH_,A.kGU,A.kFT,A.kFU,A.kFV,A.kGT,A.kGF,A.kGd,A.kG9,A.kG8,A.kG7,A.kGx,A.kGy,A.lac,A.lae,A.lab,A.l9U,A.l9R,A.l9V,A.la6,A.la7,A.l9Z,A.l9Y,A.l9X,A.l9W,A.lao,A.lan,A.lam,A.loF,A.lmj,A.lmk,A.lmv,A.lky,A.lkz,A.lgA,A.lA4,A.lA8,A.lA9,A.lAa,A.lBx,A.lyv,A.ksT,A.ksP,A.ksO])
w(A.cci,B.fs)
w(A.e47,B.ee)
w(A.e3o,E.bvy)})()
B.ct(b.typeUniverse,JSON.parse('{"ccm":{"k":[],"b":[]},"aTb":{"k":[],"b":[]},"cda":{"l":["aTb"]},"bmO":{"l":["cfk"]},"IQ":{"j":[],"b":[]},"bMq":{"k":[],"b":[]},"cfk":{"k":[],"b":[]},"ccr":{"l":["ccm"]},"bSd":{"j":[],"b":[]},"dIC":{"j":[],"b":[]},"bZB":{"j":[],"b":[]},"dix":{"j":[],"b":[]},"edQ":{"j":[],"b":[]},"a_e":{"j":[],"b":[]},"e3n":{"l":["bMq"]},"e47":{"ee":["Gy"],"ee.T":"Gy"},"e3o":{"Gy":[]},"cVq":{"j":[],"b":[]},"cWg":{"j":[],"b":[]}}'))
var y=(function rtii(){var x=B.L
return{m:x("cu<r>"),h:x("eQ"),k:x("aW"),I:x("e5"),c:x("o<bW>"),T:x("o<dT>"),U:x("o<+(dO<l<k>>,jv)>"),r:x("o<+act,label(~(),m)>"),R:x("o<d6<@>>"),s:x("o<m>"),j:x("o<At>"),u:x("o<Gx>"),f:x("o<ZE>"),A:x("o<IE>"),_:x("o<T9<ep>>"),J:x("o<pE<eQ>>"),Q:x("o<pE<qQ>>"),V:x("o<pE<eg>>"),G:x("o<pE<m>>"),o:x("o<pE<em>>"),P:x("o<pE<en>>"),Y:x("o<pE<r>>"),a:x("o<Ta<m>>"),d:x("o<ZJ>"),cD:x("o<a6e>"),S:x("o<fn>"),p:x("o<b>"),L:x("o<b9?>"),bs:x("ak<fk>"),z:x("ak<l<k>>"),cd:x("ak<cda>"),t:x("ak<bmO>"),w:x("eS"),W:x("ep"),by:x("qQ"),b:x("+(dO<l<k>>,jv)"),F:x("+act,label(~(),m)"),n:x("+at,kind,minutes,person,subject(aW,p6,x,m,+(m,m,m,m))"),a5:x("+date,end,id,note,project,start(aW,x,m,+(m,m,m,m),m,x)"),C:x("fY"),X:x("eg"),N:x("m"),ch:x("Gx"),cr:x("Gy"),cy:x("T9<ep>"),D:x("pE<eQ>"),Z:x("pE<qQ>"),K:x("pE<eg>"),c9:x("pE<m>"),g:x("pE<em>"),aj:x("pE<en>"),db:x("pE<r>"),a2:x("Ta<m>"),B:x("em"),b3:x("en"),be:x("bp<r>"),E:x("aw<vi>"),O:x("aw<m>"),cb:x("aw<m?>"),l:x("b"),x:x("aH<f?>"),e:x("aH<aD?>"),v:x("bfJ"),y:x("y"),i:x("r"),q:x("x"),d1:x("f?"),cM:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
I.cgO=new B.ag(3,0,15,0)
I.ciC=new B.K(1,7,1,7)
I.ddv=new B.i(58116,"Lucide","lucide_icons_flutter",!1)
I.dwa=new B.c1(Ag.ls,24,null,null,null,null,null,null,null,null,null,null,null,AT.pw)
I.dxq=new B.c1(Aj.kc,24,null,null,null,null,null,null,null,null,null,null,null,A8.b1E)
I.a9x=x([B2.a8E,Ag.ls,Aj.kc,AW.Fp],B.L("o<i>"))
I.bgb=new A.e47()
I.dND=x([I.bgb],B.L("o<ee<@>>"))
I.dPi=x([],y.r)
I.af1=new E.aJF(null,16,null)
I.dT9=x([I.af1,I.af1,I.af1],y.p)
I.c7n=new B.cy(C.x,C.b,C.j,C.k,null,C.c,null,12,I.dT9,null)
I.eRb=new E.bMD(I.c7n,null,!1,null)
I.fgi=new A.cci(0,"done")
I.fgl=new A.cci(1,"move")
I.fgo=new A.cci(2,"delete")})();(function lazyInitializers(){var x=a.lazyFinal
x($,"oLP","nI6",()=>{var w=E.emk(),v=M.mJJ("packages/lucide_icons_flutter/Lucide")
v.lp($.nF().f6("packages/lucide_icons_flutter/assets/lucide.ttf"))
return B.ns(B.a([w,v.jw()],B.L("o<bI<~>>")),y.H)})
x($,"oL0","nHk",()=>{var w,v,u,t,s=B.a([],B.L("o<oD>"))
for(w=$.mYy(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wy(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["QqggD5r74cuYCD1ob8l137OItPA="]=a.current})($__dart_deferred_initializers__);