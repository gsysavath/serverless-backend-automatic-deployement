package main

import (
	"context"
	"database/sql"
	"log"
	"time"

	_ "github.com/go-sql-driver/mysql"

	"github.com/aws/aws-lambda-go/lambda"

	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/service/ssm"
	// "github.com/aws/aws-lambda-go/events"
)

const (
	maxRetries      = 5
	initialWaitTime = 2 * time.Second
)

func handler() error {
	// intiializing ssm session to retrieve creds
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	cfg, err := config.LoadDefaultConfig(ctx)
	if err != nil {
		log.Fatalf("AWS config failed to load: %v", err)
	}

	client := ssm.NewFromConfig(cfg)

	// parameter name definitions
	params := []string{"/app/db-admin-username", "/app/db-admin-password", "/app/db-user-username", "/app/db-user-password"}

	// retrieve params
	output, err := client.GetParameters(ctx, &ssm.GetParametersInput{
		Names:          params,
		WithDecryption: aws.Bool(true),
	})
	if err != nil {
		log.Fatalf("Failed to retrieve parameters: %v", err)
	}

	// fetching RDS URI with retry logic
	connSuccess := false
	waitTime := initialWaitTime
	tries := 0

	var dbEndpoint *ssm.GetParameterOutput
	for !connSuccess && tries <= maxRetries {
		uriParamPath := "/app/db-uri"
		dbEndpoint, err = client.GetParameter(ctx, &ssm.GetParameterInput{
			Name:           aws.String(uriParamPath),
			WithDecryption: aws.Bool(false),
		})
		if err == nil {
			connSuccess = true
		} else {
			log.Println("Failed to retrieve variable")
		}

		if ctx.Err() != nil {
			log.Panicf("Lambda timeout reached")
			break
		}

		tries++
		log.Printf("Waiting %v seconds before retrying", waitTime)
		time.Sleep(waitTime)
		waitTime *= 2 // exponential wait time
	}
	connectAndInitDatabase(*output.Parameters[0].Value, *output.Parameters[1].Value, *output.Parameters[2].Value, *output.Parameters[3].Value, *dbEndpoint.Parameter.Value)

	log.Println("Successfully initialized database")

	return nil
}

func connectAndInitDatabase(adminName string, adminPass string, user string, userPass string, uri string) {
	login := adminName + ":" + adminPass + "@tcp" + uri + ":3306/"
	db, err := sql.Open("mysql", login)
	if err != nil {
		log.Fatalf("Failed to connect to the db at %s", uri)
	}
	defer db.Close()

	createDbQuery := "CREATE DATABASE IF  NOT EXISTS appdb;"
	_, err = db.Exec(createDbQuery)
	if err != nil {
		log.Fatal("Failed to create initial database")
	}

	// create user and grant persm for appdb
	createUserQuery := "CREATE USER ?@? IDENTIFIED BY ?;"
	_, err = db.Exec(createUserQuery, user, uri, userPass)
	if err != nil {
		log.Fatal("Failed to create user")
	}

	grantPrivQuery := "GRANT SELECT, INSERT, UPDATE, DELETE ON appdb.* TO ?@?;"
	_, err = db.Exec(grantPrivQuery, user, uri)
	if err != nil {
		log.Fatalf("Failed to grant privileges to %s", user)
	}
}

func main() {
	lambda.Start(handler)
}
