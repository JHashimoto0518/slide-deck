import { Duration, Stack, StackProps } from 'aws-cdk-lib/core';
import { Construct } from 'constructs';
import * as ec2 from 'aws-cdk-lib/aws-ec2';
import * as acm from 'aws-cdk-lib/aws-certificatemanager';
import * as elbv2 from 'aws-cdk-lib/aws-elasticloadbalancingv2';
import * as elbv2targets from 'aws-cdk-lib/aws-elasticloadbalancingv2-targets';

export class CdkEc2Stack extends Stack {
  constructor(scope: Construct, id: string, props?: StackProps) {
    super(scope, id, props);

    // vpc
    const vpc = new ec2.Vpc(this, 'Vpc', {
      vpcName: 'vpc',
      ipAddresses: ec2.IpAddresses.cidr('172.16.0.0/16'),
      maxAzs: 2,
      subnetConfiguration: [
        {
          cidrMask: 24,
          name: 'Public',
          subnetType: ec2.SubnetType.PUBLIC
        },
        {
          cidrMask: 24,
          name: 'Private',
          subnetType: ec2.SubnetType.PRIVATE_ISOLATED
        }
      ],
      restrictDefaultSecurityGroup: false,
    });

    // security group
    const albSg = new ec2.SecurityGroup(this, 'Alb-Sg', {
      vpc,
      allowAllOutbound: true,
      description: 'security group for alb'
    })
    albSg.addIngressRule(ec2.Peer.anyIpv4(), ec2.Port.tcp(443), 'allow https traffic from anywhere')

    const ec2SgWeb = new ec2.SecurityGroup(this, 'Ec2-Web-Sg', {
      vpc,
      allowAllOutbound: true,
      description: 'security group for ec2 web'
    })
    ec2SgWeb.addIngressRule(albSg, ec2.Port.tcp(80), 'allow http traffic from alb')
    
    const ec2SgBastion = new ec2.SecurityGroup(this, 'Ec2-Bastion-Sg', {
      vpc,
      allowAllOutbound: true,
      description: 'security group for ec2 bastion'
    })
    ec2SgBastion.addIngressRule(ec2.Peer.ipv4('203.0.113.0/24'), ec2.Port.tcp(22), 'allow ssh traffic from example IP address')
    ec2SgWeb.addIngressRule(ec2SgBastion, ec2.Port.tcp(22), 'allow ssh traffic from bastion')

    // ec2
    // 2 つの AZ のプライベートサブネットに 1 台ずつ置く（ALB の転送先）
    const ec2InsWebs = vpc.isolatedSubnets.map((subnet, i) => new ec2.Instance(this, `Ec2-Web-${i + 1}`, {
      instanceName: `ec2-web-${i + 1}`,
      instanceType: ec2.InstanceType.of(ec2.InstanceClass.T2, ec2.InstanceSize.MICRO),
      machineImage: ec2.MachineImage.latestAmazonLinux2023(),
      vpc,
      vpcSubnets: { subnets: [subnet] },
      securityGroup: ec2SgWeb,
      blockDevices: [
        {
          deviceName: '/dev/xvda',
          volume: ec2.BlockDeviceVolume.ebs(8, {
            encrypted: true
          }),
        },
      ],
    }))

    const ec2InsBastion = new ec2.Instance(this, 'Ec2-Bastion', {
      instanceName: 'ec2-bastion',
      instanceType: ec2.InstanceType.of(ec2.InstanceClass.T2, ec2.InstanceSize.MICRO),
      machineImage: ec2.MachineImage.latestAmazonLinux2023(),
      vpc,
      vpcSubnets: vpc.selectSubnets({
        subnetType: ec2.SubnetType.PUBLIC,
      }),
      securityGroup: ec2SgBastion,
      blockDevices: [
        {
          deviceName: '/dev/xvda',
          volume: ec2.BlockDeviceVolume.ebs(8, {
            encrypted: true
          }),
        },
      ],
    })

    // alb
    const alb = new elbv2.ApplicationLoadBalancer(this, 'Alb', {
      loadBalancerName: 'alb',
      vpc,
      internetFacing: true,
      vpcSubnets: vpc.selectSubnets({
        subnetType: ec2.SubnetType.PUBLIC,
      }),
      securityGroup: albSg,
    })
    // 証明書は ACM で発行済みのものを使う（ARN は例）
    const certificate = acm.Certificate.fromCertificateArn(this, 'Certificate',
      'arn:aws:acm:ap-northeast-1:111122223333:certificate/00000000-0000-0000-0000-000000000000')
    const listener = alb.addListener('Listener', {
      port: 443,
      protocol: elbv2.ApplicationProtocol.HTTPS,
      certificates: [certificate],
      open: false, // 受け付ける通信は albSg のルールで決める
    })
    listener.addTargets('Web', {
      port: 80,
      targets: ec2InsWebs.map((instance) => new elbv2targets.InstanceTarget(instance)),
    })
  }
}
