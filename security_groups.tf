resource "aws_security_group" "lambda"{
    name        = "${var.project_name}-${var.environment}-lambda-sg"
    description = "Security group for Lambda functions"
    vpc_id      = aws_vpc.main.id
    
    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name        = "${var.project_name}-${var.environment}-lambda-sg"
        Environment = var.environment
        Project     = var.project_name
    }
}

resource "aws_security_group" "vpc_endpoints"{ 
    name        = "${var.project_name}-${var.environment}-vpc_endpoints-sg"
    description = "Security group for VPC resources"
    vpc_id      = aws_vpc.main.id

    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }


    ingress{
        from_port   = 443
        to_port     = 443
        protocol    = "tcp"
        security_groups = [aws_security_group.lambda.id]
    } 

    tags = {
        Name        = "${var.project_name}-${var.environment}-vpc-endpoints-sg"
        Environment = var.environment
        Project     = var.project_name
    }
    
}
