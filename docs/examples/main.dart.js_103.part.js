((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,H,F,A={
l_7(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.dD([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
lFc(d,e,f){var x
A:{if(D.bI===d||D.mB===d){x=e-f
break A}if(D.qh===d){x=e-0.5857864376269049*f
break A}if(D.a5R===d||D.a5S===d){x=e
break A}if(D.a5T===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
kxQ(d,e){var x,w=B.m0(d,e,0.3333333333333333)
w.toString
x=B.m0(d,e,0.6666666666666666)
x.toString
return new B.dD([d,w,x,e])},
kXA(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
for(x=0;x<f;){w=x*n
v=d.$1(w)
u=d.$1(w)
w=e.$1(w)
t=w.a
w=w.b
s=u.a
u=u.b;++x
r=x*n
q=d.$1(r)
p=e.$1(r)
o=p.a
p=p.b
l.push(new B.dD([v,new B.r(s+t*m,u+w*m),new B.r(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
kxg(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.kXA(new A.jCf(),new A.jCg(),2)
case 5:return A.kXA(new A.jCh(),new A.jCi(),2)
case 1:return D.dsO
case 2:return B.a([A.kxQ(C.kv,C.dp)],y.e)
case 3:return B.a([A.kxQ(C.kv,G.wz),A.kxQ(G.wz,C.dp)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.d9(x)))
v=new A.jCj()
u=B.a([C.kv],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.r(v.$2(1-(t-1)/x,e),r))
u.push(new B.r(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.m0(s,p,0.3333333333333333)
o.toString
n=B.m0(s,p,0.6666666666666666)
n.toString
x.push(new B.dD([s,o,n,p]))}return x}},
lKQ(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aO(d,y.S)
for(x=y.e;f.length<8;){for(w=0,v=-1,u=0;u<f.length;++u){t=f[u].a
s=t[3]
t=t[0]
r=s.a-t.a
t=s.b-t.b
q=Math.sqrt(r*r+t*t)
if(q>v+1e-9){v=q
w=u}}t=f[w].a
p=t[0]
o=t[1]
n=t[2]
m=t[3]
t=o.a
s=o.b
r=(p.a+t)/2
l=(p.b+s)/2
k=n.a
j=n.b
t=(t+k)/2
s=(s+j)/2
k=(k+m.a)/2
j=(j+m.b)/2
i=(r+t)/2
h=(l+s)/2
t=(t+k)/2
s=(s+j)/2
g=new B.r((i+t)/2,(h+s)/2)
C.e.lp(f,w)
C.e.XC(f,w,B.a([new B.dD([p,new B.r(r,l),new B.r(i,h),g]),new B.dD([g,new B.r(t,s),new B.r(k,j),m])],x))}return f},
l_p(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.ek(8,D.e4U,!1,y.S)
for(x=y.e,w=J.cA(d),v=0;v<6;++v){u=D.P6[v]
t=w.t(d,u.a)
if(t===0)continue
s=A.lKQ(A.kxg(u,e,f))
r=B.a([],x)
for(q=0;q<8;++q){p=h[q].a
o=p[0]
n=s[q].a
m=n[0]
l=p[1]
k=n[1]
j=p[2]
i=n[2]
p=p[3]
n=n[3]
r.push(new B.dD([new B.r(o.a+m.a*t,o.b+m.b*t),new B.r(l.a+k.a*t,l.b+k.b*t),new B.r(j.a+i.a*t,j.b+i.b*t),new B.r(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
jFD(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.P6[x]===d?1:0)
return w},
kxP(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cA(d),w=J.cA(e),v=0;v<x.gah(d);++v)u.push(x.t(d,v)+(w.t(e,v)-x.t(d,v))*f)
return u},
a0K(d){var x,w,v
for(x=J.cA(d),w=0,v=1;v<x.gah(d);++v)if(x.t(d,v)>x.t(d,w))w=v
return D.P6[w]},
dyY(d){var x,w,v,u=A.a0K(d).a
for(x=J.cA(d),w=0;w<x.gah(d);++w){v=x.t(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
pd(d,e,f,g,h){var x=null
return new A.kb(h,x,d,f,e?D.aOG:D.zr,x,x,x,0,g)},
Jb(d){var x,w,v,u=null
A:{if(d instanceof A.kb){x=d
break A}if(d instanceof B.c_){w=d.a
v=d.b
x=A.pd(v,!1,u,w,D.bI)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.pd(v,!1,u,w,D.mB)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.pd(v,!1,u,w,D.qh)
break A}if(d instanceof B.jm){w=d.a
x=A.pd(C.bm,!0,u,w,D.bI)
break A}x=u
break A}return x},
kPc(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.kxP(d.ga5X(),e.ga5X(),f)
if(d.gakd()||e.gakd()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.kxP(d.apw(v),e.apw(v),f))
u=C.e.cO(w,new A.eIH())
t=B.ez(d.a,e.a,f)
s=A.a0K(x)
r=A.a0K(w[0])
q=A.a0K(w[1])
p=A.a0K(w[2])
o=A.a0K(w[3])
n=B.nL(d.d,e.d,f)
n.toString
m=A.l_7(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.b7(l,e.e,f)
else l=f<0.5?l:e.e
k=A.dyY(x)
if(u)w=null
j=B.mK(d.x,e.x,f)
i=B.b7(d.y,e.y,f)
i.toString
return new A.kb(s,new A.ci3(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.ez(d.a,e.a,f)
t=A.a0K(x)
s=B.nL(d.d,e.d,f)
s.toString
r=A.l_7(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.b7(q,e.e,f)
else q=f<0.5?q:e.e
p=A.dyY(x)
o=B.mK(d.x,e.x,f)
n=B.b7(d.y,e.y,f)
n.toString
return new A.kb(t,null,s,q,r,p,null,o,n,w)},
lq4(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bL(d[x],e[x]))return!1
return!0},
Gp:function Gp(d,e){this.a=d
this.b=e},
jCf:function jCf(){},
jCg:function jCg(){},
jCh:function jCh(){},
jCi:function jCi(){},
jCj:function jCj(){},
ci3:function ci3(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eIQ:function eIQ(){},
kb:function kb(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.a=m},
eIM:function eIM(){},
eIH:function eIH(){},
eIL:function eIL(){},
eII:function eII(d,e){this.a=d
this.b=e},
eIK:function eIK(d,e,f){this.a=d
this.b=e
this.c=f},
eIJ:function eIJ(d,e){this.a=d
this.b=e},
eIG:function eIG(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eIN:function eIN(){},
ji:function ji(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
eIO:function eIO(d){this.a=d},
eIP:function eIP(){},
d40:function d40(){},
d41:function d41(){}},D,G,E
J=c[1]
B=c[0]
C=c[2]
H=c[322]
F=c[334]
A=a.updateHolder(c[297],A)
D=c[634]
G=c[808]
E=c[328]
A.Gp.prototype={
a8(){return"RawCornerStyle."+this.b}}
A.ci3.prototype={
gamu(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb2(d){return C.e.cO(this.gamu(),new A.eIQ())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.ci3&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga3(d){var x=this
return B.aF(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
kF(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.B("topStart",t.a),new B.B("topEnd",t.b),new B.B("bottomStart",t.c),new B.B("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.e.aW(s,", ")+")"},
I(d){return this.kF()}}
A.kb.prototype={
gxI(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
ga5X(){var x=this.r
return x==null?A.jFD(this.b):x},
gakd(){if(this.w==null){var x=this.c
x=x==null?null:x.gb2(0)
x=x===!1}else x=!0
return x},
apw(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gamu()[d]
if(w!=null)return A.jFD(w)
return this.ga5X()},
ga3V(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.bI){w=x.c
w=w==null?null:C.e.cO(w.gamu(),new A.eIM())
w=w!==!1}return w},
atT(d,e){var x=this,w=x.x
return new A.kb(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.G:w).D(0,d),Math.max(x.y,e),x.a)},
pf(d){return this.atT(d,0)},
gez(){var x=this.a.gh6()
return new B.L(x,x,x,x)},
ac(d){var x,w=this,v=w.a.ac(d),u=w.d.bj(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bj(0,d)
return new A.kb(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
a7l(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.zr
return new A.kb(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
aT(d){var x=null
return this.a7l(x,x,x,d,x)},
ii(d){var x=null
return this.a7l(d,x,x,x,x)},
arr(d,e){return this.a7l(d,e,null,null,null)},
iP(d,e){var x=A.Jb(d)
if(x!=null)return A.kPc(x,this,e)
return this.pU(d,e)},
iU(d,e){var x=A.Jb(d)
if(x!=null)return A.kPc(this,x,e)
return this.pV(d,e)},
aSJ(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.Y(a4),a1=d.x,a2=a1==null?null:a1.Y(a4)
if(a2==null)a2=C.G
x=a3.aV(-a5)
w=new A.eIL()
v=new A.eIJ(new A.eII(d,w),new A.eIK(d,Math.max(x.gbv()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.I
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gakd()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.apw(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.ek(4,d.ga5X(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].pv(0,C.al)
o=g[1].pv(0,C.al)
f=g[2].pv(0,C.al)
e=B.qf(x,g[3].pv(0,C.al),f,a1,o).DS()
return new B.bz(x,B.a([new B.aA(e.e,e.f),new B.aA(e.r,e.w),new B.aA(e.x,e.y),new B.aA(e.z,e.Q)],y.K),m)},
U5(d,e,f){var x=this.aSJ(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.qf(x.a,w[3],t,v,u)},
bX3(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.r(e,d),new B.r(a0,d),new B.r(a0,a1),new B.r(e,a1)],y.g)
a1=$.H()
e=B.a([],y.v)
x=new B.al(a1.r,C.T,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.eIG(a2,v,s,r)
p=q.$1(C.kv)
u=p.a
t=p.b
if(v===0){u=new B.bJ(u,t)
e.push(u)
t=x.f
if(t!=null)u.bH(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.av(u,t)
e.push(u)
t=x.f
if(t!=null)u.bH(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.kxg(a1,s,r):A.l_p(w,s,r)
else{n=a5[v]
o=A.dyY(n)==null?A.kxg(A.a0K(n),s,r):A.l_p(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.J)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.qD(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bH(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.P(new B.dK())
return x},
xd(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.ga3V()){x=new B.al($.H().r,C.T,null,null,B.a([],y.v))
x.P(new B.fg(p.U5(d,e,f)))
return x}x=$.l9B()
B.mL(p)
w=x.a.get(p)
if(w==null){w=B.ar(y.z,y.i)
x.a_(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bz(new B.y(v,t),e,f)
r=w.t(0,s)
if(r==null){if(w.gah(w)>=8)w.bV(0)
q=p.aSJ(new B.F(0,0,0+v,0+t),e,f)
r=p.bX3(q.a,q.b,q.c)
w.a_(0,s,r)}return r.cn(new B.r(x,u))},
cb(d,e){return this.xd(d,e,0)},
hm(d){return this.cb(d,null)},
ff(d,e){return this.xd(d,e,this.a.gh6())},
l2(d){return this.ff(d,null)},
gnc(){return!0},
l_(d,e,f,g){if(this.ga3V())d.cI(this.U5(e,g,0),f)
else d.ai(this.xd(e,g,0),f)},
rI(d,e,f){return this.l_(d,e,f,null)},
f_(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.aP)return
x=t.b
if(x===0){if(u.ga3V())d.cI(u.U5(e,f,0),t.jO())
else d.ai(u.xd(e,f,0),t.jO())
return}if(u.ga3V()){x=u.U5(e,f,-t.grZ())
w=u.U5(e,f,t.gh6())
$.H()
v=B.I()
v.r=t.a.gu()
d.vh(x,w,v)
return}d.ai(u.xd(e,f,-(x*t.d)/2),t.jO())},
T(d,e){return this.f_(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.kb&&e.a.i(0,x.a)&&e.b===x.b&&J.z(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.bL(e.r,x.r)&&A.lq4(e.w,x.w)&&J.z(e.x,x.x)&&e.y===x.y},
ga3(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.cG(v)
x=w.w
if(x==null)x=null
else x=B.cG(new B.nQ(x,new A.eIN(),B.aH(x).k("nQ<1,a_?>")))
return B.aF(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gxI())x="full"
else{w=u.d
x=t.length===0?w.I(0):w.I(0)+", full at "+C.e.aW(t,", ")}t=u.c
v=t==null||t.gb2(0)?"":" "+t.kF()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.I(0)+")"}}
A.ji.prototype={
hw(d){var x,w=this
switch(d.a){case 0:x=0
break
case 1:x=w.b
break
case 2:x=w.c
break
case 3:x=w.d
break
case 4:x=w.e
break
case 5:x=w.f
break
case 6:x=1/0
break
default:x=null}return x},
aZt(d,e){var x,w,v,u=this,t=null,s=d===E.b4
if(s||d===E.aR)x=C.bm
else{x=u.hw(d)
x=B.eS(new B.aA(x,x))}w=s?D.aOG:D.zr
v=s?u.r:t
return new A.kb(u.a,t,x,v,w,u.w,t,t,0,e)},
Cv(d){return this.aZt(d,C.o)},
aqg(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.aR
x=d.b
if(x==null)x=E.aR
w=d.c
if(w==null)w=E.aR
v=d.d
if(v==null)v=E.aR
if(i===x&&x===w&&w===v)return k.aZt(i,e)
u=new A.eIO(k)
t=new A.eIP()
s=C.e.l(B.a([i,x,w,v],y.U),E.b4)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.kb(k.a,j,new H.hQ(r,q,p,u),l,new B.dD([o,n,m,t]),k.w,j,j,0,e)},
nx(d){return this.aqg(d,C.o)},
pn(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.ji(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
FE(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.ji(v,u,t,s,r,q,x.r,w)},
b_v(d){var x=null
return this.FE(x,d,x,x,x,x)},
b_G(d){var x=null
return this.FE(x,x,x,x,d,x)},
b_C(d){var x=null
return this.FE(x,x,x,d,x,x)},
b_A(d){var x=null
return this.FE(x,x,d,x,x,x)},
b_u(d){var x=null
return this.FE(d,x,x,x,x,x)},
b_I(d){var x=null
return this.FE(x,x,x,x,x,d)},
a7o(d,e,f,g,h){return this.FE(d,e,f,g,h,null)},
Wm(d,e,f,g){return this.FE(null,d,e,f,g,null)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.ji&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bL(e.w,w.w)
else x=!0
return x},
ga3(d){var x=this,w=x.w
if(w==null)w=null
else w=B.cG(w)
return B.aF(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.d40.prototype={}
A.d41.prototype={}
var z=a.updateTypes(["A(Gp?)","aA(jG)","q(jG)"])
A.jCf.prototype={
$1(d){return new B.r(1-Math.sin(d),1-Math.cos(d))},
$S:233}
A.jCg.prototype={
$1(d){return new B.r(-Math.cos(d),Math.sin(d))},
$S:233}
A.jCh.prototype={
$1(d){return new B.r(Math.cos(d),Math.sin(d))},
$S:233}
A.jCi.prototype={
$1(d){return new B.r(-Math.sin(d),Math.cos(d))},
$S:233}
A.jCj.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cB(e*d)/e},
$S:11}
A.eIQ.prototype={
$1(d){return d==null},
$S:z+0}
A.eIM.prototype={
$1(d){return d==null||d===D.bI},
$S:z+0}
A.eIH.prototype={
$1(d){return A.dyY(d)==null},
$S:1443}
A.eIL.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cA(d),w=0,v=0;v<6;++v){u=D.P6[v]
t=x.t(d,u.a)
if(t!==0)w+=t*A.lFc(u,e,f)}return w},
$S:474}
A.eII.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:474}
A.eIK.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eL(this.c.$3(d,x,e)),0))},
$S:1445}
A.eIJ.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.aA(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.K(g,0,1)
if(g===0)return w
x=this.b
x=B.amu(w,new B.aA(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1446}
A.eIG.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aM(0,D.dyq[w].bj(0,d.a*x.c)).aM(0,D.dnU[w].bj(0,d.b*x.d))},
$S:273}
A.eIN.prototype={
$1(d){return d},
$S:525}
A.eIO.prototype={
$1(d){var x
if(d===E.aR||d===E.b4)x=C.al
else{x=this.a.hw(d)
x=new B.aA(x,x)}return x},
$S:z+1}
A.eIP.prototype={
$1(d){return d===E.b4?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Gp,B.f3)
v(B.cW,[A.jCf,A.jCg,A.jCh,A.jCi,A.eIQ,A.eIM,A.eIH,A.eIL,A.eII,A.eIJ,A.eIG,A.eIN,A.eIO,A.eIP])
v(B.dF,[A.jCj,A.eIK])
v(B.a_,[A.d41,A.d40])
w(A.ci3,A.d41)
w(A.kb,B.cv)
w(A.ji,A.d40)
x(A.d40,B.bk)
x(A.d41,B.bk)})()
B.cm(b.typeUniverse,JSON.parse('{"kb":{"cv":[],"e8":[]}}'))
var y=(function rtii(){var x=B.K
return{_:x("nz"),b:x("p<V<q>>"),g:x("p<r>"),v:x("p<e5>"),K:x("p<aA>"),U:x("p<jG>"),e:x("p<+(r,r,r,r)>"),s:x("p<n>"),n:x("p<q>"),m:x("p<Gp?>"),H:x("V<q>"),i:x("j3"),z:x("+(y,l4?,q)"),S:x("+(r,r,r,r)"),Q:x("pg")}})();(function constants(){var x=a.makeConstList
D.qh=new A.Gp(2,"bevel")
D.bI=new A.Gp(0,"round")
D.zr=new B.dD([0,0,0,0])
D.dnU=x([C.kv,C.dp,F.Ht,F.my],y.g)
D.mB=new A.Gp(1,"continuous")
D.a5R=new A.Gp(3,"notch")
D.a5S=new A.Gp(4,"step")
D.a5T=new A.Gp(5,"concave")
D.P6=x([D.bI,D.mB,D.qh,D.a5R,D.a5S,D.a5T],B.K("p<Gp>"))
D.dQ4=new B.r(0.72,0)
D.dQt=new B.r(0.44,0)
D.aIV=new B.r(0.22,0.22)
D.e4O=new B.dD([C.kv,D.dQ4,D.dQt,D.aIV])
D.dPe=new B.r(0,0.44)
D.dPx=new B.r(0,0.72)
D.e4P=new B.dD([D.aIV,D.dPe,D.dPx,C.dp])
D.dsO=x([D.e4O,D.e4P],y.e)
D.dyq=x([C.dp,F.Ht,F.my,C.kv],y.g)
D.qg=new A.ji(D.bI,4,8,12,16,28,null,null)
D.aOG=new B.dD([1,1,1,1])
D.e4U=new B.dD([C.N,C.N,C.N,C.N])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"m5w","l9B",()=>B.q4("RawCornerBorder paths"))})()};
(a=>{a["423uey+mjfwtQiQiGISBeTT/UPE="]=a.current})($__dart_deferred_initializers__);