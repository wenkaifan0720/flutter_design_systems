((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
rvC(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.b8([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
trV(d,e,f){var x
A:{if(D.cK===d||D.pI===d){x=e-f
break A}if(D.uN===d){x=e-0.5857864376269049*f
break A}if(D.a7o===d||D.a7p===d){x=e
break A}if(D.ap1===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
qDT(d,e){var x,w=B.nA(d,e,0.3333333333333333)
w.toString
x=B.nA(d,e,0.6666666666666666)
x.toString
return new B.b8([d,w,x,e])},
rri(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.b8([v,new B.q(s+t*m,u+w*m),new B.q(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
rsT(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.rri(new A.p9C(),new A.p9D(),2)
case 5:return A.rri(new A.p9E(),new A.p9F(),2)
case 1:return D.eyK
case 2:return B.a([A.qDT(C.kr,C.dD)],y.e)
case 3:return B.a([A.qDT(C.kr,G.BU),A.qDT(G.BU,C.dD)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.h.cu(x)))
v=new A.p9G()
u=B.a([C.kr],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.q(v.$2(1-(t-1)/x,e),r))
u.push(new B.q(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.nA(s,p,0.3333333333333333)
o.toString
n=B.nA(s,p,0.6666666666666666)
n.toString
x.push(new B.b8([s,o,n,p]))}return x}},
tz9(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aF(d,y.S)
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
g=new B.q((i+t)/2,(h+s)/2)
C.d.l7(f,w)
C.d.acC(f,w,B.a([new B.b8([p,new B.q(r,l),new B.q(i,h),g]),new B.b8([g,new B.q(t,s),new B.q(k,j),m])],x))}return f},
twA(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.eK(8,D.fyY,!1,y.S)
for(x=y.e,w=J.cF(d),v=0;v<6;++v){u=D.a24[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.tz9(A.rsT(u,e,f))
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
r.push(new B.b8([new B.q(o.a+m.a*t,o.b+m.b*t),new B.q(l.a+k.a*t,l.b+k.b*t),new B.q(j.a+i.a*t,j.b+i.b*t),new B.q(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
peL(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.a24[x]===d?1:0)
return w},
qDS(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cF(d),w=J.cF(e),v=0;v<x.gac(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
aov(d){var x,w,v
for(x=J.cF(d),w=0,v=1;v<x.gac(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.a24[w]},
fyK(d){var x,w,v,u=A.aov(d).a
for(x=J.cF(d),w=0;w<x.gac(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
wd(d,e,f,g,h){var x=null
return new A.nM(h,x,d,f,e?D.bgu:D.J3,x,x,x,0,g)},
a2B(d){var x,w,v,u=null
A:{if(d instanceof A.nM){x=d
break A}if(d instanceof B.cz){w=d.a
v=d.b
x=A.wd(v,!1,u,w,D.cK)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.wd(v,!1,u,w,D.pI)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.wd(v,!1,u,w,D.uN)
break A}if(d instanceof B.n6){w=d.a
x=A.wd(C.bA,!0,u,w,D.cK)
break A}x=u
break A}return x},
r9e(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.qDS(d.gaqh(),e.gaqh(),f)
if(d.gaIB()||e.gaIB()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.qDS(d.aQk(v),e.aQk(v),f))
u=C.d.cD(w,new A.iqP())
t=B.hr(d.a,e.a,f)
s=A.aov(x)
r=A.aov(w[0])
q=A.aov(w[1])
p=A.aov(w[2])
o=A.aov(w[3])
n=B.u5(d.d,e.d,f)
n.toString
m=A.rvC(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bC(l,e.e,f)
else l=f<0.5?l:e.e
k=A.fyK(x)
if(u)w=null
j=B.rl(d.x,e.x,f)
i=B.bC(d.y,e.y,f)
i.toString
return new A.nM(s,new A.dK8(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.hr(d.a,e.a,f)
t=A.aov(x)
s=B.u5(d.d,e.d,f)
s.toString
r=A.rvC(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bC(q,e.e,f)
else q=f<0.5?q:e.e
p=A.fyK(x)
o=B.rl(d.x,e.x,f)
n=B.bC(d.y,e.y,f)
n.toString
return new A.nM(t,null,s,q,r,p,null,o,n,w)},
t3G(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bu(d[x],e[x]))return!1
return!0},
Q0:function Q0(d,e){this.a=d
this.b=e},
p9C:function p9C(){},
p9D:function p9D(){},
p9E:function p9E(){},
p9F:function p9F(){},
p9G:function p9G(){},
dK8:function dK8(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iqY:function iqY(){},
nM:function nM(d,e,f,g,h,i,j,k,l,m){var _=this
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
iqU:function iqU(){},
iqP:function iqP(){},
iqT:function iqT(){},
iqQ:function iqQ(d,e){this.a=d
this.b=e},
iqS:function iqS(d,e,f){this.a=d
this.b=e
this.c=f},
iqR:function iqR(d,e){this.a=d
this.b=e},
iqO:function iqO(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iqV:function iqV(){},
nC:function nC(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
iqW:function iqW(d){this.a=d},
iqX:function iqX(){},
eOD:function eOD(){},
eOE:function eOE(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[331],A)
D=c[948]
E=c[694]
G=c[883]
H=c[365]
F=c[448]
A.Q0.prototype={
aa(){return"RawCornerStyle."+this.b}}
A.dK8.prototype={
gaLA(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb5(d){return C.d.cD(this.gaLA(),new A.iqY())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.dK8&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga8(d){var x=this
return B.aS(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
nr(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.ar(s,", ")+")"},
S(d){return this.nr()}}
A.nM.prototype={
gAD(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gaqh(){var x=this.r
return x==null?A.peL(this.b):x},
gaIB(){if(this.w==null){var x=this.c
x=x==null?null:x.gb5(0)
x=x===!1}else x=!0
return x},
aQk(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaLA()[d]
if(w!=null)return A.peL(w)
return this.gaqh()},
gan9(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.cK){w=x.c
w=w==null?null:C.d.cD(w.gaLA(),new A.iqU())
w=w!==!1}return w},
aVB(d,e){var x=this,w=x.x
return new A.nM(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.C:w).G(0,d),Math.max(x.y,e),x.a)},
u0(d){return this.aVB(d,0)},
gfu(){var x=this.a.giv()
return new B.K(x,x,x,x)},
P(d){var x,w=this,v=w.a.P(d),u=w.d.bi(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bi(0,d)
return new A.nM(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
arR(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.J3
return new A.nM(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bA(d){var x=null
return this.arR(x,x,x,d,x)},
kd(d){var x=null
return this.arR(d,x,x,x,x)},
aSr(d,e){return this.arR(d,e,null,null,null)},
kX(d,e){var x=A.a2B(d)
if(x!=null)return A.r9e(x,this,e)
return this.wr(d,e)},
l5(d,e){var x=A.a2B(d)
if(x!=null)return A.r9e(this,x,e)
return this.ws(d,e)},
bu9(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a5(a4),a1=d.x,a2=a1==null?null:a1.a5(a4)
if(a2==null)a2=C.C
x=a3.ao(-a5)
w=new A.iqT()
v=new A.iqR(new A.iqQ(d,w),new A.iqS(d,Math.max(x.gaC()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.E
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaIB()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aQk(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.eK(4,d.gaqh(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].w_(0,C.aA)
o=g[1].w_(0,C.aA)
f=g[2].w_(0,C.aA)
e=B.rs(x,g[3].w_(0,C.aA),f,a1,o).Jf()
return new B.bl(x,B.a([new B.aq(e.e,e.f),new B.aq(e.r,e.w),new B.aq(e.x,e.y),new B.aq(e.z,e.Q)],y.K),m)},
a7X(d,e,f){var x=this.bu9(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.rs(x.a,w[3],t,v,u)},
cYD(a5,a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a5.a,a1=a5.b,a2=a5.c,a3=a5.d,a4=B.a([new B.q(a0,a1),new B.q(a2,a1),new B.q(a2,a3),new B.q(a0,a3)],y.g)
a3=$.A()
a0=B.a([],y.v)
x=new B.ae(a3.r,C.M,d,d,a0)
for(a1=a7==null,a2=!a1,w=this.r,v=this.b,u=0;u<4;++u){a3=(u&1)===1
if(a3){t=a6[u]
s=t.a}else{t=a6[u]
s=t.b}r=a3?t.b:t.a
q=new A.iqO(a4,u,s,r)
p=q.$1(C.kr)
a3=p.a
t=p.b
if(u===0){a3=new B.bn(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bH(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}else{a3=new B.ao(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bH(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}o=a1?d:a7[u]
if(o==null)o=w
if(o==null)n=v
else n=a2&&A.fyK(o)==null?A.aov(o):d
if(n==null){o.toString
m=A.twA(o,s,r)}else m=A.rsT(n,s,r)
l=n===D.uN||n===D.a7o||n===D.a7p
for(a3=m.length,k=0;k<m.length;m.length===a3||(0,B.z)(m),++k){t=m[k].a
j=t[1]
i=t[2]
h=q.$1(t[3])
if(l){t=new B.ao(h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bH(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null
continue}f=q.$1(j)
e=q.$1(i)
t=new B.op(f.a,f.b,e.a,e.b,h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bH(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.K(new B.dm())
return x},
E2(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gan9()){x=new B.ae($.A().r,C.M,null,null,B.a([],y.v))
x.K(new B.eT(p.a7X(d,e,f)))
return x}x=$.rL8()
B.m3(p)
w=x.a.get(p)
if(w==null){w=B.aw(y.z,y.i)
x.a1(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bl(new B.F(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gac(w)>=8)w.bJ(0)
q=p.bu9(new B.x(0,0,0+v,0+t),e,f)
r=p.cYD(q.a,q.b,q.c)
w.a1(0,s,r)}return r.bN(new B.q(x,u))},
d3(d,e){return this.E2(d,e,0)},
iY(d){return this.d3(d,null)},
i4(d,e){return this.E2(d,e,this.a.giv())},
nv(d){return this.i4(d,null)},
gt5(){return!0},
nJ(d,e,f,g){if(this.gan9())d.bR(this.a7X(e,g,0),f)
else d.a9(this.E2(e,g,0),f)},
yw(d,e,f){return this.nJ(d,e,f,null)},
he(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.bf)return
x=t.b
if(x===0){if(u.gan9())d.bR(u.a7X(e,f,0),t.m4())
else d.a9(u.E2(e,f,0),t.m4())
return}if(u.gan9()){x=u.a7X(e,f,-t.gz_())
w=u.a7X(e,f,t.giv())
$.A()
v=B.E()
v.r=t.a.gt()
d.wI(x,w,v)
return}d.a9(u.E2(e,f,-(x*t.d)/2),t.m4())},
J(d,e){return this.he(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.nM&&e.a.j(0,x.a)&&e.b===x.b&&J.I(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.bu(e.r,x.r)&&A.t3G(e.w,x.w)&&J.I(e.x,x.x)&&e.y===x.y},
ga8(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.di(v)
x=w.w
if(x==null)x=null
else x=B.di(new B.qM(x,new A.iqV(),B.aK(x).m("qM<1,ab?>")))
return B.aS(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
S(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gAD())x="full"
else{w=u.d
x=t.length===0?w.S(0):w.S(0)+", full at "+C.d.ar(t,", ")}t=u.c
v=t==null||t.gb5(0)?"":" "+t.nr()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.S(0)+")"}}
A.nC.prototype={
h1(d){var x,w=this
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
bEr(d,e){var x,w,v,u=this,t=null,s=d===E.bu
if(s||d===E.by)x=C.bA
else{x=u.h1(d)
x=B.fY(new B.aq(x,x))}w=s?D.bgu:D.J3
v=s?u.r:t
return new A.nM(u.a,t,x,v,w,u.w,t,t,0,e)},
Gc(d){return this.bEr(d,C.t)},
aRc(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.by
x=d.b
if(x==null)x=E.by
w=d.c
if(w==null)w=E.by
v=d.d
if(v==null)v=E.by
if(i===x&&x===w&&w===v)return k.bEr(i,e)
u=new A.iqW(k)
t=new A.iqX()
s=C.d.k(B.a([i,x,w,v],y.U),E.bu)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.nM(k.a,j,new H.js(r,q,p,u),l,new B.b8([o,n,m,t]),k.w,j,j,0,e)},
rG(d){return this.aRc(d,C.t)},
vI(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.nC(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
P2(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.nC(v,u,t,s,r,q,x.r,w)},
bFE(d){var x=null
return this.P2(x,d,x,x,x,x)},
aSj(d){var x=null
return this.P2(x,x,x,x,d,x)},
bFM(d){var x=null
return this.P2(x,x,x,d,x,x)},
bFJ(d){var x=null
return this.P2(x,x,d,x,x,x)},
bFD(d){var x=null
return this.P2(d,x,x,x,x,x)},
bFT(d){var x=null
return this.P2(x,x,x,x,x,d)},
arT(d,e,f,g,h){return this.P2(d,e,f,g,h,null)},
ab3(d,e,f,g){return this.P2(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.nC&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bu(e.w,w.w)
else x=!0
return x},
ga8(d){var x=this,w=x.w
if(w==null)w=null
else w=B.di(w)
return B.aS(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.eOD.prototype={}
A.eOE.prototype={}
var z=a.updateTypes(["w(Q0?)","aq(nL)","o(nL)"])
A.p9C.prototype={
$1(d){return new B.q(1-Math.sin(d),1-Math.cos(d))},
$S:200}
A.p9D.prototype={
$1(d){return new B.q(-Math.cos(d),Math.sin(d))},
$S:200}
A.p9E.prototype={
$1(d){return new B.q(Math.cos(d),Math.sin(d))},
$S:200}
A.p9F.prototype={
$1(d){return new B.q(-Math.sin(d),Math.cos(d))},
$S:200}
A.p9G.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.h.cP(e*d)/e},
$S:14}
A.iqY.prototype={
$1(d){return d==null},
$S:z+0}
A.iqU.prototype={
$1(d){return d==null||d===D.cK},
$S:z+0}
A.iqP.prototype={
$1(d){return A.fyK(d)==null},
$S:1963}
A.iqT.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cF(d),w=0,v=0;v<6;++v){u=D.a24[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.trV(u,e,f)}return w},
$S:870}
A.iqQ.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:870}
A.iqS.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eX(this.c.$3(d,x,e)),0))},
$S:1965}
A.iqR.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.aq(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.h.E(g,0,1)
if(g===0)return w
x=this.b
x=B.aaE(w,new B.aq(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1966}
A.iqO.prototype={
$1(d){var x=this,w=x.b
return x.a[w].av(0,D.eIx[w].bi(0,d.a*x.c)).av(0,D.er9[w].bi(0,d.b*x.d))},
$S:319}
A.iqV.prototype={
$1(d){return d},
$S:494}
A.iqW.prototype={
$1(d){var x
if(d===E.by||d===E.bu)x=C.aA
else{x=this.a.h1(d)
x=new B.aq(x,x)}return x},
$S:z+1}
A.iqX.prototype={
$1(d){return d===E.bu?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Q0,B.ha)
v(B.db,[A.p9C,A.p9D,A.p9E,A.p9F,A.iqY,A.iqU,A.iqP,A.iqT,A.iqQ,A.iqR,A.iqO,A.iqV,A.iqW,A.iqX])
v(B.dR,[A.p9G,A.iqS])
v(B.ab,[A.eOE,A.eOD])
w(A.dK8,A.eOE)
w(A.nM,B.dx)
w(A.nC,A.eOD)
x(A.eOD,B.bL)
x(A.eOE,B.bL)})()
B.cq(b.typeUniverse,JSON.parse('{"Q0":{"as":[]},"nM":{"dx":[],"fH":[]}}'))
var y=(function rtii(){var x=B.M
return{_:x("tt"),b:x("p<V<o>>"),g:x("p<q>"),v:x("p<eR>"),K:x("p<aq>"),U:x("p<nL>"),e:x("p<+(q,q,q,q)>"),s:x("p<k>"),n:x("p<o>"),m:x("p<Q0?>"),H:x("V<o>"),i:x("iI"),z:x("+(F,np?,o)"),S:x("+(q,q,q,q)"),Q:x("rP")}})();(function constants(){var x=a.makeConstList
D.uN=new A.Q0(2,"bevel")
D.cK=new A.Q0(0,"round")
D.J3=new B.b8([0,0,0,0])
D.er9=x([C.kr,C.dD,F.N7,F.tE],y.g)
D.pI=new A.Q0(1,"continuous")
D.a7o=new A.Q0(3,"notch")
D.a7p=new A.Q0(4,"step")
D.ap1=new A.Q0(5,"concave")
D.a24=x([D.cK,D.pI,D.uN,D.a7o,D.a7p,D.ap1],B.M("p<Q0>"))
D.f3j=new B.q(0.72,0)
D.f46=new B.q(0.44,0)
D.b8A=new B.q(0.22,0.22)
D.fyH=new B.b8([C.kr,D.f3j,D.f46,D.b8A])
D.f1D=new B.q(0,0.44)
D.f29=new B.q(0,0.72)
D.fyI=new B.b8([D.b8A,D.f1D,D.f29,C.dD])
D.eyK=x([D.fyH,D.fyI],y.e)
D.eIx=x([C.dD,F.N7,F.tE,C.kr],y.g)
D.xJ=new A.nC(D.cK,4,8,12,16,28,null,null)
D.bgu=new B.b8([1,1,1,1])
D.fyY=new B.b8([C.H,C.H,C.H,C.H])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"tYY","rL8",()=>B.q7("RawCornerBorder paths"))})()};
(a=>{a["AFx/ltUUjIQ7rkwK02KgKmI07ik="]=a.current})($__dart_deferred_initializers__);