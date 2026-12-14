((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ap,A2,Aq,Ar,As,S,G,A3,At,Au,A4,Av,A5,Aw,Y,Ax,Ay,Az,A6,AA,T,A7,AB,A8,A9,AC,AD,A={
mWn(d){var x,w,v,u,t=Q.x5(d.a.c).a,s=t[3],r=t[1],q=t[0],p=t[2]
t=d.a.c.b.b
x=new D.e(t).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
t=new D.e(t).b4(s)
w=new D.e(d.a.c.b.b).mu(s)
v=r===0
u=v?null:new D.e(d.a.c.b.b).b4(Math.abs(r))
v=v?null:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche")
w=A.mpw(u,r>0,v,x,t,w)
t=d.a.c.b.b
x=new D.e(t).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
t=new D.e(t).b4(q)
v=new D.e(d.a.c.b.b).mu(q)
return B.a([w,A.mpw(null,!0,new D.e(d.a.c.b.b).ql(p),x,t,v)],y.d)},
nD6(d){var x,w,v,u=d.a.c.glI().length
A:{if(0===u){x=null
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pF(x.gpX(),u)
x=A.mpw(null,!0,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,x,null)
break A}return x},
mVJ(d,e,f){var x=null
return E.b7P(B.i(B.a([B.J(x,x,x,new E.I1(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,x),!1,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),f],y.p),C.k,x,C.b,C.j,12,C.c),V.b7)},
mW4(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.x3(d.a.c),t=d.a.c,s=t.b.b,r=new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),q=new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v)
s=new D.e(s).gkP()
return A.mVJ(d,r,E.mRk(u.b,60,0,u.a,q,Q.x4(t),s,u.c))},
mVL(d,e){var x,w,v,u,t=null,s="Estimate and actual time",r="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",q="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",p="Gesch\xe4tzte und tats\xe4chliche Zeit",o=d.a.c.b.b,n=new D.e(o).j(s,r,q,p)
o=new D.e(o).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.bo(x)
if(x==null)x=$.bn()
w=d.c
w.toString
w=E.bo(w)
if(w==null)w=$.bn()
w=B.d(o,t,t,t,t,t,t,t,t,t,x.c.d.u(w.a.x),t,t,t,t,t)
x=d.a.c
o=new D.e(x.b.b).j(s,r,q,p)
x=Q.x1(x)
v=d.a.c
u=new D.e(v.b.b).gkP()
v=Q.x2(v)
return A.mVJ(d,n,B.i(B.a([w,E.mRr(new D.e(d.a.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.jEX(d),e,o,v,x,u)],y.p),C.k,t,C.b,C.j,12,C.c))},
nEo(d){var x=null
return AX.ww(B.J(x,x,x,B.uf(C.n,x,d.f,C.e4,B.vh(),new A.kov(d),x,x,C.jm,!1,x,C.jA),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kow(d),y.H)},
nEf(d){return new A.kny(d)},
mXf(d){var x
d.e.fX(V.dt)
x=d.a.c
new A.knB().$1(x.c)
x.X()},
nEl(d){var x=null,w=d.a.c.gjD(),v=T.fR(d.a.c.d,y.N),u=d.a.c.c.go6()&&J.hh(d.a.c.z.a[3]),t=d.a.c,s=t.b.b,r=B.d(new D.e(s).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
r=E.cOM(B.a([E.vU(B1.uC,x,t.gea(),x,x,new D.e(s).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.gj2()],y.p),!1,x,r)
return A.cPB(d.lf(new A.knY(d,v,w,u)),x,!1,!0,r)},
nE6(d){var x,w,v,u,t=y.N,s=A.mXe(d,T.fR(d.a.c.d,t)),r=T.fR(d.a.c.d,t).gag(0)===0
t=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
x=B.a([],y.p)
for(w=0;w<3;++w){v=s[w]
u=r?null:v.b
x.push(new E.A7(v.a,u,v.c,v.e,!1,K.MA,null))}return E.mRE(x,new A.kmF(d,s,r),t)},
mXe(d,e){var x,w,v,u=null,t=B.aT(e,y.N),s=t.a!==0&&J.nk(d.a.c.z.a[3],new A.kmH(t)).cI(0,new A.kmI()),r=d.a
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
return B.a([new E.I2(x,new A.kmJ(d,t,s),Y.oS,!1),new E.I2(B.d(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.kmK(d,t,s),A3.Bq,!1),new E.I2(B.d(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.kmL(d,t,s),Az.RT,!0)],y.A)},
nEi(d,e,f){return E.mpt(!0,new A.knG(f),A.mXe(d,e),f)},
bhu(d,e,f,g){var x=0,w=B.aq(y.H),v,u,t,s,r,q,p,o,n,m,l
var $async$bhu=B.ar(function(h,i){if(h===1)return B.an(i,w)
for(;;)switch(x){case 0:m=d.a.c.as
l=e.k(0,m==null?null:m.b.a)
if(l){x=3
break}else i=l
x=4
break
case 3:x=5
return B.ae(d.cR(),$async$bhu)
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
case 8:d.a.c.j_(e,!g)
x=7
break
case 9:u=d.a.c.pf(e)
m=d.gfL()
t=d.c
t.toString
m=$.aE.CW$.x.v(0,m.b)
if(m==null)m=t
t=d.a.c.b.b
E.meM(m,new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.knJ(d,u))
x=7
break
case 10:t=d.a.c.b.b
s=new D.e(t).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
t=new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen")
r=B.a([],y.a)
for(q=y.a2,p=0;p<3;++p){o=H.bn[p]
r.push(new E.Sk(new B.O(D.b_(o.b,d.a.c.b.b),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),o.a,A3.Bq,q))}x=11
return B.ae(E.nbQ(r,t,m,s,y.N),$async$bhu)
case 11:n=i
if(d.c!=null&&n!=null)d.a.c.oY(e,n)
x=7
break
case 7:case 1:return B.ao(v,w)}})
return B.ap($async$bhu,w)},
kmN(d){return A.nE9(d)},
nE9(d){var x=0,w=B.aq(y.H),v,u,t
var $async$kmN=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v={}
u=d.a.c
t=u.c
v.a=t.a
v.b=t.b
v.c=t.d
v.d=t.e
x=2
return B.ae(d.bbz(new A.knr(v,d),new A.kns(v,d),new D.e(u.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$kmN)
case 2:return B.ao(null,w)}})
return B.ap($async$kmN,w)},
nEc(d){return new A.knv(d)},
nLJ(d){return new G.a6(new A.ljb(d),null)},
nHv(d){var x,w=null,v=d.a.c,u=new D.e(v.b.b).qN(v.Q)
v=d.a.c
x=new D.e(v.b.b).pw(v.Q,!0)
v=d.a.c.b.b
return F.C(B.a([A.mRH(A4.F0,new A.kQg(d),48,new D.e(v).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),F.Q(B.J(w,w,w,new B.a2(!0,new G.a6(new A.kQh(d,u,x),w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),1),A.mRH(Av.RS,new A.kQi(d),48,new D.e(v).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,w,C.b,C.j,6,w,w)},
nHu(d){var x=d.a.c,w=x.w
return d.aFp(new D.e(x.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),d.lf(new A.kQf(w,d)))},
nHr(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.Q,j=l.hD(k),i=J.kx(7,y.k)
for(x=0;x<7;++x)i[x]=B.T(B.am(k),B.aw(k),B.aF(k)+x,0,0,0,0)
w=d.a.c.jc(k)
l=d.a.c
v=l.b.e
u=AY.vT(l)
l=d.c
l.toString
l=B.U(l,C.A)
l=l==null?m:l.gT()
t=(l==null?C.w:l).a7(1)
l=d.c
l.toString
l=E.bo(l)
s=(l==null?$.bn():l).a
l=d.c
l.toString
l=E.bo(l)
r=(l==null?$.bn():l).c
l=d.a.c.b.b
q=new D.e(l).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
p=new D.e(l).gnq()
o=E.mRj(m,q,m,u.b,m,new D.e(l).pO(w,v),160*C.i.H(t,1,1.6),u.a,p)
p=r.x
l=s.x
q=y.p
n=B.i(B.a([B.d(new D.e(d.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),m,m,m,m,m,m,m,m,m,p.u(l),m,m,m,m,m),B.d(new D.e(d.a.c.b.b).b4(v),m,m,m,m,m,m,m,m,m,r.c.u(s.w),m,m,m,m,m),B.d(new D.e(d.a.c.b.b).ps(w,v),m,m,m,m,m,m,m,m,m,p.u(l),m,m,m,m,m)],q),C.v,m,C.b,C.j,4,C.c)
l=B.a([],q)
if(t>1.4)C.d.D(l,B.a([B.R(o,m,m),n],q))
else l.push(F.C(B.a([o,F.Q(n,1)],q),C.h,m,C.b,C.j,18,m,m))
l.push(new G.a6(new A.kPT(d,i,j),m))
l.push(E.Sc(B.d(new D.e(d.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),!1,A7.e3,m,A.mYs(d)))
return B.i(l,C.k,m,C.b,C.j,10,C.c)},
nHq(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1=a4.a.c,a2=a1.Q,a3=a1.n2(a2)
a1=a4.c
a1.toString
a1=B.U(a1,C.A)
a1=a1==null?a0:a1.gT()
x=(a1==null?C.w:a1).a7(1)>=1.6
if(a3.length===0)return E.bIy(a0,A2.qF,a0,a0,B.d(new D.e(a4.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0))
a1=a4.a.c.pQ(a2,a5)
w=y.p
v=B.a([],w)
for(u=a4.a.c.nE(a2),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a4.a.c.b.b).oc(r)
p=a4.a.c
o=p.b.b
n=o===H.ao?"\u060c ":" \xb7 "
p=new D.e(o).b4(p.hD(a2)[B.b8(r)-1])
o=B.a([],w)
for(m=C.d.gaR(a3),l=new B.ma(m,new A.kPR(r));l.B();){k=m.gF()
j=a4.a.c.b.b
i=k.a
h=D.b_(i[3],j)
j=new D.e(j).h2(i[5])
g=new D.e(a4.a.c.b.b).h2(i[1])
f=a4.a.c
e=f.b.b===H.ao?"\u060c ":" \xb7 "
f=f.ci(i[4])
d=x?"\n"+new D.e(a4.a.c.b.b).b4(i[1]-i[5]):""
i=x?a0:new B.O(new D.e(a4.a.c.b.b).b4(i[1]-i[5]),a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0)
o.push(new E.Kp(new B.O(h,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),new B.O(j+"\u2013"+g+e+f+d,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),a0,i,a0,!1,!1,a0,a0,!1,a0,K.a_y,a0))}v.push(new E.a4W(r,new B.O(q+n+p,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0,a0),B.i(o,C.k,a0,C.b,C.j,0,C.c),!1,a0,a0))}return E.mR7(v,a1,B6.dL,!0,new A.kPS(a4,a2),y.k)},
kPU(d){var x=0,w=B.aq(y.H),v,u,t
var $async$kPU=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=new B.ak(null,y.cd)
x=2
return B.ae(d.bbz(new A.kPW(d,v),new A.kPX(d,v),new D.e(d.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$kPU)
case 2:u=f
t=d.c
if(t!=null&&u===!0)E.meM(t,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)
return B.ao(null,w)}})
return B.ap($async$kPU,w)},
mYs(d){return new A.kPY(d)},
nHs(d){return new A.kPZ(d)},
kQ9(d){var x=0,w=B.aq(y.H),v,u
var $async$kQ9=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=d.c
u.toString
x=2
return B.ae(E.cfK(new A.kQc(d),u,!0,y.y),$async$kQ9)
case 2:v=f
if(d.c!=null&&v===!0){u=d.a.c
u.f=!1
u.fm(H.bm)}return B.ao(null,w)}})
return B.ap($async$kQ9,w)},
nHt(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="System",f="Standard",e="Fieldwork Studio",d="Weekly target",a0="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a1="Wochenziel",a2=a5.a.c.b,a3=a2.b,a4=new D.e(a3).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a3=new D.e(a3).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a2.a
w=B.a([],y.J)
for(v=y.D,u=0;u<3;++u){t=L.iO[u]
s=new D.e(a5.a.c.b.b)
w.push(new E.pl(t,[s.j(g,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",g),s.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),s.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][t.a],v))}a3=E.aGQ(w,a3,new A.kQ3(a2),x,y.h)
x=a5.a.c.b.b
w=new D.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
v=a2.d
if(v==null)v=0
s=y.db
x=B.a([new E.pl(0,new D.e(x).j(g,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",g),s)],y.Y)
for(r=[1,1.5,2],u=0;u<3;++u){q=r[u]
p=new D.e(a5.a.c.b.b)
o=p.dI(C.i.a4(q*100))
n=o+"%"
x.push(new E.pl(q,p.j(n,o+"\u066a",n,o+"\xa0%"),s))}x=E.aGQ(x,w,new A.kQ4(a2),v,y.i)
w=new D.e(a5.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
v=a2.b
s=B.a([],y.V)
for(r=y.K,u=0;u<4;++u){m=H.ik[u]
s.push(new E.pl(m,m.c,r))}w=E.aGQ(s,w,new A.kQ5(a2),v,y.X)
v=new D.e(a5.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte")
s=a5.c
s.toString
s=E.bo(s)
if(s==null)s=$.bn()
r=a5.a.c.b.b
p=y.Z
n=y.p
l=B.i(B.a([new A.Ze(a4,h),a3,x,w,E.aGQ(B.a([new E.pl(X.wU,new D.e(r).j(f,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",f),p),new E.pl(A0.nO,new D.e(r).j("Comfortable","\u0645\u0631\u064a\u062d\u0629","\u3086\u3063\u305f\u308a","Komfortabel"),p),new E.pl(X.hA,new D.e(r).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),p)],y.Q),v,a5.a.d,s.e,y.by)],n),C.k,h,C.b,C.j,12,C.c)
s=a5.a.c
v=new D.e(s.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
s=B.d(s.d6("maya"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
p=a5.a.c
r=B.d(new D.e(p.b.b).j(e,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",e),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
s=E.CB(!1,h,E.mR9(h,p.d6("maya"),36),h,h,h,h,r,s,h)
r=B.d(new D.e(a5.a.c.b.b).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
r=B.a([s,E.CB(!0,h,AZ.F4,A.nHs(a5),h,!1,h,h,r,h)],n)
s=a5.a.c.b.b
p=new D.e(s).j(d,a0,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a1)
w=new D.e(s).j(d,a0,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a1)
x=a2.e
w=E.mRl(55,new A.kQ6(a2),new A.kQ7(a5),w,(x/60-5)/55)
x=E.h36(new D.e(s).b4(x),0)
s=new D.e(a5.a.c.b.b).b4(300)
a3=new D.e(a5.a.c.b.b).b4(3600)
a4=a5.c
a4.toString
a4=E.bo(a4)
if(a4==null)a4=$.bn()
k=a5.c
k.toString
k=E.bo(k)
if(k==null)k=$.bn()
j=B.i(B.a([new A.Ze(p,h),E.b7P(F.C(B.a([w,F.Q(new B.a2(!0,B.i(B.a([x,B.d(s+" \u2013 "+a3,h,h,h,h,h,h,h,h,h,a4.c.x.u(k.a.x),h,h,h,h,h)],n),C.v,h,C.b,C.j,6,C.c),h),1)],n),C.h,h,C.b,C.j,20,h,h),V.b7)],n),C.k,h,C.b,C.j,0,C.c)
k=a5.a.c.b.b
a4=new D.e(k).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
k=new D.e(k).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio.")
a3=a5.c
a3.toString
a3=E.bo(a3)
if(a3==null)a3=$.bn()
x=a5.c
x.toString
x=E.bo(x)
if(x==null)x=$.bn()
i=B.i(B.a([new A.Ze(a4,h),E.I0(B.d(k,h,h,h,h,h,h,h,h,h,a3.c.d.u(x.a.at),h,h,h,h,h),h,h,!1)],n),C.k,h,C.b,C.j,0,C.c)
return a5.aFp(new D.e(a5.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),new G.a6(new A.kQ8(l,new A.If(v,r,16,h),j,i),h))},
mYY(d){var x=d.c
x.toString
x=B.U(x,C.A)
x=x==null?null:x.gT()
if((x==null?C.w:x).a7(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
nJD(d){return d.aFq(new D.e(d.a.c.b.b).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),d.lf(new A.l3q(d)),B.a([E.vU(Ak.Bo,null,d.giz(),null,null,new D.e(d.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new G.cp(d.gj2(),d.z)],y.p))},
nIw(d,e,f,g){var x=null,w=new A.kWl(d),v=new A.kWm()
return B.i(B.a([v.$2(new A.Ze(e.c,x),new A.Ze(f.c,x)),v.$3$level(B.jO(new G.cp(w.$1(e),d.x),x,x,x),w.$1(f),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
nIT(d,e){var x,w,v=null,u=d.c
u.toString
x=E.bo(u)
if(x==null)x=$.bn()
u=d.c
u.toString
w=B.aD(u,!0)
if(E.bo(u)==null)$.bn()
u=d.c
u.toString
if(E.bo(u)==null)$.bn()
return w.dX(M.vK(v,v,x.a.gqP(),v,v,new A.kXc(x,e),v,v,!0,v,1,!1,new M.ce(1,650),v,v,v,1400,y.N))},
nJi(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jA("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj9()
v=B.aO(w).l("aV<1>")
u=B.aM(new B.aV(w,new A.l_j(j),v),v.l("b4.E"))
w=d.c
w.toString
w=E.bo(w)
t=(w==null?$.bn():w).a
w=d.c
w.toString
w=E.bo(w)
s=(w==null?$.bn():w).c
r=B.iB(d.a.c.z.a[0])
w=d.c
w.toString
w=B.U(w,C.A)
w=w==null?l:w.gT()
q=(w==null?C.w:w).a7(1)
w=new A.l_i(d,j,s,x,t)
v=C.i.H(q,1,1.5)
p=d.a
p=B.d(x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
if(x)o=t.ch.d7()>0.4?t.iX(K.el):t.iW(K.ec)
else o=t.at
n=y.p
o=F.C(B.a([new E.tn(x,l,8*v,AM.nj),new F.au(1,C.S,new E.I1(p,o,1,AN.mT),l)],n),C.h,l,C.b,C.j,8,l,l)
v=d.a
if(k)k=w.$1(v.c.a.e.$0())
else{k=v.c.jG(C.eB)
k=O.lz(new A.l_k(w),d.a.c.a.e.$0(),k,y.k)}w=i==null?l:i.a
v=t.gyA()
if(x)p=t.ch.d7()>0.4?t.iX(K.el):t.iW(K.ec)
else p=t.at
m=d.c
m.toString
m=M.bP(m)!==N.a8?C.ad:C.fQ
p=B.a([M.fp(new A.l_l(x,d,i,s),l,C.dN,m,new G.ax(w,y.cb),l,new B.jy(v,p),y.d1)],n)
if(x)p.push(B.d(d.a.c.ci(i.d)+A.mYY(d)+new D.e(d.a.c.b.b).oT(j.a),l,l,l,l,l,l,l,l,l,s.f.u(t.gyA()),l,l,l,l,l))
else{if(r!=null){w=r.a
w=w[1]===H.lL&&w[3]==="maya"}else w=!1
if(w){w=d.a.c
p.push(B.d(new D.e(w.b.b).lv(r,w.d6(r.a[3])),l,l,l,l,l,l,l,l,l,s.f.u(t.ax),l,l,l,l,l))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.f.u(t.gyA()),l,l,l,l,l))}return new G.cp(E.b7P(new G.a6(new A.l_m(x,d,q,u,new A.l_n(x,d,q,u),E.I0(B.i(B.a([o,k,B.i(p,C.k,l,C.b,C.j,2,C.c)],n),C.k,l,C.cO,C.j,8,C.c),AL.lJ,AB.Qx,x)),l),Z.aW),L.j2)},
nIo(d){var x,w,v,u=d.c
u.toString
u=E.bo(u)
if(u==null)u=$.bn()
x=d.c
x.toString
x=E.bo(x)
if(x==null)x=$.bn()
w=$.dz()
v=B.T(B.am(w),B.aw(w),B.aF(w)+(1-B.b8(w)),0,0,0,0)
return E.b7P(new G.a6(new A.kWj(d,d.a.c.jc(v),d.a.c.hD(v),new A.kWk(x.c,u.a,d)),null),Z.aW)},
nIB(d,e){var x,w,v,u,t=null,s=d.c
s.toString
s=E.bo(s)
if(s==null)s=$.bn()
x=d.a.c
w=x.z.a[4]
w=w==null?t:w.b
v=e.a
u=w===v
x=B.a([D.b_(e.b,x.b.b),x.ci(e.d)],y.s)
if(u)x.push(new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"))
return M.bL(t,!1,new A.kWC(e,s.a,d,u),e.y,t,!0,t,!0,t,t,!1,new G.ax("plan-"+v,y.O),!0,C.r,!1,t,t,t,new A.kWD(d,e),t,N.er,!1,t,C.d.aF(x,", "),t,t,t,t)},
mYM(d,e,f,g,h,i,j){var x,w,v,u,t,s=null,r=d.c
r.toString
r=E.bo(r)
x=(r==null?$.bn():r).a
r=d.c
r.toString
r=E.bo(r)
w=(r==null?$.bn():r).c
r=e?20:0
v=f?s:0
if(f)u=e?0:20
else u=s
t=y.p
return B.J(s,s,s,new B.ad(C.N,s,C.a0,C.n,B.a([new B.de(23,r,s,v,2,u,new B.az(x.ay,!0,s,s),s),new B.n(Ap.o6,F.C(B.a([new B.u(24,20,B.R(new E.tn(!1,s,9,new G.ax(g,y.O)),s,s),s),F.Q(B.i(B.a([B.d(i,s,s,s,s,s,s,s,s,s,w.x.d4(Ar.a5),s,s,s,s,s),B.d(j,s,s,s,s,s,s,s,s,s,w.e.u(x.at),s,s,s,s,s),B.d(h,s,s,s,s,s,s,s,s,s,w.f,s,s,s,s,s)],t),C.k,s,C.b,C.j,2,C.c),1)],t),C.v,s,C.b,C.j,12,s,s),s)],t),s),!0,s,s,s,s,s,!0,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,i+", "+j+", "+h,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)},
m9f(d){var x=0,w=B.aq(y.l),v
var $async$m9f=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae($.nhR(),$async$m9f)
case 3:v=new A.bHT(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$m9f,w)},
mtM(d){return AD.B_(new A.lrl(d),C.ad,null,C.ad,y.H)},
c77:function c77(d,e,f){this.c=d
this.d=e
this.a=f},
c7c:function c7c(){var _=this
_.e=_.d=$
_.c=_.a=null},
koB:function koB(d){this.a=d},
koC:function koC(d){this.a=d},
koH:function koH(d){this.a=d},
koI:function koI(d){this.a=d},
kpr:function kpr(d,e){this.a=d
this.b=e},
kpo:function kpo(d,e,f){this.a=d
this.b=e
this.c=f},
koQ:function koQ(d){this.a=d},
koN:function koN(d){this.a=d},
koO:function koO(d,e){this.a=d
this.b=e},
koP:function koP(d,e){this.a=d
this.b=e},
kp_:function kp_(d,e){this.a=d
this.b=e},
kpa:function kpa(d,e){this.a=d
this.b=e},
kpi:function kpi(d,e){this.a=d
this.b=e},
kpj:function kpj(d,e){this.a=d
this.b=e},
kpk:function kpk(d,e){this.a=d
this.b=e},
kpl:function kpl(d,e){this.a=d
this.b=e},
kpm:function kpm(d,e){this.a=d
this.b=e},
kpn:function kpn(d){this.a=d},
bNC:function bNC(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
hOX:function hOX(d,e){this.a=d
this.b=e},
hOW:function hOW(d,e){this.a=d
this.b=e},
hOV:function hOV(d,e,f){this.a=d
this.b=e
this.c=f},
hOS:function hOS(d,e){this.a=d
this.b=e},
hOR:function hOR(d,e){this.a=d
this.b=e},
hOT:function hOT(d){this.a=d},
hOU:function hOU(d,e){this.a=d
this.b=e},
dAN:function dAN(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
jEX:function jEX(d){this.a=d},
c73:function c73(d,e){this.a=d
this.b=e},
kow:function kow(d){this.a=d},
kov:function kov(d){this.a=d},
kos:function kos(d){this.a=d},
kop:function kop(d){this.a=d},
kom:function kom(d){this.a=d},
kof:function kof(d){this.a=d},
koe:function koe(d,e){this.a=d
this.b=e},
ko8:function ko8(){},
ko7:function ko7(d,e){this.a=d
this.b=e},
ko4:function ko4(d,e){this.a=d
this.b=e},
ko9:function ko9(d){this.a=d},
kny:function kny(d){this.a=d},
knB:function knB(){},
knY:function knY(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
knP:function knP(d){this.a=d},
knL:function knL(d){this.a=d},
knQ:function knQ(d){this.a=d},
knR:function knR(d,e){this.a=d
this.b=e},
knK:function knK(d,e){this.a=d
this.b=e},
kmF:function kmF(d,e,f){this.a=d
this.b=e
this.c=f},
kmE:function kmE(d,e){this.a=d
this.b=e},
kmH:function kmH(d){this.a=d},
kmI:function kmI(){},
kmJ:function kmJ(d,e,f){this.a=d
this.b=e
this.c=f},
kmK:function kmK(d,e,f){this.a=d
this.b=e
this.c=f},
kmL:function kmL(d,e,f){this.a=d
this.b=e
this.c=f},
knG:function knG(d){this.a=d},
knJ:function knJ(d,e){this.a=d
this.b=e},
knv:function knv(d){this.a=d},
kns:function kns(d,e){this.a=d
this.b=e},
knm:function knm(d,e){this.a=d
this.b=e},
knb:function knb(d,e){this.a=d
this.b=e},
kn3:function kn3(d,e){this.a=d
this.b=e},
knc:function knc(d,e){this.a=d
this.b=e},
kn_:function kn_(d,e){this.a=d
this.b=e},
knd:function knd(d,e){this.a=d
this.b=e},
kmZ:function kmZ(d,e){this.a=d
this.b=e},
kne:function kne(d,e){this.a=d
this.b=e},
kmY:function kmY(d,e){this.a=d
this.b=e},
knr:function knr(d,e){this.a=d
this.b=e},
knn:function knn(d,e){this.a=d
this.b=e},
kno:function kno(d,e,f){this.a=d
this.b=e
this.c=f},
knf:function knf(d){this.a=d},
bUN:function bUN(d,e,f){this.c=d
this.d=e
this.a=f},
iJI:function iJI(d){this.a=d},
iJH:function iJH(d,e,f){this.a=d
this.b=e
this.c=f},
ljb:function ljb(d){this.a=d},
kQg:function kQg(d){this.a=d},
kQh:function kQh(d,e,f){this.a=d
this.b=e
this.c=f},
kQi:function kQi(d){this.a=d},
kQf:function kQf(d,e){this.a=d
this.b=e},
kQe:function kQe(d,e){this.a=d
this.b=e},
kQd:function kQd(d){this.a=d},
kPT:function kPT(d,e,f){this.a=d
this.b=e
this.c=f},
kPS:function kPS(d,e){this.a=d
this.b=e},
kPR:function kPR(d){this.a=d},
kPY:function kPY(d){this.a=d},
kPX:function kPX(d,e){this.a=d
this.b=e},
kPW:function kPW(d,e){this.a=d
this.b=e},
kPV:function kPV(d,e){this.a=d
this.b=e},
kPZ:function kPZ(d){this.a=d},
kQc:function kQc(d){this.a=d},
kQa:function kQa(d){this.a=d},
kQb:function kQb(d){this.a=d},
kQ3:function kQ3(d){this.a=d},
kQ2:function kQ2(d,e){this.a=d
this.b=e},
kQ4:function kQ4(d){this.a=d},
kQ1:function kQ1(d,e){this.a=d
this.b=e},
kQ5:function kQ5(d){this.a=d},
kQ0:function kQ0(d,e){this.a=d
this.b=e},
kQ7:function kQ7(d){this.a=d},
kQ6:function kQ6(d){this.a=d},
kQ_:function kQ_(d,e){this.a=d
this.b=e},
kQ8:function kQ8(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aQ4:function aQ4(d,e){this.c=d
this.a=e},
c7W:function c7W(){this.d=$
this.c=this.a=null},
kQK:function kQK(d){this.a=d},
kQz:function kQz(d){this.a=d},
kQs:function kQs(d,e){this.a=d
this.b=e},
kQA:function kQA(d){this.a=d},
kQr:function kQr(d,e){this.a=d
this.b=e},
kQB:function kQB(d){this.a=d},
kQq:function kQq(d,e){this.a=d
this.b=e},
dbx:function dbx(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
i09:function i09(){},
i0a:function i0a(){},
i08:function i08(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
i05:function i05(d,e){this.a=d
this.b=e},
i06:function i06(d,e){this.a=d
this.b=e},
i07:function i07(d,e){this.a=d
this.b=e},
l3q:function l3q(d){this.a=d},
l2F:function l2F(d){this.a=d},
l14:function l14(){},
l15:function l15(d){this.a=d},
l16:function l16(d){this.a=d},
l1h:function l1h(d,e){this.a=d
this.b=e},
l1s:function l1s(d,e){this.a=d
this.b=e},
l33:function l33(){},
kWl:function kWl(d){this.a=d},
kWm:function kWm(){},
kXc:function kXc(d,e){this.a=d
this.b=e},
l_j:function l_j(d){this.a=d},
l_n:function l_n(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
l_u:function l_u(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
l_o:function l_o(d){this.a=d},
l_t:function l_t(d){this.a=d},
l_q:function l_q(d){this.a=d},
l_p:function l_p(d){this.a=d},
l_r:function l_r(d){this.a=d},
l_s:function l_s(){},
l_i:function l_i(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
l_k:function l_k(d){this.a=d},
l_l:function l_l(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
l_m:function l_m(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
kWk:function kWk(d,e,f){this.a=d
this.b=e
this.c=f},
kWj:function kWj(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kWD:function kWD(d,e){this.a=d
this.b=e},
kWC:function kWC(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
e50:function e50(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
la2:function la2(){},
biU:function biU(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lfk:function lfk(){},
led:function led(d,e,f){this.a=d
this.b=e
this.c=f},
lec:function lec(d,e){this.a=d
this.b=e},
lee:function lee(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lea:function lea(d,e){this.a=d
this.b=e},
leb:function leb(d){this.a=d},
lf1:function lf1(d){this.a=d},
lef:function lef(d){this.a=d},
leg:function leg(d){this.a=d},
leh:function leh(d){this.a=d},
lfV:function lfV(d){this.a=d},
lfA:function lfA(d,e){this.a=d
this.b=e},
lfB:function lfB(d){this.a=d},
ldK:function ldK(d){this.a=d},
lcG:function lcG(d){this.a=d},
lcT:function lcT(d){this.a=d},
lcH:function lcH(d){this.a=d},
lcI:function lcI(d){this.a=d},
ld3:function ld3(d){this.a=d},
Ze:function Ze(d,e){this.c=d
this.a=e},
hVp:function hVp(d){this.a=d},
If:function If(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
bHT:function bHT(d,e){this.c=d
this.a=e},
dVS:function dVS(d){var _=this
_.d=$
_.e=!1
_.f=d
_.c=_.a=null},
ka5:function ka5(d){this.a=d},
ka6:function ka6(d,e){this.a=d
this.b=e},
ka4:function ka4(d,e){this.a=d
this.b=e},
ka3:function ka3(d,e,f){this.a=d
this.b=e
this.c=f},
ka7:function ka7(d,e){this.a=d
this.b=e},
ka1:function ka1(d){this.a=d},
ka2:function ka2(d){this.a=d},
ka0:function ka0(d,e){this.a=d
this.b=e},
ka_:function ka_(d){this.a=d},
k9Z:function k9Z(d){this.a=d},
lrl:function lrl(d){this.a=d},
ca3:function ca3(d,e,f){this.c=d
this.d=e
this.a=f},
dWB:function dWB(){},
kcM:function kcM(d){this.a=d},
dVT:function dVT(d){this.a=d},
cPB(d,e,f,g,h){return new E.Si(d,h,e,g,f,null)},
cP2:function cP2(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h},
mRH(d,e,f,g){return new A.cPT(d,g,e,f,null)},
cPT:function cPT(d,e,f,g,h){var _=this
_.d=d
_.e=e
_.f=f
_.x=g
_.a=h},
h4d:function h4d(d,e,f){this.a=d
this.b=e
this.c=f},
mpw(d,e,f,g,h,i){return new E.YK(g,h,i,d,e,null,f,null)}},I,E,K,AE,O,AF,L,D,AG,AH,AI,Aa,AJ,Ab,Z,H,AK,Ac,Q,Ad,U,AL,AM,AN,AO,Ae,Af,AP,M,R,P,AQ,Ag,AR,A_,Ah,AS,Ai,AT,AU,AV,F,V,AW,N,AX,AY,AZ,W,B_,B0,Aj,B1,Ak,Al,Am,B2,B3,B4,A0,B5,B6,A1,B7,B8,B9,Ba,X,An,Ao,Bb
J=c[1]
B=c[0]
C=c[2]
Ap=c[761]
A2=c[984]
Aq=c[130]
Ar=c[353]
As=c[906]
S=c[791]
G=c[343]
A3=c[898]
At=c[1000]
Au=c[991]
A4=c[1006]
Av=c[1007]
A5=c[764]
Aw=c[390]
Y=c[997]
Ax=c[180]
Ay=c[1014]
Az=c[1016]
A6=c[438]
AA=c[957]
T=c[342]
A7=c[401]
AB=c[1035]
A8=c[1026]
A9=c[1042]
AC=c[1028]
AD=c[336]
A=a.updateHolder(c[51],A)
I=c[1079]
E=c[80]
K=c[905]
AE=c[416]
O=c[226]
AF=c[171]
L=c[921]
D=c[233]
AG=c[306]
AH=c[268]
AI=c[258]
Aa=c[372]
AJ=c[207]
Ab=c[309]
Z=c[498]
H=c[918]
AK=c[293]
Ac=c[332]
Q=c[206]
Ad=c[924]
U=c[195]
AL=c[953]
AM=c[950]
AN=c[951]
AO=c[337]
Ae=c[952]
Af=c[935]
AP=c[725]
M=c[328]
R=c[325]
P=c[354]
AQ=c[927]
Ag=c[979]
AR=c[974]
A_=c[366]
Ah=c[247]
AS=c[423]
Ai=c[544]
AT=c[297]
AU=c[934]
AV=c[194]
F=c[341]
V=c[363]
AW=c[255]
N=c[346]
AX=c[223]
AY=c[215]
AZ=c[948]
W=c[205]
B_=c[315]
B0=c[936]
Aj=c[962]
B1=c[954]
Ak=c[955]
Al=c[481]
Am=c[607]
B2=c[319]
B3=c[453]
B4=c[960]
A0=c[966]
B5=c[111]
B6=c[618]
A1=c[971]
B7=c[972]
B8=c[595]
B9=c[988]
Ba=c[163]
X=c[932]
An=c[313]
Ao=c[365]
Bb=c[981]
A.c77.prototype={
p(){return new A.c7c()}}
A.c7c.prototype={
geo(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.b_(x.as.b.b,w)
v=this.d=new F.cB(new B.dC(w,C.cJ,C.bF),$.a3())}return v},
gj0(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.b_(x.as.b.c,w)
v=this.e=new F.cB(new B.dC(w,C.cJ,C.bF),$.a3())}return v},
m(){var x=this.geo(),w=$.a3()
x.k1$=w
x.id$=0
x=this.gj0()
x.k1$=w
x.id$=0
this.R()},
cbS(){var x=this,w=null,v=x.a
if(v.c.a.c.jS(v.d).length===0)return E.bIy(w,Au.ww,w,w,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.re(v.c.a.c,v.d,new A.koB(x),new A.koC(x),L.kZ,w)},
b22(){return new AV.tz(new A.koH(this),new A.koI(this),null)},
cj(){var x=0,w=B.aq(y.H),v=this
var $async$cj=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cR(),$async$cj)
case 2:if(e&&v.c!=null)v.a.c.a.c.fv(null)
return B.ao(null,w)}})
return B.ap($async$cj,w)},
h(d){return new B.bx(new A.kpr(this,d),null,this.a.c.a.c,null)}}
A.bNC.prototype={
h(d){var x=this,w=null,v=x.d,u=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),t=x.c,s=x.e,r=B.d(t.h2(s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return E.CB(!1,w,A2.qF,new A.hOX(x,d),v+", "+t.h2(s),w,w,r,u,w)}}
A.dAN.prototype={
h(d){var x,w,v,u=null,t=this.c,s=t.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),r=B.a([],y._)
for(x=y.cy,w=0;w<3;++w){v=L.jn[w]
r.push(new E.Sj(v,new B.O([t.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),t.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),t.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][v.a],u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x))}return E.mRt(!0,this.e,r,s,this.d,y.W)}}
A.c73.prototype={
a8(){return"_TaskAction."+this.b}}
A.bUN.prototype={
h(d){return new G.a6(new A.iJI(this),null)}}
A.aQ4.prototype={
p(){return new A.c7W()}}
A.c7W.prototype={
gcn(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dz()
v=O.uG(x.i(0,B.T(B.am(w),B.aw(w),B.aF(w)+(1-B.b8(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aJ()
u.d=v
t=v}return t},
m(){var x=this.gcn()
x.k1$=$.a3()
x.id$=0
this.R()},
h(d){return new B.bx(new A.kQK(this),null,this.gcn(),null)}}
A.dbx.prototype={
h(d){var x,w=E.bo(d)
if(w==null)w=$.bn()
x=w.a
x=x.ch.d7()>0.4?x.iX(K.el):x.iW(K.ec)
return AK.hX(E.I0(new G.a6(new A.i08(this,w.c.x.u(x),C.q.cs(C.d.aL(this.e,480,new A.i09())+479,480)*480,new A.i0a()),null),null,Am.B1,!0),1.3,0)}}
A.e50.prototype={
h(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=E.bo(a5)
if(a4==null)a4=$.bn()
x=$.dz()
w=B.T(B.am(x),B.aw(x),B.aF(x)+(1-B.b8(x)),0,0,0,0)
x=this.d
v=C.q.cs(C.d.aL(x,480,new A.la2())+479,480)*480
u=this.c
t=u.b4(v)
s=a4.c.x
r=a4.a
q=r.ch
p=y.p
t=F.C(B.a([B.d(t,a3,a3,a3,a3,a3,a3,a3,a3,a3,s.u(q.d7()>0.4?r.iX(K.el):r.iW(K.ec)),a3,a3,a3,a3,a3),F.Q(new B.az(r.gyA().C(0.3),!0,Ai.mQ,a3),1)],p),C.ct,a3,C.b,C.j,6,a3,a3)
o=B.a([],p)
for(x=G.a0(x,0,y.q),n=J.P(x.a),x=x.b,m=new G.a1(n,x),l=y.O,k=this.e,j=r.p4,i=u.a===H.ao,h=j==null;m.B();){g=m.c
g=g>=0?new B.w(x+g,n.gF()):B.M(B.X())
f=g.a
e=g.b
g=B.T(B.am(w),B.aw(w),B.aF(w)+f,0,0,0,0)
g=u.gcw()[B.b8(g)-1]
d=u.b4(e)
a0=""+f
a1="today-day-slot-"+a0
if(e===0){if(h)a2=q.d7()>0.4?r.iX(K.o3):r.iW(As.no)
else a2=j
a1=new B.u(16,2,new B.az(a2.C(0.7),!0,a3,a3),new G.ax(a1,l))}else a1=new E.bIm(e/v,12,1,C.y,16,a3,new G.ax(a1,l))
if(k){a2=B.T(B.am(w),B.aw(w),B.aF(w)+f,0,0,0,0)
a2=(i?H.cq[B.b8(a2)-1]:u.gcw()[B.b8(a2)-1])[0]}else{a2=B.T(B.am(w),B.aw(w),B.aF(w)+f,0,0,0,0)
a2=i?H.cq[B.b8(a2)-1]:u.gcw()[B.b8(a2)-1]}a0=B.i(B.a([new F.bv(1,C.a9,new B.a7(Aw.bj,a3,a3,a1,a3),a3),new B.O(a2,a3,s.u(q.d7()>0.4?r.iX(K.el):r.iW(K.ec)),a3,a3,a3,a3,a3,a3,a3,1,a3,a3,a3,a3,a3,new G.ax("today-day-label-"+a0,l))],p),C.h,a3,C.b,C.j,4,C.c)
o.push(new F.bv(1,C.a9,new B.dg(new B.hj(a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,g+", "+d,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.o,a3,a3,a3,a3),!1,!1,a3,!0,!1,a0,a3),a3))}return E.I0(B.i(B.a([t,F.Q(F.C(o,C.k,a3,C.b,C.j,0,a3,a3),1)],p),C.k,a3,C.b,C.j,0,C.c),L.j3,I.ce4,!0)}}
A.biU.prototype={
gfL(){var x=this.d
return x===$?this.d=AF.B1(new A.lfk()):x},
m(){var x=this.e
x.k1$=$.a3()
x.id$=0
this.R()},
bbz(d,e,f,g){var x,w=this.c
w.toString
w=B.a4(w,C.af,y.w).w
x=this.c
if(w.a.a<600){x.toString
w=E.mwX(new A.led(e,d,g),x,f,g)}else{x.toString
w=E.cfK(new A.lee(this,d,f,e,g),x,!1,g)}return w},
NM(d){var x=B.aW()===C.bO||B.aW()===C.b0,w=this.c
w.toString
return AH.iG(w,new B.cI(d,!x,!1,!1,x,C.aO),!1)},
cR(){var x=0,w=B.aq(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cR=B.ar(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.gi8())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.cfK(new A.lf1(r),p,!0,y.y),$async$cR)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jI()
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
return B.ap($async$cR,w)},
bJ(d){return this.bhz(d)},
bhz(d){var x=0,w=B.aq(y.H),v,u=this,t
var $async$bJ=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cR(),$async$bJ)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fv(null)
x=6
return B.ae($.aE.gpH(),$async$bJ)
case 6:case 5:if(u.c!=null)u.a.c.fm(d)
case 1:return B.ao(v,w)}})
return B.ap($async$bJ,w)},
dE(d){return this.czc(d)},
czc(d){var x=0,w=B.aq(y.H),v=this,u,t
var $async$dE=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cR(),$async$dE)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fv(d)
return B.ao(null,w)}})
return B.ap($async$dE,w)},
hC(){var x,w=this,v=w.a.c
if(v.f){v=v.as
v=(v==null?null:v.gi8())===!0&&w.a.c.jI()}else v=!1
if(v){AJ.xl()
v=w.gfL()
x=w.c
x.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=x
E.meM(v,new D.e(w.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
eK(){var x=0,w=B.aq(y.H),v=this,u
var $async$eK=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bJ(H.bm),$async$eK)
case 2:if(v.c!=null&&v.a.c.r===H.bm){u=v.a.c
u.fm(H.bm)
u.CW=0
u.X()}return B.ao(null,w)}})
return B.ap($async$eK,w)},
ig(){var x=0,w=B.aq(y.H),v,u=this,t,s
var $async$ig=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:s=u.a.c
if(!s.f||u.r||s.CW!=null){x=1
break}s=u.c
s.toString
x=3
return B.ae(E.cfK(new A.lfV(u),s,!1,y.ch),$async$ig)
case 3:t=e
if(u.c!=null)if(t!=null)t.b.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$ig,w)},
gj2(){var x=this.a.c.b.b,w=new D.e(x).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
x=x===H.ao?"\u060c ":" \xb7 "
return E.vU(Al.jf,null,this.glm(),null,null,w+x+this.NM(C.fd))},
lf(d){var x,w,v=null,u=this.a.c
switch(u.y.a){case 1:u=d.$0()
break
case 2:u=u.b.b
x=B.d(new D.e(u).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=B.d(new D.e(u).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=this.c
w.toString
w=B.d(M.S(w).gi4(),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=new A.cP2(x,u,this.a.c.gea(),w,v)
u=w
break
case 0:u=B.J(v,v,v,I.eKg,!0,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,new D.e(u.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen"),v,v,!0,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)
break
default:u=v}return u},
h(d){return new B.bx(new A.ldK(this),null,this.a.c,null)},
aFq(d,e,f){var x,w=null,v=B.d(d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
v=E.cOM(f==null?B.a([this.gj2()],y.p):f,!1,w,v)
x=this.c
x.toString
x=B.a4(x,C.af,y.w).w.a.a
if(x>=1024)x=32
else x=x>=600?24:12
return A.cPB(new B.a7(C.N,w,1,new B.t(new B.E(0,1200,0,1/0),new B.n(new B.K(x,24,x,24),e,w),w),w),w,!0,!0,v)},
aFp(d,e){return this.aFq(d,e,null)}}
A.Ze.prototype={
h(d){return new G.a6(new A.hVp(this),null)}}
A.If.prototype={
h(d){return B.i(B.a([new A.Ze(this.c,null),E.mRm(this.d,this.e,null)],y.p),C.k,null,C.b,C.j,0,C.c)}}
A.bHT.prototype={
p(){return new A.dVS(new B.ak(null,y.t))}}
A.dVS.prototype={
gfZ(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pd()
w=O.v6(x,v.a.c,$.nh3())
w.dt()
v.d!==$&&B.aJ()
v.d=w
u=w}return u},
m(){this.gfZ().m()
this.R()},
h(d){return new B.bx(new A.ka5(this),null,this.gfZ().b,null)}}
A.ca3.prototype={
p(){var x=null,w=y.z
return new A.biU(new F.cB(V.bt,$.a3()),new B.ak(x,y.bs),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
A.dWB.prototype={
mO(d){return C.d.co(L.io,new A.kcM(d))},
f5(d){return this.cwI(d)},
cwI(d){var x=0,w=B.aq(y.cr),v
var $async$f5=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=d.ghL()==="en"?K.a0A:new A.dVT(new D.e(B5.h0G(d.ghL())))
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$f5,w)},
mC(d){return!1}}
A.dVT.prototype={
a1v(d){return this.a.oP(d)}}
A.cP2.prototype={
h(d){var x,w=this,v=null,u=E.bo(d)
if(u==null)u=$.bn()
x=B.a([E.mRv(w.r,w.e,w.f,w.d)],y.p)
return E.ms(d,B.R(new B.t(AE.jI,new B.n(Aa.cY,B.i(x,C.k,v,C.b,C.f,0,C.c),v),v),v,v),u.at.bK,v)}}
A.cPT.prototype={
h(d){var x=E.bo(d)
if(x==null)x=$.bn()
return E.ms(d,this.byf(d),x.at.U,null)},
byf(d){var x=null,w=E.bo(d)
if(w==null)w=$.bn()
return M.bL(x,!1,new A.h4d(this,w.a,w),x,x,!0,x,!1,x,x,!1,x,!0,C.r,!1,x,x,x,this.f,x,N.ag,!1,x,this.e,x,x,x,x)}}
var z=a.updateTypes(["z(h7)","Sd(c)","~(ki)","bI<~>()","hz(c)","fg(c)","b7K(c,~(),z)","a6()","b7M(c,Y<x>)","kz<l>(c,E)","YI<~>(b(c))","Si(c)","ba(c,cB,~()?)","ky<a8?>(c,b?)","~(ep)","aGO(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dV?,l,+(l,l,l,l)),z,ji))","~(eo)","~(en)","hz(c,E)","Sd(c,~(~()))","aQ4(c)","~(So)","~(eR)","~(ek)","If(c,iI<aX>)","b(If)","Bj(c,k4)","bt(c,W<V>,b?)","NH(c,e1)","CC(c,bY,W<V>)","Kp(c,W<V>,b?)","~()","a51(b)","a6(c,b?)","~(FV)","CU(c,dW,hH)","b7O(c,hE)","aGL(c,b?)","~(qx)","v7(dE)","hr(c,b?)","~(bY)"])
A.koB.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c.c
v.toString
v=E.bo(v)
if(v==null)v=$.bn()
w=w.a.c.c
w.toString
w=E.bo(w)
if(w==null)w=$.bn()
return B.d(e,x,x,x,x,x,x,x,x,x,v.c.x.u(w.a.x),C.a1,x,x,x,x)},
$S:61}
A.koC.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.b_(t[5],u)
x=t[2]
v=v.d6(x)
w=t[0]
return E.cPn(null,x==="maya",e.c,v,t[3],u,w)},
$S:z+15}
A.koH.prototype={
$1(d){var x=this.a.a
return x.c.a.c.ms(x.d,d)},
$S:1}
A.koI.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.Q(E.NI(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,S.pa,x),1),E.vU(AA.pK,x,f,x,x,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.ct,x,C.b,C.j,10,x,x)},
$S:z+12}
A.kpr.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.kpo(x,v,this.b),null,v,null)},
$S:11}
A.kpo.prototype={
$2(a9,b0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Estimate (minutes)",g="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",f="\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e="Sch\xe4tzung (Minuten)",d=this.a,a0=this.b,a1=d.a.c.a.c.jS(a0.b.a),a2=d.a.c.a.c.x===H.h8,a3=B.a4(this.c,C.af,y.w).w.a.a>=600,a4=a0.b,a5=a0.c?a0.jB(new D.e(d.a.c.a.c.b.b)):C.dI,a6=d.a.c,a7=a6.a.c.b.b,a8=B.d(new D.e(a7).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
a8=E.cOM(C.aE,!1,E.vU(A4.F0,i,d.gik(),i,i,new D.e(a7).j("Back","\u0631\u062c\u0648\u0639","\u623b\u308b","Zur\xfcck")),a8)
if(a2)a6=a3?i:d.b22()
else{a6=a6.NM(C.cZ)
a7=B.d(new D.e(d.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
a6=E.mRF(E.Sc(a7,!1,Y.oS,i,a0.gi8()?d.a.c.giq():i),a6)}a7=d.a.c.a.c
x=a7.x
a7=a7.b.b
w=y.p
a7=B.a([E.mpy(new A.koN(d),x.a,B.a([B.d(new D.e(a7).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),B.d(new D.e(a7).q8(a1.length),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)],w))],w)
if(a2){a0=B.a([d.cbS()],w)
if(a3)a0.push(d.b22())
C.d.D(a7,a0)}else{x=E.h36(a4.a,0)
v=new D.e(d.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
v=E.NI(i,!1,d.geo(),!0,i,a5.v(0,"title"),i,i,i,i,i,i,i,v,1,i,!1,new A.koO(d,a0),i,i,i,i,i,i,S.pa,i)
u=new D.e(d.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
u=E.NI(i,!1,d.gj0(),!0,i,i,i,i,i,i,i,i,i,u,5,3,!1,new A.koP(d,a0),i,i,i,i,i,i,S.pa,i)
t=new D.e(d.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
s=y.s
r=B.a([],s)
for(q=0;q<3;++q)r.push(H.bn[q].a)
p=d.a.c.a.c
o=y.N
r=E.mpr(i,a5.v(0,"project"),i,p.gl3(),t,new A.kp_(a0,a4),r,!0,a4.d,o)
t=d.a.c.a.c.b.b
p=new D.e(t).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=new D.e(t).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=new D.e(t).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder")
s=B.a([],s)
for(q=0;q<5;++q)s.push(H.bX[q].a)
m=d.a.c.a.c
o=E.mpr(t,a5.v(0,"assignee"),n,m.gl2(),p,new A.kpa(a0,a4),s,!0,a4.e,o)
s=new D.e(d.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
p=B.T(2020,1,1,0,0,0,0)
m=B.T(2040,12,31,0,0,0,0)
m=E.mRf($.dz(),a5.v(0,"due"),p,s,m,a0.grr(),a4.f)
s=new D.e(d.a.c.a.c.b.b).j(h,g,f,e)
p=a5.v(0,"estimate")
n=C.q.H(a4.r,5,480)
t=d.a.c.a.c.b.b
l=new D.e(t).j(h,g,f,e)
t=new D.e(t).Ho(new D.e(t).j(h,g,f,e),!1)
k=d.a.c.a.c.b.b
s=E.bIb(new B.a7(C.F,i,i,E.mRw(t,new D.e(k).Ho(new D.e(k).j(h,g,f,e),!0),480,5,new A.kpi(a0,a4),l,5,n),i),!0,p,i,!1,s,!1)
p=d.a.c.a.c.b.b
n=E.bIb(new A.dAN(new D.e(p),a4.w,new A.kpj(a0,a4),i),!0,i,i,!1,new D.e(p).j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),!1)
p=new D.e(p).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
l=B.a([],w)
for(t=a4.x.a,q=0;q<3;++q){j=H.i_[q]
k=new D.e(d.a.c.a.c.b.b)
l.push(new E.bI0(new B.O([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][j.a],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),t.k(0,j),new A.kpk(a0,j),i))}t=E.bIb(AT.i2(l,V.au,8,8),!0,i,i,!1,p,!1)
p=d.a.c.a.c.b.b
l=a4.z
p=B.a([E.mRa(!1,B.d(new D.e(p).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),!1,new A.kpl(a0,a4),a4.y),K.zC,new E.Kp(B.d(new D.e(p).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,i,i,i,!1,!1,i,i,l,new A.kpm(a0,a4),K.b1b,i)],w)
if(l){l=d.a.c.a.c.b.b
p.push(new A.bNC(new D.e(l),new D.e(l).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a4.Q,new A.kpn(a0),i))}C.d.D(a7,B.a([new B.a7(C.F,i,i,x,i),v,u,r,o,m,s,n,t,E.I0(B.i(p,C.k,i,C.b,C.j,5,C.c),i,Am.B1,!1)],w))}return F.q4(!1,A.cPB(B.i(a7,C.k,i,C.b,C.j,14,C.c),a6,!1,!0,a8),new A.koQ(d),y.cM)},
$S:z+13}
A.koQ.prototype={
$2(d,e){if(!d)this.a.cj()},
$S:83}
A.koN.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B4.lX[d]
x.X()
return null},
$S:2}
A.koO.prototype={
$1(d){return this.b.pq(d,this.a.a.c.a.c.b.b)},
$S:1}
A.koP.prototype={
$1(d){return this.b.pm(d,this.a.a.c.a.c.b.b)},
$S:1}
A.kp_.prototype={
$1(d){var x=this.a
x.b=this.b.p7(d)
x.X()
return null},
$S:1}
A.kpa.prototype={
$1(d){var x=this.a
x.b=this.b.p0(d)
x.X()
return null},
$S:1}
A.kpi.prototype={
$1(d){var x=this.a
x.b=this.b.p5(d)
x.X()
return null},
$S:2}
A.kpj.prototype={
$1(d){var x=this.a
x.b=this.b.p6(d)
x.X()
return null},
$S:z+14}
A.kpk.prototype={
$1(d){return this.a.o2(this.b)},
$S:3}
A.kpl.prototype={
$1(d){var x=this.a
x.b=this.b.nR(d)
x.X()
return null},
$S:3}
A.kpm.prototype={
$1(d){var x=this.a
x.b=this.b.ob(d)
x.X()
return null},
$S:3}
A.kpn.prototype={
$1(d){var x=this.a
x.b=x.b.p8(d)
x.X()
return null},
$S:2}
A.hOX.prototype={
$0(){return this.bgO()},
bgO(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.e
t.a=new E.So(C.q.cs(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.ae(E.cfK(new A.hOW(t,s),r,!1,y.q),$async$$0)
case 2:u=e
if(r.e!=null&&u!=null)s.f.$1(u)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.hOW.prototype={
$1(d){return new Ah.fg(new A.hOV(this.a,this.b,d),null)},
$S:z+5}
A.hOV.prototype={
$2(d,e){var x,w=null,v=this.b,u=v.d,t=B.d(u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),s=this.a
u=B.R(E.mRD(1,new A.hOS(s,e),u,s.a),w,w)
v=v.c
x=this.c
return E.b7I(B.a([E.b7C(B.d(v.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,new A.hOT(x)),E.Sc(B.d(v.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),!1,w,w,new A.hOU(s,x))],y.p),u,t)},
$S:z+19}
A.hOS.prototype={
$1(d){return this.b.$1(new A.hOR(this.a,d))},
$S:z+21}
A.hOR.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.hOT.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.hOU.prototype={
$0(){var x=this.a.a
B.aD(this.b,!1).aU(x.a*60+x.b)
return null},
$S:0}
A.jEX.prototype={
$1(d){return new D.e(this.a.a.c.b.b).b4(C.i.a4(d))},
$S:4}
A.kow.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iN()},
$S:95}
A.kov.prototype={
$1(d){return A.mtM(new A.kos(this.a))},
$S:93}
A.kos.prototype={
$1(d){var x=this.a
return new B.bx(new A.kop(x),null,x.a.c,null)},
$S:136}
A.kop.prototype={
$2(d,e){return new G.a6(new A.kom(this.a),null)},
$S:z+33}
A.kom.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.wK(new A.ko7(w,x),new A.ko8(),new A.ko9(w),new A.koe(w,x),454,new A.kof(w),v,null,y.N)},
$S:z+9}
A.kof.prototype={
$1(d){if(d==null)this.a.a.c.fv(null)},
$S:63}
A.koe.prototype={
$1(d){var x=this.a
return x.gfL().tz(A.nEl(x),this.b)},
$S:7}
A.ko8.prototype={
$1(d){return E.mpu(d,null,y.H)},
$S:z+10}
A.ko7.prototype={
$2(d,e){var x=this.a
return x.gfL().tm(new G.a6(new A.ko4(e,x),null),this.b)},
$S:92}
A.ko4.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c77(this.b,x,new G.ax(x,y.O))}return x},
$S:10}
A.ko9.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.cOM(C.aE,!1,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.ex&&u.gjD().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.cPB(A.nLJ(AW.pM(E.bIy(w,Bb.JY,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,x),!1,!1,!1,u)),w,!1,!1,t)},
$S:z+11}
A.kny.prototype={
$0(){return A.mXf(this.a)},
$S:0}
A.knB.prototype={
$1(d){return d.lp()},
$S:z+2}
A.knY.prototype={
$0(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=o.a.c.b.b,m=new D.e(n).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
n=E.mRs(new D.e(n).j("Clear","\u0645\u0633\u062d","\u30af\u30ea\u30a2","Leeren"),o.e,m,new A.knP(o),new D.e(n).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"))
m=B.a([],y.r)
x=o.a.c
if(!x.e){w=x.b.b
v=new D.e(w).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
x=new D.e(w).dI(x.c.gj8())
m.push(new B.ZK(A.nEc(o),v+" ("+x+")"))}x=o.a.c
w=x.e
x=x.b.b
x=w?new D.e(x).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(x).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen")
m.push(new B.ZK(new A.knQ(o),x))
x=o.a.c
if(x.e)m.push(new B.ZK(x.goR(),new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen")))
x=o.a.c
w=x.e
x=x.b.b
x=w?new D.e(x).oS(q.b.a.a):new D.e(x).oP(q.c.length)
v=o.c
v.toString
v=E.bo(v)
if(v==null)v=$.bn()
u=o.c
u.toString
u=E.bo(u)
if(u==null)u=$.bn()
t=y.p
w=B.a([n,new A.bUN(m,!1,p),B.J(p,p,p,B.d(x,p,p,p,p,p,p,p,p,p,v.c.e.u(u.a.w),p,p,p,p,p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,w,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)],t)
if(o.a.c.e)w.push(new B.a7(C.F,p,1,A.nE6(o),p))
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
w.push(E.bIy(m,p,u,n?A.nEf(o):p,x))}else{m=B.a([],t)
for(x=n.length,r=0;r<n.length;n.length===x||(0,B.H)(n),++r)C.d.D(m,B.a([K.zC,new B.aH(new A.knR(o,n[r]),p)],t))
w.push(E.I0(B.i(m,C.k,p,C.b,C.j,0,C.c),p,C.G,!1))}return B.i(w,C.k,p,C.b,C.j,10,C.c)},
$S:290}
A.knP.prototype={
$1(d){var x=this.a.a.c
new A.knL(d).$1(x.c)
x.X()
return null},
$S:1}
A.knL.prototype={
$1(d){return d.c=this.a},
$S:z+2}
A.knQ.prototype={
$0(){return this.a.a.c.pt()},
$S:0}
A.knR.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=y.N,m=this.b,l=m.a
if(!T.fR(o.a.c.d,n).a.k(0,l)){x=o.a.c.as
w=(x==null?p:x.b.a)===l}else w=!0
x=o.c
x.toString
x=E.bo(x)
v=(x==null?$.bn():x).a
x=w?B.dB(v.fy.C(0.12),v.Q):p
u=w?v.id:C.D
t=o.a.c
s=B.d(D.b_(m.b,t.b.b),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
t=t.ci(m.d)
r=o.a.c.b.b
q=r===H.ao?"\u060c ":" \xb7 "
r=new D.e(r).hP(m.f)
t=B.d(t+q+B.kp(r," ","\xa0"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
r=o.a.c
if(r.e){q=B.b2(T.fR(r.d,n).a.k(0,l)?At.rV:Af.oR,p,p,p,p,p,p,p,p,p,p,18,p,p)
r=q}else r=new E.tn(!m.y,p,8,p)
s=F.Q(E.CB(!1,p,r,new A.knK(o,m),p,!1,p,t,s,p),1)
n=B.ct([l],n)
t=o.a.c.b.b
m=new D.e(t).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return B.J(p,p,p,new B.ac(new B.aj(x,p,new B.iz(C.p,new B.al(u,3,C.K,-1),C.p,C.p),p,p,p,p,C.V),C.R,new B.n(I.cd_,F.C(B.a([s,A.nEi(o,n,m+(t===H.ao?"\u060c ":" \xb7 ")+l)],y.p),C.h,p,C.b,C.j,0,p,p),p),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,w,p,p,p,p,p,p,p,p,C.o,p)},
$S:313}
A.knK.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mR(v.a):x.dE(v)},
$S:0}
A.kmF.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.A)
for(x=J.P(e),w=this.b;x.B();)t.push(w[x.gF()])
return E.mpt(!0,new A.kmE(v,this.c),t,u)},
$S:z+8}
A.kmE.prototype={
$3(d,e,f){var x=new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr")
return E.vU(A5.nA,null,this.b?null:e,f,null,x)},
$S:z+6}
A.kmH.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+0}
A.kmI.prototype={
$1(d){return d.y},
$S:z+0}
A.kmJ.prototype={
$0(){return A.bhu(this.a,this.b,I.f95,this.c)},
$S:0}
A.kmK.prototype={
$0(){return A.bhu(this.a,this.b,I.f98,this.c)},
$S:0}
A.kmL.prototype={
$0(){return A.bhu(this.a,this.b,I.f9b,this.c)},
$S:0}
A.knG.prototype={
$3(d,e,f){return E.vU(A5.nA,null,e,f,null,this.a)},
$S:z+6}
A.knJ.prototype={
$0(){var x=this.a.a.c,w=x.a
w.po(this.b)
x.z=w.giV()
x.X()
return null},
$S:0}
A.knv.prototype={
$0(){return A.kmN(this.a)},
$S:8}
A.kns.prototype={
$1(d){return new Ah.fg(new A.knm(this.a,this.b),null)},
$S:z+5}
A.knm.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.b,p=new D.e(q.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status"),o=this.a,n=o.a,m=B.a([],y.P)
for(x=y.aj,w=0;w<3;++w){v=L.jg[w]
u=new D.e(q.a.c.b.b)
m.push(new E.pl(v,[u.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),u.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),u.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][v.a],x))}p=E.aGQ(m,p,new A.knb(o,e),n,y.b3)
n=new D.e(q.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
m=o.b
x=B.a([],y.o)
for(u=y.g,w=0;w<3;++w){v=L.jk[w]
t=new D.e(q.a.c.b.b)
x.push(new E.pl(v,[t.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),t.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),t.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][v.a],u))}u=y.p
m=B.a([p,E.aGQ(x,n,new A.knc(o,e),m,y.B)],u)
n=new D.e(q.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
x=y.s
p=B.a([],x)
for(w=0;w<3;++w)p.push(H.bn[w].a)
t=q.a.c
s=y.N
p=E.mpq(r,r,t.gl3(),n,new A.knd(o,e),p,r,o.c,s)
t=new D.e(t.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
x=B.a([],x)
for(w=0;w<5;++w)x.push(H.bX[w].a)
return B.i(B.a([new U.id(m,180,12,r),new U.id(B.a([p,E.mpq(r,r,q.a.c.gl2(),t,new A.kne(o,e),x,r,o.d,s)],u),180,12,r)],u),C.k,r,C.b,C.f,12,C.c)},
$S:128}
A.knb.prototype={
$1(d){return this.b.$1(new A.kn3(this.a,d))},
$S:z+16}
A.kn3.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.knc.prototype={
$1(d){return this.b.$1(new A.kn_(this.a,d))},
$S:z+17}
A.kn_.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.knd.prototype={
$1(d){return this.b.$1(new A.kmZ(this.a,d))},
$S:19}
A.kmZ.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kne.prototype={
$1(d){return this.b.$1(new A.kmY(this.a,d))},
$S:19}
A.kmY.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.knr.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.ZK(new A.knn(x,d),new D.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen")),new B.ZK(new A.kno(this.a,x,d),new D.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"))],y.r)},
$S:1557}
A.knn.prototype={
$0(){A.mXf(this.a)
this.b.$0()},
$S:0}
A.kno.prototype={
$0(){var x=this.b.a.c
new A.knf(this.a).$1(x.c)
x.X()
this.c.$0()},
$S:0}
A.knf.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+2}
A.iJI.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=E.bo(d)
if(j==null)j=$.bn()
x=this.a
w=x.c
v=J.cM(w)
u=v.co(w,new A.iJH(j,d,(e.b-6*(v.gag(w)-1))/v.gag(w)))
t=B.a([],y.j)
for(s=G.a0(w,0,y.F),r=J.P(s.a),s=s.b,q=new G.a1(r,s),x=x.d;q.B();){p=q.c
p=p>=0?new B.w(s+p,r.gF()):B.M(B.X())
o=p.b
p=x&&p.a===v.gag(w)-1
n=o.b
m=o.a
if(p)t.push(new E.A7(new B.O(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,!1,!1,K.a_g,k))
else t.push(new E.A7(new B.O(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,!1,!1,K.MA,k))}if(u)x=B.i(t,C.k,k,C.b,C.j,6,C.c)
else{x=B.a([],y.p)
for(w=t.length,l=0;l<t.length;t.length===w||(0,B.H)(t),++l)x.push(new F.bv(1,C.a9,t[l],k))
x=F.C(x,C.h,k,C.b,C.j,6,k,k)}return x},
$S:44}
A.iJH.prototype={
$1(d){var x=null,w=B.b9(x,x,x,x,x,x,x,x,x,this.a.c.e,d.b),v=this.b,u=v.q(y.I).w
v=B.U(v,C.A)
v=v==null?x:v.gT()
return W.jU(x,w,u,v==null?C.w:v)+48>this.c},
$S:1558}
A.ljb.prototype={
$2(d,e){var x=null
return F.a5(new B.t(new B.E(0,1/0,e.d,1/0),B.R(this.a,x,x),x),C.n,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+18}
A.kQg.prototype={
$0(){return this.a.a.c.k9(-1)},
$S:0}
A.kQh.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.c
s.toString
s=E.bo(s)
if(s==null)s=$.bn()
t=t.c
t.toString
t=E.bo(t)
if(t==null)t=$.bn()
x=s.c.c.u(t.a.at)
t=this.b
s=B.b9(u,u,u,u,u,u,u,u,u,x,t)
w=d.q(y.I).w
v=B.U(d,C.A)
v=v==null?u:v.gT()
return B.d(W.jU(u,s,w,v==null?C.w:v)<=e.b?t:C.z.k7(this.c," \u2013 "," \u2013\n"),u,u,u,u,u,u,u,u,u,x,C.a1,u,u,u,u)},
$S:99}
A.kQi.prototype={
$0(){return this.a.a.c.k9(1)},
$S:0}
A.kQf.prototype={
$0(){return new G.a6(new A.kQe(this.a,this.b),null)},
$S:z+7}
A.kQe.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=e.b,p=q>=740,o=this.a.a,n=this.b,m=y.p,l=B.a([],m)
for(x=0;x<2;++x){w=Ad.eS[x]
v=new D.e(n.a.c.b.b)
l.push(new B.O([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}u=E.mpy(new A.kQd(n),o,l)
t=E.I0(A.nHv(n),r,r,!1)
l=B.a([],m)
if(p)l.push(F.C(B.a([F.Q(u,1),new B.u(360,r,t,r)],m),C.h,r,C.b,C.j,24,r,r))
else C.d.D(l,B.a([u,t],m))
switch(o){case 0:q=A.nHr(n)
n=A.nHq(n,p)
q=p?F.C(B.a([F.Q(q,5),F.Q(n,6)],m),C.v,r,C.b,C.j,24,r,r):B.i(B.a([q,n],m),C.k,r,C.b,C.j,18,C.c)
break
case 1:q=p?(q-24)/2:r
s=A.nD6(n)
if(q==null){q=B.a([new U.id(A.mWn(n),150,12,r),A.mW4(n)],m)
if(s!=null)q.push(s)
q.push(A.mVL(n,220))}else{o=B.aM(A.mWn(n),y.l)
if(s!=null)o.push(s)
q=B.a([new U.id(o,150,12,r),new U.id(B.a([A.mW4(n),A.mVL(n,Math.max(220,q*7/12-48))],m),300,24,r)],m)}q=B.i(q,C.k,r,C.b,C.j,16,C.c)
break
default:q=r}l.push(q)
return B.i(l,C.k,r,C.b,C.j,16,C.c)},
$S:16}
A.kQd.prototype={
$1(d){var x=this.a.a.c
x.w=Ad.eS[d]
x.X()
return null},
$S:2}
A.kPT.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.U(d,C.A)
o=o==null?p:o.gT()
o=(o==null?C.w:o).a7(1)
x=this.a
w=B.a([new D.e(x.a.c.b.b).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")],y.s)
for(v=this.b,u=this.c,t=0;t<7;++t){s=x.a.c.b.b
r=v[t]
w.push(new D.e(s).gcw()[B.b8(r)-1]+" "+new D.e(s).b4(u[t]))}q=C.d.aF(w,", ")
return B.J(p,p,p,new B.a2(!0,new A.dbx(new D.e(x.a.c.b.b),v,u,e.b/o<290,p),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,q,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)},
$S:110}
A.kPS.prototype={
$1(d){var x=this.a.a.c
x.cx.a1(0,this.b,d)
x.X()
return null},
$S:118}
A.kPR.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:88}
A.kPY.prototype={
$0(){return A.kPU(this.a)},
$S:8}
A.kPX.prototype={
$1(d){return new A.aQ4(this.a.a.c,this.b)},
$S:z+20}
A.kPW.prototype={
$1(d){return B.a([new B.ZK(new A.kPV(this.b,d),new D.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"))],y.r)},
$S:1559}
A.kPV.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.oW(x.gcn())
if(x===!0)this.b.$1(!0)},
$S:0}
A.kPZ.prototype={
$0(){return A.kQ9(this.a)},
$S:8}
A.kQc.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.b7I(B.a([E.b7C(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.kQa(d)),E.k6(B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.kQb(d))],y.p),x,v)},
$S:z+1}
A.kQa.prototype={
$0(){B.aD(this.a,!1).aU(!1)
return null},
$S:0}
A.kQb.prototype={
$0(){B.aD(this.a,!1).aU(!0)
return null},
$S:0}
A.kQ3.prototype={
$1(d){var x=this.a
new A.kQ2(x,d).$0()
x.X()
return null},
$S:z+22}
A.kQ2.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kQ4.prototype={
$1(d){var x=this.a
new A.kQ1(x,d).$0()
x.X()
return null},
$S:9}
A.kQ1.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.kQ5.prototype={
$1(d){var x=this.a
new A.kQ0(x,d).$0()
x.X()
return null},
$S:z+23}
A.kQ0.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kQ7.prototype={
$1(d){return new D.e(this.a.a.c.b.b).b4(C.i.a4(5+d*55)*60)},
$S:4}
A.kQ6.prototype={
$1(d){var x=this.a
new A.kQ_(x,d).$0()
x.X()
return null},
$S:9}
A.kQ_.prototype={
$0(){return this.a.e=C.i.a4(5+this.b*55)*60},
$S:0}
A.kQ8.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=x.d,r=y.p
return e.b>=720?F.C(B.a([F.Q(v,6),F.Q(B.i(B.a([u,t,s],r),C.k,w,C.b,C.j,20,C.c),5)],r),C.v,w,C.b,C.j,24,w,w):B.i(B.a([u,v,t,s],r),C.k,w,C.b,C.j,16,C.c)},
$S:44}
A.kQK.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gcn(),p=q.f?q.jB(r):C.dI,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.rk(q.a,q.b),m=B.T(2020,1,1,0,0,0,0),l=B.T(2040,12,31,0,0,0,0)
n=E.mRg($.dz(),p.v(0,"start"),m,o,l,q.gq1(),n)
l=p.v(0,"end")
l=E.I0(E.bIb(new A.bNC(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.kQz(t),u),!0,l,u,!1,u,!1),u,C.G,!1)
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.G)
for(x=y.c9,w=0;w<3;++w){v=H.bn[w]
m.push(new E.pl(v.a,D.b_(v.b,s),x))}s=E.aGQ(m,o,new A.kQA(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
o=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.i(B.a([n,l,s,E.NI(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,o,u,u,q,4,2,!1,new A.kQB(t),u,u,u,u,u,u,S.pa,u)],y.p),C.k,u,C.b,C.f,10,C.c)},
$S:85}
A.kQz.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.kQs(x,d).$0()
w.X()
return null},
$S:2}
A.kQs.prototype={
$0(){return this.a.gcn().c=this.b},
$S:0}
A.kQA.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.kQr(x,d).$0()
w.X()
return null},
$S:1}
A.kQr.prototype={
$0(){return this.a.gcn().d=this.b},
$S:0}
A.kQB.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.kQq(x,d).$0()
w.X()
return null},
$S:1}
A.kQq.prototype={
$0(){return this.a.gcn().e=this.b},
$S:0}
A.i09.prototype={
$2(d,e){return e>d?e:d},
$S:37}
A.i0a.prototype={
$2$align(d,e){var x,w=null,v=e==null?C.h:e,u=B.a([],y.p)
for(x=0;x<7;++x)u.push(new F.bv(1,C.a9,d.$1(x),w))
return F.C(u,v,w,C.b,C.j,0,w,w)},
$1(d){return this.$2$align(d,null)},
$S:1560}
A.i08.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=v.c,t=x.b,s=Aq.a5x(d,v.e,e.b/7-2,t,u),r=u.j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden"),q=u.a===H.ao?"\u060c ":" \xb7 ",p=x.c,o=x.d
return B.i(B.a([B.d(r+q+u.b4(0)+"\u2013"+u.b4(p),w,w,w,w,w,w,w,w,w,t,w,w,w,w,w),o.$2$align(new A.i05(s,t),C.ct),o.$1(new A.i06(v,p)),o.$2$align(new A.i07(v,t),C.v)],y.p),C.k,w,C.b,C.j,6,C.c)},
$S:16}
A.i05.prototype={
$1(d){var x=null
return B.d(this.a.a[d],x,x,1,x,x,x,x,!1,x,this.b,C.a1,x,x,x,x)},
$S:342}
A.i06.prototype={
$1(d){var x=null
return B.R(new B.u(x,102,E.mRo(C.y,1,x,this.a.e[d]/this.b,20,x,20),x),x,x)},
$S:559}
A.i07.prototype={
$1(d){var x=null,w=this.a,v=w.c,u=w.d
w=w.f?C.z.cU(v.Nt(u[d]),0,1):v.Nt(u[d])
return B.d(w,x,x,x,x,x,x,x,x,x,this.b,C.a1,x,x,x,x)},
$S:342}
A.l3q.prototype={
$0(){return new G.a6(new A.l2F(this.a),null)},
$S:z+7}
A.l2F.prototype={
$2(b1,b2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=null,b0=B.U(b1,C.A)
b0=b0==null?a9:b0.gT()
b0=(b0==null?C.w:b0).a7(1)
x=B.U(b1,C.A)
x=x==null?a9:x.gT()
w=32*C.i.H((x==null?C.w:x).a7(1),1,1.25)
x=this.a
v=x.a.c.go1()
u=new D.e(x.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
t=y.p
s=B.a([],t)
if(v.length===0)s.push(E.CB(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=v.length,q=0;p=v.length,q<p;v.length===r||(0,B.H)(v),++q)s.push(A.nIB(x,v[q]))
r=x.a.c.b.b
o=B.d(new D.e(r).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
r=p===0?a9:new D.e(r).oo(new B.aV(v,new A.l14(),B.aO(v).l("aV<1>")).gag(0),v.length)
r=r==null?a9:B.d(r,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
s.push(E.CB(!1,Ay.aes,I.ds_,new A.l15(x),a9,a9,a9,r,o,a9))
n=new A.If(u,s,48,AQ.jD)
m=x.a.c.goq()
s=new D.e(x.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
u=B.a([],t)
if(m.length===0)u.push(E.CB(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=G.a0(m,0,y.a5),p=J.P(r.a),r=r.b,o=new G.a1(p,r);o.B();){l=o.c
l=l>=0?new B.w(r+l,p.gF()):B.M(B.X())
k=l.a
j=l.b
l=m.length
i=new D.e(x.a.c.b.b).o0(j)
h=x.a.c
g=h.b.b
f=j.a
g=D.b_(f[3],g)
u.push(A.mYM(x,k===0,k===l-1,"today-blocks-lead-"+k,h.ci(f[4]),i,g))}u.push(E.CB(!1,a9,I.dtf,new A.l16(x),a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
e=new A.If(s,u,48,A1.oy)
d=x.a.c.gn6()
u=new D.e(x.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
s=B.a([],t)
if(d.length===0)s.push(E.CB(!1,a9,a9,a9,a9,a9,a9,a9,B.d(new D.e(x.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),a9))
for(r=d.length,p=y.w,o=y.O,q=0;q<d.length;d.length===r||(0,B.H)(d),++q){a0=d[q]
l=x.a.c.b.b
i=D.b_(a0.b,l)
l=new D.e(l).gcw()[B.b8(a0.f)-1]
h=x.c
h.toString
h=B.a4(h,C.A,p)
h=h==null?a9:h.w
h=h==null?a9:h.gT()
if((h==null?C.w:h).a7(1)>=1.5)h="\n"
else h=x.a.c.b.b===H.ao?"\u060c ":" \xb7 "
s.push(new E.Kp(new B.O(i,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.O(l+h+x.a.c.ci(a0.d),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.bZ(I.d9k,24,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,new G.ax("today-later-lead-"+a0.a,o)),a9,new A.l1h(x,a0),a9,!1,a9,a9,!1,a9,K.a_y,a9))}a1=new A.If(u,s,48,A1.oz)
u=new D.e(x.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
s=B.a([],t)
for(q=0;q<5;++q){a2=H.bX[q]
r=a2.a
p=x.a.c
l=p.b.b
i=a2.b
h=D.b_(i,l)
l=D.b_(i,l)
a3=p.jA(r)
A:{if(a3!=null){p=x.a.c.b.b
p=D.b_(a3.b,p)
break A}p=new D.e(x.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}s.push(new E.Kp(new B.O(l,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.O(p,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9),new B.a2(!0,new B.u(24,24,new B2.Fu(C.J,w,w,w,w,B3.f0,new E.b7B(h,w,new G.ax("today-team-lead-"+r,o)),a9),a9),a9),a9,a9,a9,!1,a9,a9,!1,a9,K.a_y,a9))}a4=new A.If(u,s,48,A1.nY)
u=x.a.c
a5=u.z.a[0]
u=u.jG(H.ja)
a6=O.lz(new A.l1s(x,a5),x.a.c.a.e.$0(),u,y.k)
u=new A.l33()
a7=new G.cp(A.nJi(x),x.w)
a8=new G.cp(A.nIo(x),x.y)
s=x.a.c.b.b
r=$.dz()
p=new D.e(s).gcw()[B.b8(r)-1]
o=s===H.ao?"\u060c ":" \xb7 "
r=B.d(p+o+new D.e(s).hP(r),a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9)
s=x.c
s.toString
s=E.bo(s)
if(s==null)s=$.bn()
p=new D.e(x.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
o=x.c
o.toString
o=E.bo(o)
if(o==null)o=$.bn()
l=x.c
l.toString
l=E.bo(l)
if(l==null)l=$.bn()
l=B.a([B.i(B.a([new E.I1(r,s.a.x,1,a9),B.J(a9,a9,a9,B.d(p,a9,a9,a9,a9,a9,a9,a9,a9,a9,o.c.b.u(l.a.w),a9,a9,a9,a9,a9),!1,a9,a9,a9,a9,a9,!1,a9,!1,a9,a9,!0,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,a9,C.o,a9)],t),C.v,a9,C.b,C.j,4,C.c)],t)
if(b2.b>=580*b0)C.d.D(l,B.a([R.lA(a9,B.a([new R.fo(a9,a9,B.a([a7,C.an,a8],t))],y.S),A8.WV,P.dz,P.fC),A.nIw(x,n,a4,v.length!==0),F.C(B.a([F.Q(u.$1(B.a([e,a1],t)),1),F.Q(a6,1)],t),C.v,a9,C.b,C.j,20,a9,a9)],t))
else C.d.D(l,B.a([a7,a8,B.jO(new G.cp(n,x.x),a9,a9,a9),e,a4,a6,a1],t))
return u.$1(l)},
$S:10}
A.l14.prototype={
$1(d){return d.y},
$S:z+0}
A.l15.prototype={
$0(){return this.a.bJ(H.dg)},
$S:0}
A.l16.prototype={
$0(){return this.a.bJ(H.fz)},
$S:0}
A.l1h.prototype={
$0(){return this.a.dE(this.b)},
$S:0}
A.l1s.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=this.a,k=new D.e(l.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),j=B.a([],y.p),i=this.b,h=J.cM(i)
if(h.gaO(i))j.push(E.CB(!1,m,m,m,m,m,m,m,B.d(new D.e(l.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),m))
for(x=G.a0(i,0,y.n),w=J.P(x.a),x=x.b,v=new G.a1(w,x),u=e.b;v.B();){t=v.c
t=t>=0?new B.w(x+t,w.gF()):B.M(B.X())
s=t.a
r=t.b
t=h.gag(i)
q=l.a.c.b.b
p=r.a
o=p[0]
u.toString
o=new D.e(q).pp(o,u)
q=l.a.c
q=new D.e(q.b.b).lv(r,q.d6(p[3]))
n=l.a.c.b.b
j.push(A.mYM(l,s===0,s===t-1,"today-feed-lead-"+s,D.b_(p[4],n),o,q))}return new A.If(k,j,48,B7.rf)},
$S:z+24}
A.l33.prototype={
$1(d){return B.i(d,C.k,null,C.b,C.j,16,C.c)},
$S:71}
A.kWl.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=null,n=y.p,m=B.a([],n)
for(x=G.a0(d.d,0,y.l),w=J.P(x.a),x=x.b,v=new G.a1(w,x),u=d.e,t=this.a,s=y.v;v.B();){r=v.c
r=r>=0?new B.w(x+r,w.gF()):B.M(B.X())
q=B.a([],n)
if(r.a>0){p=t.c.q(s)
p=p==null?o:p.w.c
if(p==null)p=$.bn()
q.push(new B.n(new B.ai(u,0,8,0),new B.az(p.a.ay,!0,Ai.mQ,o),o))}q.push(r.b)
C.d.D(m,q)}return E.I0(B.i(m,C.k,o,C.cO,C.f,0,C.c),d.a,A_.b4,!1)},
$S:z+25}
A.kWm.prototype={
$3$level(d,e,f){var x=f?P.fC:P.mR
return R.lA(null,B.a([new R.fo(null,null,B.a([d,C.an,e],y.p))],y.S),A8.WV,P.dz,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:196}
A.kXc.prototype={
$2(d,e){var x=null,w=y.be
return new E.Bj(this.a,new B.n(new B.K(0,0,0,B.a4(d,C.ha,y.w).w.f.d),AI.Dr(G.eC(!0,B.R(new B.n(Aa.cY,Ax.DN(C.J,new B.aH(this.b,x),x,new B.bl(y.m.a(e.a),new B.bq(0.96,1,w),w.l("bl<bN.T>"))),x),x,x),!0,!1,C.G,!0,!0),d,!0,!1,!1,!1),x),x)},
$S:z+26}
A.l_j.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+0}
A.l_n.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=v.c
x=2
return B.ae(A.nIT(t,new A.l_u(r,t,44*C.i.H(s,1,1.6),s,v.d)),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.or(u)
t.z=s.giV()
t.X()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.l_u.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([E.k6(B.d(new D.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,!1,q,new A.l_o(d))],y.p),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.c)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new Ab.bY(D.b_(t.b,s.b.b),q,q,q,q,B.a([s.ci(t.d)],v),q,!0,t.a))}return E.b7I(m,Ab.r4(!0,j,q,new A.l_p(n),new A.l_q(n),q,q,new A.l_r(l),new A.l_s(),l*k,q,new A.l_t(d),q,p),o)},
$S:z+1}
A.l_o.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.l_t.prototype={
$1(d){var x=B.fC(d.x)
B.aD(this.a,!1).aU(x)
return null},
$S:z+41}
A.l_q.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return E.NI(x,!1,e.a,!0,x,x,e.b,x,x,x,new D.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,1,x,!1,x,e.c,x,Al.jf,new D.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,S.pa,x)},
$S:z+28}
A.l_p.prototype={
$1(d){var x=null
return new B.n(Z.aW,B.d(new D.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:27}
A.l_r.prototype={
$3(d,e,f){var x=null,w=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.YH(f.k(0,C.t),this.a,x,x,!1,w,!0,f,x)},
$S:z+29}
A.l_s.prototype={
$3(d,e,f){return B.i(B.a([e,new F.au(1,C.S,E.I0(f,null,A_.b4,!1),null)],y.p),C.k,null,C.b,C.f,8,C.c)},
$S:122}
A.l_i.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ad:d.e3(s.a)
x=new D.e(t).oH(s)
u=new D.e(u.a.c.b.b).ph(x)
t=w.e
t=w.d?t.gjZ():t.ax
return new B.hV(B.J(v,v,v,Ac.cO(C.F,B.d(x,L.jE,v,v,v,v,v,v,v,v,w.c.w.l4(t,46,1.1),v,C.T,v,v,v),A6.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.l_k.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.l_l.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=D.b_(x.c.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,L.jC,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:316}
A.l_m.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=r.b,n=o.a
n=B.d(p?new D.e(n.c.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"):new D.e(n.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=p?Af.oR:AP.lc
w=r.c
x=B.b2(x,q,q,q,q,q,q,q,q,q,q,14*C.i.H(w,1,1.4),q,q)
if(p)v=o.a.c.goV()
else v=r.d.length===0?q:r.e
u=E.k6(n,x,!1,Ae.hQ,v)
o=B.d(new D.e(o.a.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
t=E.k6(o,q,!1,Ae.i8,p&&r.d.length!==0?r.e:q)
p=y.p
s=e.b<242*w?B.i(B.a([u,t],p),C.k,q,C.b,C.j,6,C.c):F.C(B.a([F.Q(u,1),F.Q(t,1)],p),C.h,q,C.b,C.j,8,q,q)
o=e.d<1/0?C.a9:C.S
return B.i(B.a([new F.au(1,o,r.f,q),s],p),C.k,q,C.b,C.f,10,C.c)},
$S:16}
A.kWk.prototype={
$4(d,e,f,g){var x=null,w=e.toUpperCase()!==e.toLowerCase()?e.toUpperCase():e,v=this.a,u=this.b,t=this.c.a.c.b.b===H.ao?0:0.9
return E.I0(B.J(x,x,x,B.i(B.a([B.d(w,x,x,x,x,x,x,x,x,x,v.r.ER(u.ax,t),x,x,x,x,x),Ac.cO(C.F,B.d(f,x,x,x,x,x,x,x,x,x,v.w.u(u.at),x,x,x,x,x),A6.aB)],y.p),C.k,x,C.cO,C.j,3,C.c),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e+", "+g,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new G.ax("today-stat-"+d,y.O),B9.pC,!1)},
$S:362}
A.kWj.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this,p=null,o=B.U(d,C.A)
o=o==null?p:o.gT()
x=(o==null?C.w:o).a7(1)
o=q.a
w=o.a.c
v=new D.e(w.b.b).dI(w.gj9().length)
u=new D.e(o.a.c.b.b).b4(q.b)
w=o.a.c.b.b
t=new A.e50(new D.e(w),q.c,e.b/x<230,p)
s=q.d
r=y.p
r=B.a([R.lA(p,B.a([new R.fo(p,p,B.a([s.$4("tasks",new D.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,v),C.an,s.$4("hours",new D.e(o.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,u)],r))],y.S),AC.WW,P.dz,P.fC)],r)
if(e.d<1/0)r.push(F.Q(t,1))
else r.push(new B.u(p,106*C.i.H(x,1,1.5),t,p))
return B.i(r,C.k,p,C.b,C.j,10,C.c)},
$S:16}
A.kWD.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.kWC.prototype={
$3(d,e,f){var x,w,v,u,t=this,s=null,r=t.a,q=r.y,p=q||e.k(0,C.C),o=t.b,n=E.Bi(o),m=t.c,l=m.c
l.toString
l=E.bo(l)
if(l==null)l=$.bn()
x=p?1:0
w=E.a4R(n.cnZ(l.as.a.c,x),o,q,!1)
v=e.k(0,C.t)
x=m.a.c
l=B.d(D.b_(r.b,x.b.b),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
n=t.d
u=r.d
m=B.d(n?x.ci(u)+A.mYY(m)+new D.e(m.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):x.ci(u),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
if(q)n=An.ed(s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,Ao.aP,s,new B.aK(B.dp(s,s,o.ax,s,C.kB,s,s,s,s,s,s,s,s,s,s,s,s,!0,s,s,s,s,s,s,s,s),y.e))
else n=n?An.ed(s,s,s,s,s,s,s,s,new B.aK(o.id,y.x),s,s,s,s,s,s,s,s,s,s,s,s,Ao.aP,s,A9.b_J):s
if(v){x=o.ok
x=w.cnw(x.C(0),x)}else x=w
return E.CB(!1,s,B.bi(E.nl(q?B.b2(B8.cM,s,s,o.id,s,s,s,s,s,s,s,17,s,s):s,x,s,s,!1,C.l,s),24,new G.ax("today-plan-lead-"+r.a,y.O)),s,s,s,n,m,l,s)},
$S:z+30}
A.la2.prototype={
$2(d,e){return d>e?d:e},
$S:37}
A.lfk.prototype={
$1(d){return new E.a51(d,null)},
$S:z+32}
A.led.prototype={
$1(d){var x=null,w=B.a([this.a.$1(d)],y.p),v=this.b.$1(new A.lec(d,this.c))
w.push(new A.bUN(v,!0,x))
return F.a5(B.i(w,C.k,x,C.b,C.f,12,C.c),C.n,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+4}
A.lec.prototype={
$1(d){B.aD(this.a,!1).aU(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lee.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.b.$1(new A.lea(d,q.e))
if(o==null)o=I.dKM
x=B.d(q.c,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w=q.d.$1(d)
v=B.a([],y.p)
for(u=J.j4(o),t=u.gBr(o),t=B.ft(t,1,p,t.$ti.l("cE.E")),s=t.$ti,t=new B.dm(t,t.gag(0),s.l("dm<cE.E>")),s=s.l("cE.E");t.B();){r=t.d
if(r==null)r=s.a(r)
v.push(new E.A7(new B.O(r.b,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),r.a,p,!1,!1,K.MA,p))}v.push(E.k6(B.d(new D.e(q.a.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,new A.leb(d)))
if(u.gfa(o))v.push(E.Sc(B.d(u.gb8(o).b,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!1,p,p,u.gb8(o).a))
return F.a5(E.b7I(v,w,x),C.n,p,C.u,p,p,p,p,p,p,!1,C.y)},
$S:z+4}
A.lea.prototype={
$1(d){B.aD(this.a,!1).aU(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.leb.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.lf1.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.b7I(B.a([E.b7C(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lef(d)),E.k6(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.leg(d)),E.Sc(B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,x,new A.leh(d))],y.p),u,v)},
$S:z+1}
A.lef.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.leg.prototype={
$0(){B.aD(this.a,!1).aU(!1)
return null},
$S:0}
A.leh.prototype={
$0(){B.aD(this.a,!1).aU(!0)
return null},
$S:0}
A.lfV.prototype={
$1(d){var x,w,v,u,t,s=null,r=this.a,q=r.a.c.b.b,p=B.d(new D.e(q).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),o=new D.e(q).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
q=new D.e(q).j("No matching commands","\u0644\u0627 \u062a\u0648\u062c\u062f \u0623\u0648\u0627\u0645\u0631 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30b3\u30de\u30f3\u30c9\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Befehle")
x=B.a([],y.u)
for(w=0;w<4;++w){v=H.bN[w]
u=new D.e(r.a.c.b.b)
t=v.a
x.push(new E.FV([u.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),u.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),u.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),u.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],new A.lfA(r,v),new B.bZ(I.a8t[t],s,s,s,s,s,s,s,s,s,s,s,s,s),s))}x.push(new E.FV(new D.e(r.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.mYs(r),A7.e3,s))
x.push(new E.FV(new D.e(r.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),r.giz(),Ak.Bo,s))
u=r.a.c
if(u.as!=null)x.push(new E.FV(new D.e(u.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),r.giq(),Y.oS,r.NM(C.cZ)))
return E.b7I(C.aE,E.mRc(!0,x,q,o,new A.lfB(d),s),p)},
$S:z+1}
A.lfA.prototype={
$0(){return this.a.bJ(this.b)},
$S:0}
A.lfB.prototype={
$1(d){B.aD(this.a,!1).aU(d)
return null},
$S:z+34}
A.ldK.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k="Aufgaben",j="Zeiterfassung",i="Settings",h="\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a",g="Einstellungen",f=this.a,e=f.a.c
if(!e.f){e=e.b.b
x=B.d(new D.e(e).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
return A.cPB(E.bIy(B.d(new D.e(e).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,l,new A.lcG(f),x),l,!1,!0,l)}switch(e.r.a){case 0:e=A.nJD(f)
break
case 1:e=A.nEo(f)
break
case 2:e=A.nHu(f)
break
case 3:e=A.nHt(f)
break
default:e=l}if(B.a4(d,C.af,y.w).w.a.a<600){x=B.U(d,C.A)
x=x==null?l:x.gT()
w=(x==null?C.w:x).a7(1)>1.5}else w=!1
if(w){x=f.a.c
v=x.r
x=x.as
u=B.a([],y.T)
for(t=0;t<4;++t){s=H.bN[t]
r=new D.e(f.a.c.b.b)
q=s.a
u.push(new M.dW([r.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),r.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",k),r.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",j),r.j(i,h,"\u8a2d\u5b9a",g)][q],new B.bZ(I.a8t[q],l,l,l,l,l,l,l,l,l,l,l,l,l),l,!0,l))}p=B_.uU(e,new A.lcH(f),u,N.br,l,l,new A.lcI(f),l,new A.lcT(f),v.a,x==null)}else{x=B.d("Stint",l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
v=B.a([],y.f)
for(u=y.E,t=0;t<4;++t){s=H.bN[t]
r=s.a
q=I.a8t[r]
o=new D.e(f.a.c.b.b)
v.push(new E.YF(new G.ax(s,u),new B.bZ(q,l,l,l,l,l,l,l,l,l,l,l,l,l),new B.O([o.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),o.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af",k),o.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",j),o.j(i,h,"\u8a2d\u5b9a",g)][r],l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)))}u=f.a.c
p=new E.bHZ(v,u.r.a,new A.ld3(f),e,l,x,u.as==null,l)}e=B.a([],y.cD)
for(x=G.a0(B.a([new B.w(f.w,N.aH),new B.w(f.x,N.bs),new B.w(f.y,N.bs),new B.w(f.z,N.aH)],y.U),0,y.b),v=J.P(x.a),x=x.b,u=new G.a1(v,x);u.B();){r=u.c
r=r>=0?new B.w(x+r,v.gF()):B.M(B.X())
n=r.a
m=r.b
r=f.a.c.b.b
e.push(new E.a52(m.a,new D.e(r).gku()[n].a,new B.O(new D.e(r).gku()[n].b,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),m.b))}f=f.a.c
return E.mRG(p,f.gq3(),f.CW,e)},
$S:144}
A.lcG.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fm(H.bm)
return null},
$S:0}
A.lcT.prototype={
$1(d){return this.a.bJ(H.bN[d])},
$S:2}
A.lcH.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.c
o.toString
o=E.bo(o)
x=(o==null?$.bn():o).a
o=f.a
w=o.k(0,C.X)
v=w?x.id:x.db
u=E.Bi(x)
t=w||o.k(0,C.C)?1:0
s=E.a4R(u.HP(o.k(0,C.t)?x.ok:q,t),x,w,!1)
u=H.bN[f.c]
t=y.p
r=F.C(B.a([B.n1(e.b,new B.bf(17,q,q,q,q,v,q,q,q),q),new E.tn(w,q,5,q)],t),C.h,q,C.b,C.f,3,q,q)
p=p.c
p.toString
p=E.bo(p)
return E.nl(new B.n(I.ceP,B.i(B.a([r,B.d(e.a,q,q,q,q,q,q,q,q,q,(p==null?$.bn():p).c.x.u(v),C.a1,q,q,q,q)],t),C.h,q,C.b,C.f,0,C.c),q),s,new G.ax(u,y.E),q,!1,C.l,q)},
$S:z+35}
A.lcI.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=B.a([],y.p)
for(x=e.b,w=y.I,v=y.w,u=this.a,t=y.v,s=0;s<4;++s){r=H.bN[s]
q=new D.e(u.a.c.b.b)
p=r.a
q=[q.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),q.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),q.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),q.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][p]
o=u.c.q(t)
o=o==null?l:o.w.c
if(o==null)o=$.bn()
n=d.q(w).w
m=B.a4(d,C.A,v)
m=m==null?l:m.w
m=m==null?l:m.gT()
if(m==null)m=C.w
k.push(new F.bv(C.i.c9(W.jU(l,new B.bQ(q,l,l,C.a2,l,l,l,l,l,l,o.c.x),n,m)+12),C.a9,x[p],l))}return E.b7P(G.eC(!0,F.C(k,C.h,l,C.b,C.j,2,l,l),!0,!1,C.G,!0,!1),A_.b4)},
$S:z+36}
A.ld3.prototype={
$1(d){return this.a.bJ(H.bN[d])},
$S:2}
A.hVp.prototype={
$2(d,e){var x,w,v,u,t=null,s=E.bo(d),r=(s==null?$.bn():s).c.r,q=this.a.c,p=q.toUpperCase()!==q.toLowerCase()
if(p)x=r
else{s=r.r
x=r.Cx((s==null?12:s)+1,0)}w=p?q.toUpperCase():q
s=B.b9(t,t,t,t,t,t,t,t,t,x,w)
v=d.q(y.I).w
u=B.U(d,C.A)
u=u==null?t:u.gT()
if(W.jU(t,s,v,u==null?C.w:u)+12<=e.b)return E.mpv(B.d(q,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))
return B.J(t,t,t,new B.n(AS.cj,B.i(B.a([B.d(w,t,t,t,t,t,t,q,t,t,x,t,t,t,t,t),K.zC],y.p),C.k,t,C.b,C.j,4,C.c),t),!1,t,t,t,t,t,!1,t,!1,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)},
$S:10}
A.ka5.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfZ().b,u=new A.ka6(w,v),t=new A.ka7(w,v),s=t.$1(C.ae),r=t.$1(C.H),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.H
break}return E.mR8(q,new A.ka0(w,v),r,!1,x,new B.lu(v.b.b,x,x),I.dJ9,x,new A.ka1(u),new A.ka2(u),L.io,s,"Stint")},
$S:z+37}
A.ka6.prototype={
$1(d){var x=this.a
return new A.ca3(x.gfZ(),new A.ka4(x,this.b),x.f)},
$S:7}
A.ka4.prototype={
$1(d){var x=this.b
new A.ka3(this.a,d,x).$0()
x.X()},
$S:z+38}
A.ka3.prototype={
$0(){var x=this.b
this.a.e=x.i(0,A0.nO)
this.c.c=x.i(0,X.hA)},
$S:0}
A.ka7.prototype={
$1(d){var x=this.b,w=E.nbT(x.r,x.f,d)
if(x.c)return w.lu(X.hA)
if(this.a.e)return w.lu(A0.nO)
return w},
$S:z+39}
A.ka1.prototype={
$1(d){return B.a([A.mtM(this.a)],y.R)},
$S:145}
A.ka2.prototype={
$1(d){return A.mtM(this.a)},
$S:93}
A.ka0.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a4(d,t,y.w).w,q=s.d
if(q==null){q=B.U(d,C.A)
q=q==null?t:q.gT()
if(q==null)q=C.w}else q=new B.c9(q)
q=r.pa(!0,q)
r=this.a
x=B.ay(y.C,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a1(0,new B.cI(C.cZ,!u,!1,!1,u,C.aO),new A.k9Z(r))}e.toString
return new O.hr(s,B.hq(Ba.FA(new AO.hu(x,e,t),new A.ka_(r)),q),t)},
$S:z+40}
A.ka_.prototype={
$0(){var x=this.a.f.gbc()
return x==null?null:x.ig()},
$S:0}
A.k9Z.prototype={
$0(){var x=this.a.f.gbc()
return x==null?null:x.hC()},
$S:0}
A.lrl.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127}
A.kcM.prototype={
$1(d){return d.ghL()===this.a.ghL()},
$S:418}
A.h4d.prototype={
$3(d,e,f){var x,w,v,u,t=null,s=e.k(0,C.I),r=e.k(0,C.C),q=this.b,p=E.Bi(q),o=this.a,n=o.x,m=r?1:0,l=s?B.y(q.cx,q.e,0.5):t,k=s?0.4:1
if(s)x=q.dx
else x=q.db
w=p.QX(l,E.pw(q,e),x,k,n/2,m)
m=this.c
v=new AG.v(B.a([null,m.at.U],y.L),e)
k=E.IC(d,v.gdd())
x=E.vV(v,w)
q=w.d
l=m.a
u=q==null?l.db:q
u=m.z.NL(l,u)
m=u
m=B.a([B.bB(o.d,new B.bf(n*0.38,t,t,t,t,q,t,m,t))],y.p)
return new M.bt(k,N.a4,B.bi(E.nl(new B.ad(C.J,t,C.a0,C.n,m,t),x,t,t,!0,C.l,t),n,t),t)},
$S:z+27};(function installTearOffs(){var x=a._instance_0u
x(A.c7c.prototype,"gik","cj",3)
var w
x(w=A.biU.prototype,"giq","hC",31)
x(w,"giz","eK",3)
x(w,"glm","ig",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.k,[A.c77,A.aQ4,A.bHT,A.ca3])
x(B.m,[A.c7c,A.c7W,A.biU,A.dVS])
x(B.dX,[A.koB,A.koC,A.kpr,A.kpo,A.koQ,A.hOV,A.kop,A.kom,A.ko7,A.ko4,A.kmF,A.knm,A.iJI,A.ljb,A.kQh,A.kQe,A.kPT,A.kQ8,A.kQK,A.i09,A.i08,A.l2F,A.l1s,A.kXc,A.l_q,A.l_k,A.l_m,A.kWj,A.la2,A.ldK,A.lcI,A.hVp,A.ka5,A.ka0])
x(B.db,[A.koH,A.koI,A.koN,A.koO,A.koP,A.kp_,A.kpa,A.kpi,A.kpj,A.kpk,A.kpl,A.kpm,A.kpn,A.hOW,A.hOS,A.jEX,A.kow,A.kov,A.kos,A.kof,A.koe,A.ko8,A.ko9,A.knB,A.knP,A.knL,A.knR,A.kmE,A.kmH,A.kmI,A.knG,A.kns,A.knb,A.knc,A.knd,A.kne,A.knr,A.knf,A.iJH,A.kQd,A.kPS,A.kPR,A.kPX,A.kPW,A.kQc,A.kQ3,A.kQ4,A.kQ5,A.kQ7,A.kQ6,A.kQz,A.kQA,A.kQB,A.i0a,A.i05,A.i06,A.i07,A.l14,A.l33,A.kWl,A.kWm,A.l_j,A.l_u,A.l_t,A.l_p,A.l_r,A.l_s,A.l_i,A.l_l,A.kWk,A.kWC,A.lfk,A.led,A.lec,A.lee,A.lea,A.lf1,A.lfV,A.lfB,A.lcT,A.lcH,A.ld3,A.ka6,A.ka4,A.ka7,A.ka1,A.ka2,A.lrl,A.kcM,A.h4d])
x(B.j,[A.bNC,A.dAN,A.bUN,A.dbx,A.e50,A.Ze,A.If,A.cP2,A.cPT])
x(B.dR,[A.hOX,A.hOR,A.hOT,A.hOU,A.kny,A.knY,A.knQ,A.knK,A.kmJ,A.kmK,A.kmL,A.knJ,A.knv,A.kn3,A.kn_,A.kmZ,A.kmY,A.knn,A.kno,A.kQg,A.kQi,A.kQf,A.kPY,A.kPV,A.kPZ,A.kQa,A.kQb,A.kQ2,A.kQ1,A.kQ0,A.kQ_,A.kQs,A.kQr,A.kQq,A.l3q,A.l15,A.l16,A.l1h,A.l_n,A.l_o,A.kWD,A.leb,A.lef,A.leg,A.leh,A.lfA,A.lcG,A.ka3,A.ka_,A.k9Z])
w(A.c73,B.fu)
w(A.dWB,B.ea)
w(A.dVT,E.brz)})()
B.cy(b.typeUniverse,JSON.parse('{"c77":{"k":[],"b":[]},"aQ4":{"k":[],"b":[]},"c7W":{"m":["aQ4"]},"biU":{"m":["ca3"]},"If":{"j":[],"b":[]},"bHT":{"k":[],"b":[]},"ca3":{"k":[],"b":[]},"c7c":{"m":["c77"]},"bNC":{"j":[],"b":[]},"dAN":{"j":[],"b":[]},"bUN":{"j":[],"b":[]},"dbx":{"j":[],"b":[]},"e50":{"j":[],"b":[]},"Ze":{"j":[],"b":[]},"dVS":{"m":["bHT"]},"dWB":{"ea":["FW"],"ea.T":"FW"},"dVT":{"FW":[]},"cP2":{"j":[],"b":[]},"cPT":{"j":[],"b":[]}}'))
var y=(function rtii(){var x=B.L
return{m:x("cw<r>"),h:x("eR"),k:x("aX"),I:x("e3"),c:x("o<bY>"),T:x("o<dW>"),U:x("o<+(dP<m<k>>,jw)>"),r:x("o<+act,label(~(),l)>"),R:x("o<d5<@>>"),s:x("o<l>"),j:x("o<A7>"),u:x("o<FV>"),f:x("o<YF>"),A:x("o<I2>"),_:x("o<Sj<ep>>"),J:x("o<pl<eR>>"),Q:x("o<pl<qx>>"),V:x("o<pl<ek>>"),G:x("o<pl<l>>"),o:x("o<pl<en>>"),P:x("o<pl<eo>>"),Y:x("o<pl<r>>"),a:x("o<Sk<l>>"),d:x("o<YK>"),cD:x("o<a52>"),S:x("o<fo>"),p:x("o<b>"),L:x("o<b7?>"),bs:x("ak<fh>"),z:x("ak<m<k>>"),cd:x("ak<c7W>"),t:x("ak<biU>"),w:x("eU"),W:x("ep"),by:x("qx"),b:x("+(dP<m<k>>,jw)"),F:x("+act,label(~(),l)"),n:x("+at,kind,minutes,person,subject(aX,p8,x,l,+(l,l,l,l))"),a5:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),C:x("fZ"),X:x("ek"),N:x("l"),ch:x("FV"),cr:x("FW"),cy:x("Sj<ep>"),D:x("pl<eR>"),Z:x("pl<qx>"),K:x("pl<ek>"),c9:x("pl<l>"),g:x("pl<en>"),aj:x("pl<eo>"),db:x("pl<r>"),a2:x("Sk<l>"),B:x("en"),b3:x("eo"),be:x("bq<r>"),E:x("ax<uS>"),O:x("ax<l>"),cb:x("ax<l?>"),l:x("b"),x:x("aK<f?>"),e:x("aK<aC?>"),v:x("bbY"),y:x("z"),i:x("r"),q:x("x"),d1:x("f?"),cM:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
I.cd_=new B.ai(3,0,15,0)
I.ce4=new B.K(10,7,10,7)
I.ceP=new B.K(1,7,1,7)
I.d9k=new B.h(58116,"Lucide","lucide_icons_flutter",!1)
I.ds_=new B.bZ(Ag.lb,24,null,null,null,null,null,null,null,null,null,null,null,AR.q7)
I.dtf=new B.bZ(Aj.jS,24,null,null,null,null,null,null,null,null,null,null,null,A9.b_r)
I.a8t=x([B0.a7z,Ag.lb,Aj.jS,AU.EU],B.L("o<h>"))
I.bdG=new A.dWB()
I.dJ9=x([I.bdG],B.L("o<ea<@>>"))
I.dKM=x([],y.r)
I.adG=new E.aGS(null,16,null)
I.dOD=x([I.adG,I.adG,I.adG],y.p)
I.c3N=new B.cD(C.y,C.b,C.j,C.k,null,C.c,null,12,I.dOD,null)
I.eKg=new E.bI6(I.c3N,null,!1,null)
I.f95=new A.c73(0,"done")
I.f98=new A.c73(1,"move")
I.f9b=new A.c73(2,"delete")})();(function lazyInitializers(){var x=a.lazyFinal
x($,"okI","nhR",()=>{var w=E.edk(),v=M.ml4("packages/lucide_icons_flutter/Lucide")
v.ls($.nG().f5("packages/lucide_icons_flutter/assets/lucide.ttf"))
return B.ns(B.a([w,v.jw()],B.L("o<bI<~>>")),y.H)})
x($,"ojT","nh3",()=>{var w,v,u,t,s=B.a([],B.L("o<oF>"))
for(w=$.mzm(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.x0(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["oK1STf+98QErl8ADnYLKnj0IcGQ="]=a.current})($__dart_deferred_initializers__);